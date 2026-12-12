import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/acceso/presentation/session_controller.dart';
import 'persistencia.dart';

/// Las dos tiendas de la app, cada una en su propio archivo:
/// - [real]: la tienda de verdad de la dueña.
/// - [practica]: una tienda llena de ejemplos para aprender a usar la app.
///
/// Nunca se mezclan: cada una tiene su base de datos. Lo que se haga en la
/// práctica no toca la tienda real.
enum StoreKind { real, practica }

/// Nombre del archivo de la tienda de práctica (la real es "caserito").
const practiceDbName = 'caserito_practica';

/// Ajustes guardados en la base de la tienda REAL.
abstract final class StoreKeys {
  /// Qué tienda estaba abierta ("practica" o nada).
  static const mode = 'tienda.modo';

  /// Ya eligió cómo empezar en la bienvenida.
  static const chosen = 'tienda.elegida';
}

/// La tienda abierta es la de práctica.
final isPracticeProvider = Provider<bool>((ref) => false);

/// Los módulos arrancan con datos de ejemplo: en la tienda de práctica, y
/// en modo desarrollo (para probar la app).
final demoDataProvider = Provider<bool>(
  (ref) => kDebugMode || ref.watch(isPracticeProvider),
);

/// Ya eligió en la bienvenida (en pruebas, sí: van directo a la app).
final storeChosenProvider = Provider<bool>((ref) => true);

/// Al cambiar de tienda la sesión sigue abierta (ya escribió su PIN).
final startUnlockedProvider = Provider<bool>((ref) => false);

/// Cambia de tienda. Lo implementa la raíz de la app.
abstract interface class StoreSwitcher {
  /// Abre la tienda [kind] (y la recuerda para la próxima vez).
  ///
  /// SEGURIDAD: la tienda nueva solo abre sin pedir el PIN si [unlocked]
  /// es verdadero, es decir, si la sesión ya estaba abierta. Por defecto
  /// abre bloqueada.
  Future<void> open(StoreKind kind, {bool unlocked = false});

  /// Bienvenida: guarda la elección y abre esa tienda.
  Future<void> choose(StoreKind kind, {bool unlocked = false});

  /// Borra la tienda de práctica y la vuelve a crear desde cero.
  Future<void> resetPractice({bool unlocked = false});
}

final storeSwitcherProvider = Provider<StoreSwitcher?>((ref) => null);

/// Guarda lo pendiente y cambia de tienda.
///
/// Si la app está bloqueada (pidiendo el PIN), la otra tienda también abre
/// bloqueada: cambiar de tienda nunca sirve para saltarse el PIN.
Future<void> switchStore(WidgetRef ref, StoreKind kind) async {
  final unlocked = ref.read(sessionProvider).unlocked;
  await ref.read(persistenceProvider)?.flush();
  await ref.read(storeSwitcherProvider)?.open(kind, unlocked: unlocked);
}

/// Guarda lo pendiente y elige cómo empezar (bienvenida).
Future<void> chooseStore(WidgetRef ref, StoreKind kind) async {
  final unlocked = ref.read(sessionProvider).unlocked;
  await ref.read(persistenceProvider)?.flush();
  await ref.read(storeSwitcherProvider)?.choose(kind, unlocked: unlocked);
}

/// Guarda lo pendiente y empieza la práctica de nuevo.
Future<void> resetPracticeStore(WidgetRef ref) async {
  final unlocked = ref.read(sessionProvider).unlocked;
  await ref.read(persistenceProvider)?.flush();
  await ref.read(storeSwitcherProvider)?.resetPractice(unlocked: unlocked);
}
