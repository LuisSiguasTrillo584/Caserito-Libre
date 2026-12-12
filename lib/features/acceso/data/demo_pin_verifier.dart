import 'package:flutter/foundation.dart';

import '../domain/pin_verifier.dart';

/// PIN FICTICIO solo para desarrollo: 1234.
///
/// Solo se usa en modo debug (ver `pinVerifierProvider`). En una compilación
/// de lanzamiento se usa [PinNoConfigurado] hasta que la Fase C implemente
/// el PIN real con hash.
class DemoPinVerifier extends PinVerifier {
  const DemoPinVerifier();

  static const demoPin = '1234';

  @override
  bool get isConfigured => true;

  @override
  int get length => 4;

  @override
  Future<bool> verify(String pin) async {
    assert(kDebugMode, 'El PIN de demostración solo existe en modo debug');
    // Pequeña espera para que la interfaz se comporte como con el hash real.
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return pin == demoPin;
  }
}

/// Sin PIN configurado: nunca deja entrar. Se usa en lanzamiento hasta que
/// exista la configuración real del PIN.
class PinNoConfigurado extends PinVerifier {
  const PinNoConfigurado();

  @override
  bool get isConfigured => false;

  @override
  int get length => 4;

  @override
  Future<bool> verify(String pin) async => false;
}
