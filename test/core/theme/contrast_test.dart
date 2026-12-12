import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/theme/caserito_theme.dart';

/// Contraste WCAG 2.x entre dos colores opacos.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('claro', CaseritoTheme.light()),
    ('oscuro', CaseritoTheme.dark()),
  ]) {
    final s = theme.colorScheme;
    final status = theme.extension<CaseritoStatusColors>()!;
    final brand = theme.extension<CaseritoBrandColors>()!;
    final cats = theme.extension<CaseritoCategoryColors>()!;

    group('Contraste tema $name', () {
      // Texto: 4.5:1 (WCAG AA, texto normal).
      final textPairs = <String, (Color, Color)>{
        'onSurface/surface': (s.onSurface, s.surface),
        'onSurfaceVariant/surface': (s.onSurfaceVariant, s.surface),
        'onSurface/card': (s.onSurface, s.surfaceContainerLowest),
        'onSurfaceVariant/card': (s.onSurfaceVariant, s.surfaceContainerLowest),
        'onSurfaceVariant/surfaceContainerHighest': (
          s.onSurfaceVariant,
          s.surfaceContainerHighest,
        ),
        'onPrimary/primary': (s.onPrimary, s.primary),
        'onPrimaryContainer/primaryContainer': (
          s.onPrimaryContainer,
          s.primaryContainer,
        ),
        'onSecondary/secondary': (s.onSecondary, s.secondary),
        'onSecondaryContainer/secondaryContainer': (
          s.onSecondaryContainer,
          s.secondaryContainer,
        ),
        'onTertiary/tertiary': (s.onTertiary, s.tertiary),
        'onError/error': (s.onError, s.error),
        'onErrorContainer/errorContainer': (
          s.onErrorContainer,
          s.errorContainer,
        ),
        'error/card': (s.error, s.surfaceContainerLowest),
        'primary/card (enlaces y botón secundario)': (
          s.primary,
          s.surfaceContainerLowest,
        ),
        'primary/surface': (s.primary, s.surface),
        'onInverseSurface/inverseSurface': (
          s.onInverseSurface,
          s.inverseSurface,
        ),
        'onMoney/money': (brand.onMoney, brand.money),
        'onHero/hero': (brand.onHero, brand.heroBackground),
        'onHeroMuted/hero': (brand.onHeroMuted, brand.heroBackground),
        'heroAccent/heroRaised': (brand.heroAccent, brand.heroRaised),
        'onHero/heroRaised': (brand.onHero, brand.heroRaised),
        'positive/card': (brand.positive, s.surfaceContainerLowest),
        'negative/card': (brand.negative, s.surfaceContainerLowest),
        'warmText/surface': (brand.warmText, s.surface),
        'warmText/card': (brand.warmText, s.surfaceContainerLowest),
        for (final (i, (fg, bg)) in cats.tones.indexed) ...{
          'categoría $i fg/bg': (fg, bg),
        },
        for (final st in StockStatus.values) ...{
          'estado ${st.name} texto/chip': (
            status.of(st).foreground,
            status.of(st).background,
          ),
          'estado ${st.name} texto/card': (
            status.of(st).foreground,
            s.surfaceContainerLowest,
          ),
        },
      };
      textPairs.forEach((label, pair) {
        test('texto $label >= 4.5', () {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
        });
      });

      // Componentes no textuales (bordes de campos, barras): 3:1 (WCAG 1.4.11).
      final uiPairs = <String, (Color, Color)>{
        'outline/card (borde de campo)': (s.outline, s.surfaceContainerLowest),
        'outline/surface': (s.outline, s.surface),
        for (final st in StockStatus.values)
          'barra ${st.name}/card': (
            status.of(st).accent,
            s.surfaceContainerLowest,
          ),
      };
      uiPairs.forEach((label, pair) {
        test('UI $label >= 3', () {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(3.0));
        });
      });
    });
  }
}
