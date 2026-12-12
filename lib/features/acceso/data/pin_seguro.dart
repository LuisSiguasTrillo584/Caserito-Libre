import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../../core/database/caserito_database.dart';
import '../../../data/datos_cargados.dart';
import '../domain/codigo_rescate.dart';
import '../domain/pin_verifier.dart';

/// Vueltas de PBKDF2: hacen lento adivinar el PIN desde el archivo.
/// 60 000 ≈ 0.7 s en una PC y ~2 s en un celular de gama media (medido:
/// 120 000 tardaba 1.4 s en PC, demasiado para abrir la caja). Se guarda
/// el número junto al hash, así se puede subir más adelante sin perder PINes.
const pinIterations = 60000;

/// Deriva el hash del PIN: PBKDF2-HMAC-SHA256, 256 bits.
/// Corre en otro hilo para no congelar la pantalla.
Future<List<int>> derivePinHash(String pin, List<int> salt, int iterations) =>
    Isolate.run(() async {
      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: 256,
      );
      final key = await pbkdf2.deriveKeyFromPassword(
        password: pin,
        nonce: salt,
      );
      return key.extractBytes();
    });

/// Compara en tiempo constante (no revela cuántos bytes coinciden).
bool constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

List<int> randomSalt([int length = 16]) {
  final r = Random.secure();
  return List.generate(length, (_) => r.nextInt(256));
}

class _PinRecord {
  const _PinRecord(this.hash, this.salt, this.iterations, this.length);
  final List<int> hash;
  final List<int> salt;
  final int iterations;
  final int length;
}

/// PIN real guardado en la base: solo el hash y la sal, nunca el PIN.
/// Lo mismo para el código de rescate.
class DbPinVerifier extends PinVerifier {
  DbPinVerifier._(
    this._db,
    this._record,
    this._rescue, {
    this.iterations = pinIterations,
  });

  final CaseritoDatabase _db;
  _PinRecord? _record;
  _PinRecord? _rescue;

  /// Vueltas para PINes nuevos (en pruebas se usan menos).
  final int iterations;

  static Future<DbPinVerifier> load(
    CaseritoDatabase db, {
    int iterations = pinIterations,
  }) async {
    final hash = await db.setting(SettingKeys.pinHash);
    final salt = await db.setting(SettingKeys.pinSalt);
    final iter = int.tryParse(
      await db.setting(SettingKeys.pinIterations) ?? '',
    );
    final len = int.tryParse(await db.setting(SettingKeys.pinLength) ?? '');
    final record = hash == null || salt == null || iter == null
        ? null
        : _PinRecord(base64Decode(hash), base64Decode(salt), iter, len ?? 4);
    final rHash = await db.setting(SettingKeys.rescueHash);
    final rSalt = await db.setting(SettingKeys.rescueSalt);
    final rIter = int.tryParse(
      await db.setting(SettingKeys.rescueIterations) ?? '',
    );
    final rescue = rHash == null || rSalt == null || rIter == null
        ? null
        : _PinRecord(
            base64Decode(rHash),
            base64Decode(rSalt),
            rIter,
            rescueLength,
          );
    return DbPinVerifier._(db, record, rescue, iterations: iterations);
  }

  @override
  bool get hasRescue => _rescue != null;

  @override
  Future<String> createRescueCode() async {
    final code = newRescueCode();
    final salt = randomSalt();
    final hash = await derivePinHash(
      normalizeRescueCode(code),
      salt,
      iterations,
    );
    await _db.transaction(() async {
      await _db.putSetting(SettingKeys.rescueHash, base64Encode(hash));
      await _db.putSetting(SettingKeys.rescueSalt, base64Encode(salt));
      await _db.putSetting(SettingKeys.rescueIterations, '$iterations');
    });
    _rescue = _PinRecord(hash, salt, iterations, rescueLength);
    return code;
  }

  @override
  Future<bool> verifyRescue(String code) async {
    final r = _rescue;
    if (r == null || !isRescueCodeShape(code)) return false;
    final hash = await derivePinHash(
      normalizeRescueCode(code),
      r.salt,
      r.iterations,
    );
    return constantTimeEquals(hash, r.hash);
  }

  @override
  bool get isConfigured => _record != null;

  @override
  int get length => _record?.length ?? 4;

  @override
  bool get canChange => true;

  @override
  Future<bool> verify(String pin) async {
    final r = _record;
    if (r == null) return false;
    final hash = await derivePinHash(pin, r.salt, r.iterations);
    return constantTimeEquals(hash, r.hash);
  }

  @override
  Future<void> clearPin() async {
    await _db.transaction(() async {
      for (final k in [
        SettingKeys.pinHash,
        SettingKeys.pinSalt,
        SettingKeys.pinIterations,
        SettingKeys.pinLength,
      ]) {
        await _db.deleteSetting(k);
      }
    });
    _record = null;
  }

  @override
  Future<void> setPin(String pin) async {
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      throw ArgumentError('El PIN debe tener de 4 a 6 números.');
    }
    final salt = randomSalt();
    final hash = await derivePinHash(pin, salt, iterations);
    await _db.transaction(() async {
      await _db.putSetting(SettingKeys.pinHash, base64Encode(hash));
      await _db.putSetting(SettingKeys.pinSalt, base64Encode(salt));
      await _db.putSetting(SettingKeys.pinIterations, '$iterations');
      await _db.putSetting(SettingKeys.pinLength, '${pin.length}');
    });
    _record = _PinRecord(hash, salt, iterations, pin.length);
  }
}

/// PINes demasiado fáciles de adivinar.
bool isWeakPin(String pin) {
  if (RegExp(r'^(\d)\1+$').hasMatch(pin)) return true; // 1111
  const seq = '01234567890';
  const rev = '09876543210';
  return seq.contains(pin) || rev.contains(pin); // 1234, 4321
}
