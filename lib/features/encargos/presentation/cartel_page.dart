import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import 'lista_web_controller.dart';
import 'widgets/cartel_qr.dart';
import 'widgets/pedido_widgets.dart';

/// Cartel con el código QR de la lista. Se imprime una vez y se pega en la
/// puerta: el enlace no cambia aunque la lista se actualice.
class CartelPage extends ConsumerStatefulWidget {
  const CartelPage({super.key});

  @override
  ConsumerState<CartelPage> createState() => _CartelPageState();
}

class _CartelPageState extends ConsumerState<CartelPage> {
  bool _busy = false;

  bool get _mobile => Platform.isAndroid || Platform.isIOS;

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _export(String name, String link) async {
    setState(() => _busy = true);
    const fileName = 'Cartel-de-mi-bodega.png';
    try {
      final bytes = await cartelPng(name: name, link: link);
      if (_mobile) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}${Platform.pathSeparator}$fileName');
        await file.writeAsBytes(bytes, flush: true);
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path, mimeType: 'image/png', name: fileName)],
          ),
        );
      } else {
        final location = await getSaveLocation(
          suggestedName: fileName,
          acceptedTypeGroups: const [
            XTypeGroup(label: 'Imagen', extensions: ['png']),
          ],
        );
        if (location != null) {
          var path = location.path;
          if (!path.toLowerCase().endsWith('.png')) path = '$path.png';
          await File(path).writeAsBytes(bytes, flush: true);
          _say('Cartel guardado: $path');
        }
      }
    } catch (_) {
      _say('No se pudo preparar el cartel. Inténtalo otra vez.');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final web = ref.watch(listaWebProvider);
    final link = ref.watch(listaWebLinkProvider).value;
    final ready = web != null && web.published && link != null;

    return PedidoScaffold(
      title: 'Cartel para tu puerta',
      onBack: () =>
          context.canPop() ? context.pop() : context.go('/encargos/lista-hoy'),
      bottom: PrimaryButton(
        label: _mobile ? 'Compartir para imprimir' : 'Guardar para imprimir',
        icon: _mobile ? Icons.ios_share_rounded : Icons.download_rounded,
        expand: true,
        onPressed: ready && !_busy ? () => _export(web.name, link) : null,
      ),
      children: [
        Text(
          'Imprímelo una vez, en una hoja A4, y pégalo donde se vea. Tus '
          'clientes lo escanean y ven tu lista, siempre la última.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: CaseritoSpacing.md),
        if (!ready)
          const EmptyState(
            icon: Icons.qr_code_2_rounded,
            title: 'Primero publica tu lista',
            message: 'El cartel lleva el enlace de tu lista en internet.',
          )
        else ...[
          Semantics(
            image: true,
            label: 'Cartel de ${web.name} con el código QR de tu lista',
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: DecoratedBox(
                  decoration: BoxDecoration(boxShadow: context.depth.raised(2)),
                  child: AspectRatio(
                    aspectRatio:
                        CartelPainter.size.width / CartelPainter.size.height,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: CartelPainter(name: web.name, link: link),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          Text(
            'Si un día cambias a tu propia página, imprime uno nuevo.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
