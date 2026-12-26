import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/datos_cargados.dart';
import '../../../data/tiendas.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../inventario/domain/producto.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../domain/cambios_lista.dart';
import '../domain/lista_web.dart';
import '../domain/mensajes_pedido.dart';
import 'lista_hoy_prefs.dart';

/// Dirección que trae la app. Vacía en la versión pública: cada dueña pone
/// la suya. Se pone al compilar: --dart-define=CASERITO_LISTA_URL=https://...
final defaultServerProvider = Provider<String>(
  (ref) => const String.fromEnvironment('CASERITO_LISTA_URL'),
);

/// En la tienda de práctica no se publica: sus productos son de ejemplo.
final canUseListaWebProvider = Provider<bool>(
  (ref) => !ref.watch(isPracticeProvider),
);

/// Dónde se publica la lista; nulo si no hay dónde.
final listaWebBaseProvider = Provider<String?>((ref) {
  ref.watch(listaWebProvider);
  ref.watch(canUseListaWebProvider);
  ref.watch(defaultServerProvider);
  return ref.read(listaWebProvider.notifier).base;
});

/// Abre el navegador. Devuelve falso si no se pudo.
final openInBrowserProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => _openInBrowser,
);

Future<bool> _openInBrowser(Uri uri) async {
  try {
    var target = uri;
    if (!kIsWeb && Platform.isWindows) {
      // Windows recorta las direcciones largas: se abre un archivo que lleva
      // a la misma dirección.
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}${Platform.pathSeparator}caserito_lista.html',
      );
      await file.writeAsString(redirectPage(uri));
      target = file.uri;
    }
    return await launchUrl(target, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Página mínima que lleva a [uri] (solo letras seguras: es base64).
@visibleForTesting
String redirectPage(Uri uri) {
  final safe = uri.toString().replaceAll(RegExp(r'''["'<>&\\\s]'''), '');
  return '<!doctype html><meta charset="utf-8"><title>Caserito</title>'
      '<script>location.replace("$safe")</script>';
}

class ListaWebController extends Notifier<ListaWeb?> {
  @override
  ListaWeb? build() => ref.read(loadedDataProvider)?.listaWeb;

  /// Dónde se publica ahora: la dirección propia o la que trae la app.
  String? get base {
    if (!ref.read(canUseListaWebProvider)) return null;
    final own = state?.server ?? '';
    final address = own.isNotEmpty ? own : ref.read(defaultServerProvider);
    return address.isEmpty ? null : address;
  }

  /// Guarda el nombre y el WhatsApp que verán los clientes.
  void configure({required String name, required String phone}) =>
      state = (state ?? ListaWeb(seed: ListaWeb.newSeed(), name: name))
          .copyWith(name: name.trim(), phone: phone);

  /// Crea la llave (y con ella el código de la bodega) si aún no hay.
  void ensureKey() => state ??= ListaWeb(seed: ListaWeb.newSeed(), name: '');

  /// Usa otra dirección (vacía: la que trae la app). Si la lista estaba
  /// publicada, queda pendiente avisar en el enlace anterior.
  void setServer(String address) {
    ensureKey();
    final w = state!;
    final before = base;
    final fallback = ref.read(defaultServerProvider);
    final server = address == fallback ? '' : address;
    final after = server.isEmpty ? fallback : server;
    if (after == (before ?? '')) return;
    final old = w.published && before != null ? before : w.oldServer;
    state = w.copyWith(
      server: server,
      published: false,
      oldServer: old == after ? '' : old,
    );
  }

  /// Avisa en el enlace anterior a dónde se mudó la lista.
  Future<bool> announceMove() async {
    final base = this.base;
    final w = state;
    if (base == null || w == null || w.oldServer.isEmpty) return false;
    final at = nextSignedAt(w, ref.read(clockProvider)());
    final opened = await ref.read(openInBrowserProvider)(
      await moveUri(w.oldServer, w, newBase: base, signedAt: at),
    );
    if (opened) state = state?.copyWith(signedAt: at, oldServer: '');
    return opened;
  }

  /// Firma la lista de hoy y abre el navegador para subirla.
  Future<bool> publish(
    List<(String, List<(ProductType, Presentation)>)> sections, {
    required bool withPrices,
  }) async {
    final base = this.base;
    final w = state;
    if (base == null || w == null) return false;
    final at = nextSignedAt(w, ref.read(clockProvider)());
    final uri = await publishUri(
      base,
      w,
      sections: sections,
      withPrices: withPrices,
      signedAt: at,
    );
    final opened = await ref.read(openInBrowserProvider)(uri);
    if (opened) {
      state = state?.copyWith(
        signedAt: at,
        published: true,
        sent: {
          for (final (_, items) in sections)
            for (final (_, p) in items) p.id: withPrices ? p.priceCents : null,
        },
      );
    }
    return opened;
  }

  /// Abre el navegador para quitar la lista. La llave se conserva: si la
  /// vuelve a publicar, el enlace es el mismo.
  Future<bool> remove() async {
    final base = this.base;
    final w = state;
    if (base == null || w == null) return false;
    final at = nextSignedAt(w, ref.read(clockProvider)());
    final opened = await ref.read(openInBrowserProvider)(
      await removeUri(base, w, signedAt: at),
    );
    if (opened) state = state?.copyWith(signedAt: at, published: false);
    return opened;
  }
}

final listaWebProvider = NotifierProvider<ListaWebController, ListaWeb?>(
  ListaWebController.new,
);

/// El enlace fijo de la bodega.
final listaWebLinkProvider = FutureProvider<String?>((ref) async {
  final base = ref.watch(listaWebBaseProvider);
  final w = ref.watch(listaWebProvider);
  if (base == null || w == null) return null;
  return '$base/b/${await listaWebId(w)}';
});

/// Qué cambió desde la última lista publicada; nulo si no está publicada.
final listChangesProvider = Provider<ListChanges?>((ref) {
  if (ref.watch(listaWebBaseProvider) == null) return null;
  final w = ref.watch(listaWebProvider);
  final sent = w?.sent;
  if (w == null || !w.published || sent == null) return null;
  final all = todaySections(ref.watch(inventoryProvider));
  return ListChanges.between(
    sent,
    chosenSections(all, ref.watch(todayListPrefsProvider).hidden),
  );
});
