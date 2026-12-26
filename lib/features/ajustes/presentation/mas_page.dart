import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/destinations.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/bloqueo_automatico.dart';
import '../../acceso/presentation/cambiar_pin_sheet.dart';
import '../../acceso/presentation/codigo_rescate_widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../encargos/presentation/widgets/lista_hoy_card.dart';
import '../../inventario/data/productos_ejemplo.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../legal/hoja_legal.dart';
import '../../legal/textos_legales.dart';
import '../../../data/datos_cargados.dart';
import '../../../data/tiendas.dart';
import 'appearance_controller.dart';
import 'tamano_letra.dart';
import '../data/contacto.dart';
import 'acerca_page.dart' show creatorEmail;

/// Más (móvil) / Ajustes (escritorio): accesos secundarios y apariencia.
class MasPage extends ConsumerStatefulWidget {
  const MasPage({super.key});

  @override
  ConsumerState<MasPage> createState() => _MasPageState();
}

class _MasPageState extends ConsumerState<MasPage> {
  /// La opción abierta (solo una a la vez, como preguntas).
  String? _open;

  void _undoSnack(String text, VoidCallback undo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          duration: const Duration(seconds: 6),
          action: SnackBarAction(label: 'Deshacer', onPressed: undo),
        ),
      );
  }

  Future<void> _resetPractice(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: '¿Empezar la práctica de nuevo?',
      message:
          'Se borra lo que hiciste en la tienda de práctica y vuelve con sus '
          'ejemplos. Tu tienda real no cambia.',
      confirmLabel: 'Empezar de nuevo',
    );
    if (!ok || !mounted) return;
    await resetPracticeStore(ref);
  }

  Future<void> _removeExamples(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: '¿Quitar los productos de ejemplo?',
      message:
          'Se quitan solo los productos de ejemplo. Los que creaste tú y '
          'las ventas ya registradas no cambian.',
      confirmLabel: 'Quitar',
    );
    if (!ok || !mounted) return;
    final inv = ref.read(inventoryProvider.notifier);
    final removed = inv.removeExamples();
    if (removed.isEmpty) return;
    _undoSnack(
      'Se quitaron ${removed.length} productos de ejemplo',
      () => inv.restoreTypes(removed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(appearanceProvider);
    final controller = ref.read(appearanceProvider.notifier);
    final theme = Theme.of(context);
    final isMobile =
        MediaQuery.sizeOf(context).width < CaseritoBreakpoints.tablet;

    Widget section(String title, Widget child, {String? subtitle}) => Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleLarge),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: CaseritoSpacing.md),
          child,
        ],
      ),
    );

    Widget pregunta(
      String id,
      String title,
      IconData icon,
      Widget child, {
      String? summary,
      String? subtitle,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
      child: PreguntaPlegable(
        title: title,
        icon: icon,
        summary: summary,
        subtitle: subtitle,
        open: _open == id,
        onToggle: () => setState(() => _open = _open == id ? null : id),
        child: child,
      ),
    );

    final practice = ref.watch(isPracticeProvider);
    final hasExamples =
        !practice && ref.watch(inventoryProvider).any(isExampleProduct);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: isMobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(title: isMobile ? 'Más' : 'Ajustes'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CaseritoSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ListaHoyCard(),
                const SizedBox(height: CaseritoSpacing.xl),
                if (isMobile)
                  section(
                    'Secciones',
                    // Cuadrícula 2 × 2: teclas grandes, fáciles de tocar.
                    LayoutBuilder(
                      builder: (context, c) {
                        const gap = CaseritoSpacing.md;
                        final w = (c.maxWidth - gap) / 2;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final d in [
                              AppDestination.compras,
                              AppDestination.fiados,
                              AppDestination.encargos,
                              AppDestination.reportes,
                            ])
                              SizedBox(
                                width: w,
                                child: NeuPressable(
                                  onPressed: () => context.go(d.path),
                                  semanticLabel: d.desktopLabel,
                                  radius: CaseritoRadii.lg,
                                  minSize: const Size(double.infinity, 88),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        d.icon,
                                        color: theme.colorScheme.primary,
                                        size: 28,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        d.desktopLabel,
                                        style: theme.textTheme.labelLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                pregunta(
                  'tema',
                  'Tema',
                  Icons.palette_outlined,
                  summary: switch (appearance.themeMode) {
                    ThemeMode.light => 'Claro',
                    ThemeMode.dark => 'Oscuro',
                    ThemeMode.system => 'Automático',
                  },
                  subtitle:
                      'Automático usa el modo claro u oscuro que tenga el '
                      'celular o la computadora.',
                  NeuSegmented<ThemeMode>(
                    selected: appearance.themeMode,
                    onChanged: controller.setThemeMode,
                    segments: const [
                      NeuSegment(
                        value: ThemeMode.light,
                        label: 'Claro',
                        icon: Icons.light_mode_outlined,
                      ),
                      NeuSegment(
                        value: ThemeMode.dark,
                        label: 'Oscuro',
                        icon: Icons.dark_mode_outlined,
                      ),
                      NeuSegment(
                        value: ThemeMode.system,
                        label: 'Automático',
                        icon: Icons.settings_suggest_outlined,
                      ),
                    ],
                  ),
                ),
                pregunta(
                  'letra',
                  'Tamaño de letra',
                  Icons.format_size_rounded,
                  summary: appearance.textSize.label,
                  subtitle:
                      'Desliza para elegir. Compacta muestra más en pantalla; '
                      'amplia se lee mejor.',
                  TextSizeSlider(
                    value: appearance.textSize,
                    onChanged: controller.setTextSize,
                  ),
                ),
                pregunta(
                  'tipografia',
                  'Tipografía',
                  Icons.font_download_outlined,
                  summary: appearance.font.label,
                  subtitle: 'Elige la letra que te resulte más cómoda.',
                  FontPicker(
                    selected: appearance.font,
                    onChanged: controller.setFont,
                  ),
                ),
                // Los respaldos son solo de la tienda real.
                if (ref.watch(databaseProvider) != null && !practice)
                  pregunta(
                    'respaldos',
                    'Respaldos',
                    Icons.backup_outlined,
                    summary: 'Copia cifrada de tus datos',
                    subtitle:
                        'Guarda una copia cifrada de tus datos fuera del '
                        'equipo, por si se pierde o se daña.',
                    SecondaryButton(
                      label: 'Respaldos',
                      icon: Icons.backup_outlined,
                      expand: true,
                      onPressed: () => context.push('/respaldos'),
                    ),
                  ),
                pregunta(
                  'seguridad',
                  'Seguridad',
                  Icons.lock_outline_rounded,
                  summary: 'PIN, código de rescate y bloqueo',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (ref.watch(pinVerifierProvider).canChange) ...[
                        SecondaryButton(
                          label: 'Cambiar PIN',
                          icon: Icons.password_rounded,
                          expand: true,
                          onPressed: () => showChangePinSheet(context),
                        ),
                        const SizedBox(height: CaseritoSpacing.sm),
                        if (!ref.watch(pinVerifierProvider).hasRescue)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: CaseritoSpacing.xs,
                            ),
                            child: Text(
                              'Aún no tienes código de rescate. Créalo por si '
                              'olvidas tu PIN.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: context.statusColors.low.foreground,
                              ),
                            ),
                          ),
                        SecondaryButton(
                          label: ref.watch(pinVerifierProvider).hasRescue
                              ? 'Código de rescate nuevo'
                              : 'Crear código de rescate',
                          icon: Icons.key_rounded,
                          expand: true,
                          onPressed: () async {
                            final made = await showNewRescueCodeSheet(context);
                            if (made && mounted) setState(() {});
                          },
                        ),
                        const SizedBox(height: CaseritoSpacing.sm),
                      ],
                      Text(
                        'Pedir el PIN si sales de la app por más de:',
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: CaseritoSpacing.xs),
                      NeuSegmented<int>(
                        selected: ref.watch(autoLockProvider),
                        onChanged: ref.read(autoLockProvider.notifier).set,
                        segments: [
                          for (final m in autoLockOptions)
                            NeuSegment(value: m, label: '$m min'),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          top: CaseritoSpacing.xs,
                          bottom: CaseritoSpacing.sm,
                        ),
                        child: Text(
                          'Sugerido: $defaultAutoLockMinutes min. Así nadie ve '
                          'tus cuentas si dejas el celular abierto.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      SecondaryButton(
                        label: 'Bloquear ahora',
                        icon: Icons.lock_outline_rounded,
                        expand: true,
                        onPressed: () =>
                            ref.read(sessionProvider.notifier).lock(),
                      ),
                    ],
                  ),
                ),
                if (kDebugMode)
                  pregunta(
                    'desarrollo',
                    'Desarrollo',
                    Icons.widgets_outlined,
                    summary: 'Galería de componentes',
                    SecondaryButton(
                      label: 'Galería de componentes',
                      icon: Icons.widgets_outlined,
                      expand: true,
                      onPressed: () => context.push('/dev/componentes'),
                    ),
                  ),
                pregunta(
                  'practica',
                  'Tienda de práctica',
                  Icons.school_outlined,
                  summary: practice
                      ? 'Estás practicando'
                      : 'Para aprender sin tocar tu tienda',
                  subtitle: practice
                      ? 'Lo que hagas aquí no toca tu tienda real.'
                      : 'Una tienda aparte con productos, ventas, fiados y '
                            'encargos de ejemplo.',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (practice) ...[
                        PrimaryButton(
                          label: 'Ir a mi tienda',
                          icon: Icons.storefront_outlined,
                          expand: true,
                          onPressed: () => switchStore(ref, StoreKind.real),
                        ),
                        const SizedBox(height: CaseritoSpacing.sm),
                        SecondaryButton(
                          label: 'Empezar la práctica de nuevo',
                          icon: Icons.restart_alt_rounded,
                          expand: true,
                          onPressed: () => _resetPractice(context),
                        ),
                      ] else ...[
                        SecondaryButton(
                          label: 'Abrir la tienda de práctica',
                          icon: Icons.school_outlined,
                          expand: true,
                          onPressed: () => switchStore(ref, StoreKind.practica),
                        ),
                        // Instalaciones antiguas: ejemplos en la tienda real.
                        if (hasExamples) ...[
                          const SizedBox(height: CaseritoSpacing.md),
                          Text(
                            'Tu tienda todavía tiene productos de ejemplo de '
                            'una versión anterior.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: CaseritoSpacing.xs),
                          SecondaryButton(
                            label: 'Quitar productos de ejemplo',
                            icon: Icons.remove_circle_outline_rounded,
                            expand: true,
                            onPressed: () => _removeExamples(context),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                pregunta(
                  'mejoras',
                  'Mejoras',
                  Icons.lightbulb_outline_rounded,
                  summary: 'Envía una sugerencia',
                  subtitle:
                      'Comparte tu opinión con el desarrollador: qué te gusta, '
                      'qué falta o qué podría ser más fácil.',
                  SecondaryButton(
                    label: 'Enviar una sugerencia',
                    icon: Icons.lightbulb_outline_rounded,
                    expand: true,
                    onPressed: () async {
                      final opened = await emailDeveloper(
                        ContactTopic.mejoras,
                        body:
                            'Hola, tengo una sugerencia para Caserito:\n\n'
                            '(Escribe aquí qué te gustaría mejorar o '
                            'agregar.)',
                      );
                      if (!opened && context.mounted) {
                        await Clipboard.setData(
                          const ClipboardData(text: creatorEmail),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No hay app de correo. Se copió la '
                                'dirección: $creatorEmail',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
                pregunta(
                  'legal',
                  'Términos y privacidad',
                  Icons.policy_outlined,
                  summary: 'Tus datos se quedan en tu equipo',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SecondaryButton(
                        label: 'Términos de uso',
                        icon: Icons.description_outlined,
                        expand: true,
                        onPressed: () => showLegalSheet(context, termsOfUse),
                      ),
                      const SizedBox(height: CaseritoSpacing.sm),
                      SecondaryButton(
                        label: 'Aviso de privacidad',
                        icon: Icons.privacy_tip_outlined,
                        expand: true,
                        onPressed: () => showLegalSheet(context, privacyNotice),
                      ),
                    ],
                  ),
                ),
                pregunta(
                  'acerca',
                  'Acerca de',
                  Icons.info_outline_rounded,
                  summary: 'Versión y creador',
                  SecondaryButton(
                    label: 'Acerca de Caserito',
                    icon: Icons.info_outline_rounded,
                    expand: true,
                    onPressed: () => context.push('/acerca'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
