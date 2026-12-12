import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/caserito_theme.dart';
import 'data/persistencia.dart';
import 'data/tiendas.dart';
import 'features/practica/practica_widgets.dart';
import 'features/acceso/presentation/bloqueo_automatico.dart';
import 'features/acceso/presentation/session_controller.dart';
import 'features/respaldos/presentation/respaldos_page.dart';
import 'features/ajustes/presentation/appearance_controller.dart';

/// Raíz de la app: tema (con la tipografía elegida) y rutas.
class CaseritoApp extends ConsumerWidget {
  const CaseritoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Activa el guardado automático en la base (si la hay).
    ref.watch(persistenceProvider);
    final appearance = ref.watch(appearanceProvider);
    return MaterialApp.router(
      title: 'Caserito',
      debugShowCheckedModeBanner: false,
      theme: CaseritoTheme.light(appearance.font),
      darkTheme: CaseritoTheme.dark(appearance.font),
      themeMode: appearance.themeMode,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        // Tamaño de letra elegido, encima del del sistema (no lo anula).
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: ScaledTextScaler(
              media.textScaler,
              appearance.textSize.factor,
            ),
          ),
          // Tras restaurar un respaldo, solo se puede cerrar y volver a abrir.
          // Al volver a la app después de un rato, pide el PIN otra vez.
          child: AutoLockGuard(
            child: _withPracticeBanner(
              context,
              // Sin PIN no hay franja: su botón "Ir a mi tienda" no debe
              // estar al alcance mientras la app pide el PIN.
              practice:
                  ref.watch(isPracticeProvider) &&
                  ref.watch(sessionProvider).unlocked,
              child: ref.watch(restoredProvider)
                  ? const RestoredScreen()
                  : child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}

/// En la tienda de práctica, la franja va arriba de TODAS las pantallas
/// (también las que se abren encima, como la caja). Usa el espacio de la
/// muesca, así las pantallas de abajo no lo vuelven a sumar.
Widget _withPracticeBanner(
  BuildContext context, {
  required bool practice,
  required Widget child,
}) {
  if (!practice) return child;
  return Column(
    children: [
      // El color sigue por detrás de la barra de estado del celular.
      ColoredBox(
        color: context.statusColors.low.background,
        child: const SafeArea(bottom: false, child: PracticeBanner()),
      ),
      Expanded(
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: child,
        ),
      ),
    ],
  );
}

/// Multiplica el tamaño de letra del sistema por [factor], respetando su
/// curva (Android agranda menos los textos que ya son grandes).
class ScaledTextScaler extends TextScaler {
  const ScaledTextScaler(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is ScaledTextScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}
