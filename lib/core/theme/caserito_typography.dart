import 'package:flutter/material.dart';

/// Tipografías disponibles (máximo 10, todas con licencia SIL OFL 1.1 y
/// autoalojadas en `assets/fonts/`). Todas tienen buena lectura en pantalla,
/// soportan tildes y ñ, y cifras de ancho fijo para alinear precios.
enum CaseritoFont {
  caserito(
    'Caserito (recomendada)',
    'Atkinson Hyperlegible + Plus Jakarta Sans. Máxima legibilidad.',
    body: 'AtkinsonHyperlegible',
    display: 'PlusJakartaSans',
  ),
  jakarta(
    'Plus Jakarta Sans',
    'Moderna y cálida.',
    body: 'PlusJakartaSans',
    display: 'PlusJakartaSans',
  ),
  inter(
    'Inter',
    'Neutra, la de muchas apps profesionales.',
    body: 'Inter',
    display: 'Inter',
  ),
  manrope(
    'Manrope',
    'Geométrica y elegante.',
    body: 'Manrope',
    display: 'Manrope',
  ),
  dmSans('DM Sans', 'Limpia y compacta.', body: 'DMSans', display: 'DMSans'),
  lexend(
    'Lexend',
    'Pensada para leer con menos esfuerzo.',
    body: 'Lexend',
    display: 'Lexend',
  ),
  figtree(
    'Figtree',
    'Amable y redondeada.',
    body: 'Figtree',
    display: 'Figtree',
  ),
  nunitoSans(
    'Nunito Sans',
    'Suave, con curvas abiertas.',
    body: 'NunitoSans',
    display: 'NunitoSans',
  ),
  sourceSans(
    'Source Sans 3',
    'Clásica de Adobe, muy clara.',
    body: 'SourceSans3',
    display: 'SourceSans3',
  ),
  ibmPlex(
    'IBM Plex Sans',
    'Técnica y seria, estilo corporativo.',
    body: 'IBMPlexSans',
    display: 'IBMPlexSans',
  );

  const CaseritoFont(
    this.label,
    this.description, {
    required this.body,
    required this.display,
  });

  final String label;
  final String description;

  /// Familia para textos.
  final String body;

  /// Familia para títulos y montos.
  final String display;

  /// Busca una opción por nombre; si no existe, devuelve la recomendada.
  static CaseritoFont fromName(String? name) => CaseritoFont.values.firstWhere(
    (f) => f.name == name,
    orElse: () => CaseritoFont.caserito,
  );
}

/// Escala tipográfica de Caserito.
///
/// Tamaños un paso más grandes que el estándar de Material (texto base
/// 17 sp) pensando en vista cansada y luz de tienda.
abstract final class CaseritoTypography {
  static const _tabular = [FontFeature.tabularFigures()];

  static FontWeight _w(int weight) => FontWeight.values[(weight ~/ 100) - 1];

  // Las fuentes variables necesitan el eje de peso explícito; en las
  // estáticas (Atkinson) se ignora y manda fontWeight.
  static TextStyle _display(String family, double size, double h, int w) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: h,
        fontWeight: _w(w),
        fontVariations: [FontVariation.weight(w.toDouble())],
        fontFeatures: _tabular,
        letterSpacing: -0.2,
      );

  static TextStyle _body(String family, double size, double h, int w) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: h,
        fontWeight: _w(w),
        fontVariations: [FontVariation.weight(w.toDouble())],
        letterSpacing: 0.1,
      );

  static TextTheme textTheme([CaseritoFont font = CaseritoFont.caserito]) {
    final d = font.display;
    final b = font.body;
    return TextTheme(
      displayLarge: _display(d, 44, 1.1, 800),
      displayMedium: _display(d, 36, 1.12, 800),
      displaySmall: _display(d, 30, 1.15, 800),
      headlineLarge: _display(d, 28, 1.2, 700),
      headlineMedium: _display(d, 24, 1.25, 700),
      headlineSmall: _display(d, 22, 1.27, 700),
      titleLarge: _display(d, 20, 1.3, 700),
      titleMedium: _body(b, 17, 1.35, 700),
      titleSmall: _body(b, 15, 1.35, 700),
      bodyLarge: _body(b, 17, 1.45, 400),
      bodyMedium: _body(b, 16, 1.45, 400),
      bodySmall: _body(b, 14, 1.4, 400),
      labelLarge: _body(b, 16, 1.25, 700),
      labelMedium: _body(b, 14, 1.25, 700),
      labelSmall: _body(b, 13, 1.2, 700),
    );
  }

  /// Estilo para montos (cifras alineadas) con la fuente de títulos del
  /// tema activo.
  static TextStyle money(
    BuildContext context,
    double size, {
    int weight = 700,
  }) {
    final family = Theme.of(context).textTheme.titleLarge?.fontFamily;
    return _display(
      family ?? CaseritoFont.caserito.display,
      size,
      1.2,
      weight,
    ).copyWith(letterSpacing: 0);
  }

  /// Serifa elegante (Playfair Display) para nombres de producto y títulos
  /// de fichas, como en una tarjeta de tienda fina. No se usa en textos
  /// largos ni montos: ahí se lee mejor sin serifa.
  static TextStyle serif(double size, {int weight = 600}) => TextStyle(
    fontFamily: 'PlayfairDisplay',
    fontSize: size,
    height: 1.12,
    fontWeight: _w(weight),
    fontVariations: [FontVariation.weight(weight.toDouble())],
    letterSpacing: 0,
  );
}
