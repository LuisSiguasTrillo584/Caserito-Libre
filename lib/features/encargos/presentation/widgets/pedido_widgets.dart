import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/leer_pedido.dart';

/// Abre el menú de compartir (la seño elige WhatsApp y el chat). En la
/// computadora se copia para pegarlo. Devuelve verdadero si se copió.
Future<bool> shareText(String text) async {
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
      return false;
    } catch (_) {
      // Sin menú de compartir: se copia.
    }
  }
  await Clipboard.setData(ClipboardData(text: text));
  return true;
}

/// Entrada a los pedidos por WhatsApp, arriba de los encargos.
class PedidosWhatsAppCard extends StatelessWidget {
  const PedidosWhatsAppCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NeuSurface(
      radius: CaseritoRadii.xl,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CaseritoRadii.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AwningStrip(height: 22),
            Padding(
              padding: const EdgeInsets.all(CaseritoSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Pedidos por WhatsApp',
                      style: CaseritoTypography.serif(
                        22,
                        weight: 700,
                      ).copyWith(color: theme.colorScheme.onSurface),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.xxs),
                  Text(
                    'Copia el mensaje de tu clienta y Caserito prepara la '
                    'bolsa.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.sm),
                  PrimaryButton(
                    label: 'Pegar un pedido',
                    icon: Icons.content_paste_rounded,
                    expand: true,
                    onPressed: () => context.go('/encargos/pedido'),
                  ),
                  const SizedBox(height: CaseritoSpacing.xs),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, CaseritoSizes.minTap),
                    ),
                    onPressed: () => context.push('/encargos/lista-hoy'),
                    child: const Text('Ver lo que hay hoy'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla de los pedidos: título serif, contenido y barra fija abajo.
class PedidoScaffold extends StatelessWidget {
  const PedidoScaffold({
    super.key,
    required this.title,
    required this.onBack,
    required this.children,
    required this.bottom,
    this.scrollKey,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> children;
  final Widget bottom;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    Widget narrow(Widget child) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: child,
      ),
    );
    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: 'Volver',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: CaseritoTypography.serif(28, weight: 700),
            ),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            key: scrollKey,
            padding: const EdgeInsets.fromLTRB(
              CaseritoSpacing.lg,
              CaseritoSpacing.xs,
              CaseritoSpacing.lg,
              CaseritoSpacing.xl,
            ),
            child: narrow(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              CaseritoSpacing.md,
              CaseritoSpacing.xs,
              CaseritoSpacing.md,
              CaseritoSpacing.md,
            ),
            child: narrow(bottom),
          ),
        ),
      ),
    );
  }
}

/// Total y botón principal. Con letra grande, el total baja completo.
class TotalBar extends StatelessWidget {
  const TotalBar({
    super.key,
    required this.label,
    required this.cents,
    required this.button,
  });

  final String label;
  final int cents;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: CaseritoSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                formatCents(cents),
                style: CaseritoTypography.money(
                  context,
                  28,
                ).copyWith(color: theme.colorScheme.onSurface),
              ),
            ],
          ),
        ),
        const SizedBox(height: CaseritoSpacing.xs),
        button,
      ],
    );
  }
}

/// El mensaje de la clienta, con lo que falta decidir subrayado.
class ClientMessage extends StatelessWidget {
  const ClientMessage({
    super.key,
    required this.text,
    required this.marks,
    required this.onEdit,
  });

  final String text;
  final List<(int start, int end)> marks;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = context.statusColors.low;
    final base = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final spans = <TextSpan>[];
    var at = 0;
    for (final (s, e) in marks) {
      if (s < at || e > text.length) continue;
      spans
        ..add(TextSpan(text: text.substring(at, s)))
        ..add(
          TextSpan(
            text: text.substring(s, e),
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: tone.accent,
              decorationThickness: 2.5,
            ),
          ),
        );
      at = e;
    }
    spans.add(TextSpan(text: text.substring(at)));
    return Container(
      padding: const EdgeInsets.fromLTRB(
        CaseritoSpacing.md,
        CaseritoSpacing.sm,
        CaseritoSpacing.xxs,
        CaseritoSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: context.shelf.paper,
        borderRadius: BorderRadius.circular(CaseritoRadii.lg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: CaseritoSpacing.sm),
            child: Text.rich(TextSpan(children: spans), style: base),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 20),
              label: const Text('Cambiar mensaje'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Un producto que se le puede dar, con su precio a la derecha.
class PickOption extends StatelessWidget {
  const PickOption({super.key, required this.pick, required this.onTap});

  final OrderPick pick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = pick.presentation;
    return _OptionFrame(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pick.name, style: theme.textTheme.titleMedium),
                Text(
                  [
                    if (pick.quantity != 1 || p.label.isEmpty)
                      pick.quantityText,
                    if (p.label.isNotEmpty) p.label,
                  ].join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: CaseritoSpacing.sm),
          Text(
            formatCents(pick.totalCents),
            style: CaseritoTypography.money(
              context,
              18,
            ).copyWith(color: theme.colorScheme.onSurface),
          ),
        ],
      ),
    );
  }
}

/// Otra salida: buscar otro producto o dejarlo fuera.
class PlainOption extends StatelessWidget {
  const PlainOption({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onTap,
    style: TextButton.styleFrom(
      minimumSize: const Size(0, CaseritoSizes.minTap),
      alignment: Alignment.centerLeft,
    ),
    icon: Icon(icon, size: 22),
    label: Text(label),
  );
}

class _OptionFrame extends StatelessWidget {
  const _OptionFrame({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.shelf.paper,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(CaseritoRadii.md),
      side: BorderSide(
        color: Theme.of(context).colorScheme.outline,
        width: 1.5,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: CaseritoSizes.button),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CaseritoSpacing.md,
            vertical: CaseritoSpacing.xs,
          ),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      ),
    ),
  );
}

/// La bolsa de papel del mandado: borde dentado arriba y lo que ya va.
class PaperBag extends StatelessWidget {
  const PaperBag({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shelf = context.shelf;
    return CustomPaint(
      painter: _BagPainter(
        light: shelf.woodLight,
        fold: shelf.wood,
        shade: context.depth.shade,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          CaseritoSpacing.md,
          CaseritoSpacing.xl,
          CaseritoSpacing.md,
          CaseritoSpacing.sm,
        ),
        child: child,
      ),
    );
  }
}

class _BagPainter extends CustomPainter {
  _BagPainter({required this.light, required this.fold, required this.shade});

  final Color light;
  final Color fold;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    const tooth = 14.0;
    const depth = 8.0;
    final n = (size.width / tooth).round().clamp(1, 400);
    final w = size.width / n;
    final path = Path()..moveTo(0, depth);
    for (var i = 0; i < n; i++) {
      path
        ..lineTo((i + 0.5) * w, 0)
        ..lineTo((i + 1) * w, depth);
    }
    const r = Radius.circular(18);
    path
      ..lineTo(size.width, size.height - 18)
      ..arcToPoint(Offset(size.width - 18, size.height), radius: r)
      ..lineTo(18, size.height)
      ..arcToPoint(Offset(0, size.height - 18), radius: r)
      ..close();
    canvas.drawPath(
      path.shift(const Offset(4, 6)),
      Paint()
        ..color = shade
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    // Los pliegues de los lados.
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [Color.lerp(light, fold, 0.45)!, light, light, fold],
          stops: const [0, 0.08, 0.92, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_BagPainter old) =>
      old.light != light || old.fold != fold || old.shade != shade;
}
