// Formato del archivo de respaldo (.caserito), cifrado con una clave que elige
// la dueña. Así, aunque el archivo viaje por WhatsApp, Drive o un USB,
// nadie puede leer los fiados, clientes ni ventas sin esa clave.
//
// Estructura: "CASERBK1" | sal (16) | vueltas (4, big-endian) |
//             nonce (12) | datos cifrados + etiqueta (AES-256-GCM).

import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

const _magic = [0x43, 0x41, 0x53, 0x45, 0x52, 0x42, 0x4B, 0x31]; // CASERBK1

/// Vueltas de PBKDF2 para la clave del respaldo (se hace pocas veces, así
/// que puede ser más lento que el PIN).
const backupIterations = 200000;

class BackupError implements Exception {
  const BackupError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Revisa la clave elegida para el respaldo. Nulo si está bien.
String? backupPasswordProblem(String password) {
  if (password.length < 6) return 'Usa al menos 6 letras o números.';
  if (RegExp(r'^(.)\1+$').hasMatch(password)) {
    return 'No repitas el mismo carácter.';
  }
  if ('0123456789'.contains(password) || '1234567890'.contains(password)) {
    return 'Esa clave es muy fácil de adivinar.';
  }
  return null;
}

Future<SecretKey> _deriveKey(
  String password,
  List<int> salt,
  int iterations,
) async {
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: iterations,
    bits: 256,
  );
  return pbkdf2.deriveKeyFromPassword(password: password, nonce: salt);
}

/// Cifra los bytes de la base (en otro hilo).
Future<Uint8List> encryptBackup(
  Uint8List plain,
  String password, {
  int iterations = backupIterations,
}) => Isolate.run(() async {
  final r = Random.secure();
  final salt = List<int>.generate(16, (_) => r.nextInt(256));
  final key = await _deriveKey(password, salt, iterations);
  final aes = AesGcm.with256bits();
  final box = await aes.encrypt(plain, secretKey: key);
  final it = ByteData(4)..setUint32(0, iterations);
  return Uint8List.fromList([
    ..._magic,
    ...salt,
    ...it.buffer.asUint8List(),
    ...box.nonce,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
});

/// Descifra un respaldo. Lanza [BackupError] con un mensaje claro.
Future<Uint8List> decryptBackup(Uint8List data, String password) =>
    Isolate.run(() async {
      const head = 8 + 16 + 4 + 12;
      if (data.length < head + 16 ||
          !List.generate(8, (i) => data[i] == _magic[i]).every((x) => x)) {
        throw const BackupError('Este archivo no es un respaldo de Caserito.');
      }
      final salt = data.sublist(8, 24);
      final iterations = ByteData.sublistView(data, 24, 28).getUint32(0);
      if (iterations < 1000 || iterations > 5000000) {
        throw const BackupError('El respaldo está dañado.');
      }
      final nonce = data.sublist(28, 40);
      final cipher = data.sublist(40, data.length - 16);
      final mac = Mac(data.sublist(data.length - 16));
      final key = await _deriveKey(password, salt, iterations);
      try {
        final plain = await AesGcm.with256bits().decrypt(
          SecretBox(cipher, nonce: nonce, mac: mac),
          secretKey: key,
        );
        return Uint8List.fromList(plain);
      } on SecretBoxAuthenticationError {
        throw const BackupError(
          'La clave no es correcta, o el archivo está dañado.',
        );
      }
    });

/// Un archivo SQLite empieza con este texto.
bool looksLikeSqlite(Uint8List bytes) =>
    bytes.length > 100 &&
    String.fromCharCodes(bytes.sublist(0, 15)) == 'SQLite format 3';
