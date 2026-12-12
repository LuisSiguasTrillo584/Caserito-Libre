/// Verifica el PIN de acceso y el código de rescate (para un PIN
/// olvidado). Los dos se guardan con hash y sal; nunca en texto plano.
abstract class PinVerifier {
  const PinVerifier();

  /// Hay un PIN configurado en este dispositivo.
  bool get isConfigured;

  /// Largo del PIN (4 a 6 dígitos).
  int get length;

  Future<bool> verify(String pin);

  /// Se puede crear o cambiar el PIN (falso en el PIN de demostración).
  bool get canChange => false;

  /// Crea o cambia el PIN.
  Future<void> setPin(String pin) =>
      throw UnsupportedError('Este PIN no se puede cambiar.');

  /// Borra el PIN: al abrir se crea uno nuevo.
  Future<void> clearPin() async {}

  /// Hay un código de rescate guardado.
  bool get hasRescue => false;

  /// Crea un código de rescate nuevo (reemplaza al anterior) y lo devuelve
  /// para mostrarlo una sola vez.
  Future<String> createRescueCode() =>
      throw UnsupportedError('Este PIN no tiene código de rescate.');

  /// Comprueba un código de rescate escrito por la persona.
  Future<bool> verifyRescue(String code) async => false;
}
