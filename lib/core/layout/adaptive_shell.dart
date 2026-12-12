import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/acceso/presentation/session_controller.dart';
import '../router/destinations.dart';
import '../widgets/shrink_to_fit.dart';
import '../theme/caserito_theme.dart';
import '../widgets/neu/neu_surface.dart';
import '../widgets/neu/caserito_background.dart';
import '../widgets/caserito_logo.dart';

/// Tipo de pantalla según el ancho.
enum ScreenSize { mobile, tablet, desktop }

ScreenSize screenSizeOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w < CaseritoBreakpoints.tablet) return ScreenSize.mobile;
  if (w <= CaseritoBreakpoints.desktop) return ScreenSize.tablet;
  return ScreenSize.desktop;
}

/// Contenedor de las secciones principales. Un solo código, tres formas:
/// - móvil (< 600): barra inferior flotante con la tecla "Vender" al centro.
/// - tablet (600–1024): riel lateral compacto.
/// - escritorio (> 1024): menú lateral con nombres y atajos de teclado.
class AdaptiveShell extends ConsumerWidget {
  const AdaptiveShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = screenSizeOf(context);

    if (size == ScreenSize.mobile) {
      return CaseritoBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: shell,
          bottomNavigationBar: _BottomBar(
            current: AppDestination.values[shell.currentIndex],
            onSelect: (d) => _go(d.index),
          ),
        ),
      );
    }

    // Atajos: Ctrl+1…6 para cada sección, F2 para una venta nueva.
    final shortcuts = <ShortcutActivator, VoidCallback>{
      for (final d in AppDestination.values)
        SingleActivator(
          LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + d.index),
          control: true,
        ): () =>
            _go(d.index),
      const SingleActivator(LogicalKeyboardKey.f2): () =>
          _go(AppDestination.vender.index),
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: Focus(
        autofocus: true,
        child: CaseritoBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Row(
                children: [
                  _SideNav(
                    extended: size == ScreenSize.desktop,
                    current: AppDestination.values[shell.currentIndex],
                    onSelect: (d) => _go(d.index),
                    onLock: () => ref.read(sessionProvider.notifier).lock(),
                  ),
                  Expanded(child: shell),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.current, required this.onSelect});

  final AppDestination current;
  final ValueChanged<AppDestination> onSelect;

  @override
  Widget build(BuildContext context) {
    // Compras y Reportes se abren desde Más: en la barra se marca "Más".
    final highlighted = AppDestination.mobileBar.contains(current)
        ? current
        : AppDestination.mas;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        CaseritoSpacing.sm,
        0,
        CaseritoSpacing.sm,
        CaseritoSpacing.sm,
      ),
      child: NeuSurface(
        level: 2.5,
        radius: 28,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              for (final d in AppDestination.mobileBar)
                Expanded(
                  child: d == AppDestination.vender
                      ? _SellKey(onTap: () => onSelect(d))
                      : _BarItem(
                          destination: d,
                          selected: d == highlighted,
                          onTap: () => onSelect(d),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    final icon = Icon(
      selected ? destination.selectedIcon : destination.icon,
      color: color,
      size: 24,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            selected
                ? NeuWell(
                    radius: 16,
                    intensity: 0.7,
                    child: SizedBox(
                      width: 56,
                      height: 32,
                      child: Center(child: icon),
                    ),
                  )
                : SizedBox(width: 56, height: 32, child: Center(child: icon)),
            const SizedBox(height: 4),
            // Con letra amplia se achica en vez de cortarse ("Inventa…").
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                destination.label,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tecla redonda esmeralda en el centro de la barra: vender es la acción
/// más frecuente, siempre a un toque y al alcance del pulgar.
class _SellKey extends StatelessWidget {
  const _SellKey({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: 'Vender',
      excludeSemantics: true,
      // Con letra grande se reduce en vez de salirse de la barra.
      child: ShrinkToFit(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Material(
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              elevation: 4,
              shadowColor: brand.money.withValues(alpha: 0.5),
              child: Ink(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(brand.money, Colors.white, 0.16)!,
                      Color.lerp(brand.money, Colors.black, 0.12)!,
                    ],
                  ),
                ),
                child: InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onTap();
                  },
                  child: SizedBox.square(
                    dimension: 50,
                    child: Icon(
                      Icons.add_rounded,
                      color: brand.onMoney,
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Vender',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.extended,
    required this.current,
    required this.onSelect,
    required this.onLock,
  });

  final bool extended;
  final AppDestination current;
  final ValueChanged<AppDestination> onSelect;
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: NeuSurface(
        level: 2,
        radius: 26,
        child: SizedBox(
          width: extended ? 280 : 92,
          child: Column(
            crossAxisAlignment: extended
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  extended ? CaseritoSpacing.lg : 0,
                  CaseritoSpacing.lg,
                  extended ? CaseritoSpacing.lg : 0,
                  CaseritoSpacing.xl,
                ),
                child: extended
                    ? const CaseritoLogo(size: 40, showName: true)
                    : const CaseritoLogo(size: 44),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CaseritoSpacing.sm,
                  ),
                  children: [
                    for (final d in AppDestination.values)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: CaseritoSpacing.xs,
                        ),
                        child: _SideItem(
                          destination: d,
                          extended: extended,
                          selected: d == current,
                          onTap: () => onSelect(d),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(CaseritoSpacing.sm),
                child: Tooltip(
                  message: 'Bloquear (pedir PIN)',
                  child: TextButton.icon(
                    onPressed: onLock,
                    icon: Icon(Icons.lock_outline_rounded, color: scheme.error),
                    label: extended
                        ? Text(
                            'Bloquear',
                            style: TextStyle(color: scheme.error),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.destination,
    required this.extended,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool extended;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    final shortcut = 'Ctrl+${destination.index + 1}';
    final icon = Icon(
      selected ? destination.selectedIcon : destination.icon,
      color: color,
    );

    final content = extended
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: CaseritoSpacing.md),
            child: Row(
              children: [
                icon,
                const SizedBox(width: CaseritoSpacing.sm),
                Expanded(
                  child: Text(
                    destination.desktopLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ),
                Text(
                  shortcut,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          )
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(height: 2),
              // Con letra amplia se achica en vez de cortarse ("Inventa…").
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  destination.label,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(color: color),
                ),
              ),
            ],
          );

    final box = SizedBox(height: extended ? 52 : 64, child: content);

    return Tooltip(
      message: '${destination.desktopLabel} ($shortcut)',
      waitDuration: const Duration(milliseconds: 600),
      child: Semantics(
        button: true,
        selected: selected,
        label: destination.desktopLabel,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CaseritoRadii.md),
          child: selected
              ? NeuWell(radius: CaseritoRadii.md, intensity: 0.8, child: box)
              : box,
        ),
      ),
    );
  }
}
