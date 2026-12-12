import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/caserito_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/tiendas.dart';

/// La primera vez, después de crear el PIN: practicar con una tienda de
/// ejemplo o empezar con la tienda propia. Se puede cambiar desde Más.
class BienvenidaPage extends ConsumerStatefulWidget {
  const BienvenidaPage({super.key});

  @override
  ConsumerState<BienvenidaPage> createState() => _BienvenidaPageState();
}

class _BienvenidaPageState extends ConsumerState<BienvenidaPage> {
  bool _busy = false;

  Future<void> _choose(StoreKind kind) async {
    if (_busy) return;
    setState(() => _busy = true);
    await chooseStore(ref, kind);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    Widget option({
      required IconData icon,
      required String title,
      required String text,
      required Widget button,
    }) => NeuSurface(
      radius: CaseritoRadii.lg,
      padding: const EdgeInsets.all(CaseritoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(width: CaseritoSpacing.sm),
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Text(text, style: muted),
          const SizedBox(height: CaseritoSpacing.md),
          button,
        ],
      ),
    );

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(CaseritoSpacing.lg),
                children: [
                  const BodegaIllustration(height: 120),
                  const SizedBox(height: CaseritoSpacing.md),
                  Semantics(
                    header: true,
                    child: Text(
                      '¿Cómo quieres empezar?',
                      textAlign: TextAlign.center,
                      style: CaseritoTypography.serif(30),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.lg),
                  option(
                    icon: Icons.school_outlined,
                    title: 'Practicar primero',
                    text:
                        'Una tienda de práctica con productos, ventas, compras, '
                        'fiados y encargos de ejemplo. Lo que hagas ahí no toca '
                        'tu tienda.',
                    button: PrimaryButton(
                      label: 'Abrir la tienda de práctica',
                      icon: Icons.school_outlined,
                      expand: true,
                      loading: _busy,
                      onPressed: () => _choose(StoreKind.practica),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.md),
                  option(
                    icon: Icons.storefront_outlined,
                    title: 'Empezar con mi tienda',
                    text:
                        'Tu tienda empieza vacía, lista para anotar tus '
                        'productos.',
                    button: SecondaryButton(
                      label: 'Empezar con mi tienda',
                      icon: Icons.storefront_outlined,
                      expand: true,
                      onPressed: _busy ? null : () => _choose(StoreKind.real),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.md),
                  Text(
                    'Puedes cambiar cuando quieras desde Más.',
                    textAlign: TextAlign.center,
                    style: muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
