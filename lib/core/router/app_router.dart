import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/acceso/presentation/acceso_page.dart';
import '../../features/acceso/presentation/rescate_page.dart';
import '../../features/acceso/presentation/session_controller.dart';
import '../../features/ajustes/presentation/acerca_page.dart';
import '../../features/ajustes/presentation/mas_page.dart';
import '../../features/practica/bienvenida_page.dart';
import '../../data/tiendas.dart';
import '../../features/caja/presentation/caja_page.dart';
import '../../features/compras/presentation/lista_compras_page.dart';
import '../../features/compras/presentation/registrar_compra_page.dart';
import '../../features/dev/presentation/component_gallery_page.dart';
import '../../features/encargos/presentation/encargo_detalle_page.dart';
import '../../features/encargos/presentation/encargo_form_page.dart';
import '../../features/encargos/presentation/encargos_page.dart';
import '../../features/encargos/presentation/cartel_page.dart';
import '../../features/encargos/presentation/lista_hoy_page.dart';
import '../../features/encargos/presentation/mi_enlace_page.dart';
import '../../features/encargos/presentation/pedido_page.dart';
import '../../features/fiados/presentation/cliente_detalle_page.dart';
import '../../features/fiados/presentation/fiados_page.dart';
import '../../features/inicio/presentation/inicio_page.dart';
import '../../features/inventario/presentation/inventario_page.dart';
import '../../features/reportes/presentation/reportes_page.dart';
import '../../features/respaldos/presentation/respaldos_page.dart';
import '../../features/inventario/presentation/producto_detalle_page.dart';
import '../../features/inventario/presentation/producto_form_page.dart';
import '../../features/ventas/presentation/nueva_venta_page.dart';
import '../layout/adaptive_shell.dart';
import 'destinations.dart';

/// Navegador raíz: las pantallas que van encima de todo (formularios).
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'raiz');

abstract final class AppRoutes {
  static const acceso = '/acceso';
  static const rescate = '/rescate';
  static const bienvenida = '/bienvenida';
  static const componentes = '/dev/componentes';
}

/// Rutas de la app.
///
/// Protección: sin PIN ingresado, cualquier ruta lleva a /acceso. La galería
/// de componentes solo existe en modo debug.
final routerProvider = Provider<GoRouter>((ref) {
  // go_router vuelve a evaluar `redirect` cuando cambia la sesión.
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    // Solo para capturas en desarrollo: --dart-define=CASERITO_RUTA=/mas
    initialLocation: kDebugMode
        ? const String.fromEnvironment('CASERITO_RUTA', defaultValue: '/inicio')
        : AppDestination.inicio.path,
    refreshListenable: refresh,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      // Sin PIN, solo el acceso o el rescate (PIN olvidado).
      final unlocked = ref.read(sessionProvider).unlocked;
      final atGate = loc == AppRoutes.acceso || loc == AppRoutes.rescate;
      if (!unlocked) return atGate ? null : AppRoutes.acceso;
      // La primera vez: elegir entre practicar o empezar con su tienda.
      final chosen = ref.read(storeChosenProvider);
      if (!chosen) {
        return loc == AppRoutes.bienvenida ? null : AppRoutes.bienvenida;
      }
      if (atGate || loc == AppRoutes.bienvenida) {
        return AppDestination.inicio.path;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/acerca', builder: (context, state) => const AcercaPage()),
      GoRoute(path: '/caja', builder: (context, state) => const CajaPage()),
      GoRoute(
        path: '/respaldos',
        builder: (context, state) => const RespaldosPage(),
      ),
      GoRoute(
        path: AppRoutes.bienvenida,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: BienvenidaPage()),
      ),
      GoRoute(
        path: AppRoutes.rescate,
        builder: (context, state) => const RescatePage(),
      ),
      GoRoute(
        path: AppRoutes.acceso,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: AccesoPage()),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.componentes,
          builder: (context, state) => const ComponentGalleryPage(),
        ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AdaptiveShell(shell: shell),
        branches: [
          for (final d in AppDestination.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: d.path,
                  builder: (context, state) => _pageFor(d),
                  routes: switch (d) {
                    AppDestination.inventario => _inventoryRoutes,
                    AppDestination.compras => [
                      GoRoute(
                        path: 'registrar',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => RegistrarCompraPage(
                          fromList:
                              state.uri.queryParameters['desdeLista'] == '1',
                          typeId: state.uri.queryParameters['producto'],
                        ),
                      ),
                    ],
                    AppDestination.fiados => [
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => ClienteDetallePage(
                          customerId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                    AppDestination.encargos => [
                      GoRoute(
                        path: 'nuevo',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const EncargoFormPage(),
                      ),
                      GoRoute(
                        path: 'lista-hoy',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const ListaHoyPage(),
                      ),
                      GoRoute(
                        path: 'cartel',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const CartelPage(),
                      ),
                      GoRoute(
                        path: 'mi-enlace',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const MiEnlacePage(),
                      ),
                      GoRoute(
                        path: 'pedido',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const PedidoPage(),
                      ),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => EncargoDetallePage(
                          encargoId: state.pathParameters['id']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'editar',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => EncargoFormPage(
                              encargoId: state.pathParameters['id'],
                            ),
                          ),
                        ],
                      ),
                    ],
                    _ => const [],
                  },
                ),
              ],
            ),
        ],
      ),
    ],
  );
});

/// Inventario: ficha dentro de la sección; formularios encima de todo.
final _inventoryRoutes = <RouteBase>[
  GoRoute(
    path: 'nuevo',
    parentNavigatorKey: rootNavigatorKey,
    builder: (context, state) => const ProductoFormPage(),
  ),
  GoRoute(
    path: ':id',
    builder: (context, state) =>
        ProductoDetallePage(typeId: state.pathParameters['id']!),
    routes: [
      GoRoute(
        path: 'editar',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            ProductoFormPage(typeId: state.pathParameters['id']),
      ),
    ],
  ),
];

Widget _pageFor(AppDestination d) => switch (d) {
  AppDestination.inicio => const InicioPage(),
  AppDestination.mas => const MasPage(),
  AppDestination.fiados => const FiadosPage(),
  AppDestination.encargos => const EncargosPage(),
  AppDestination.inventario => const InventarioPage(),
  AppDestination.vender => const NuevaVentaPage(),
  AppDestination.compras => const ListaComprasPage(),
  AppDestination.reportes => const ReportesPage(),
};
