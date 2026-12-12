import 'package:flutter/material.dart';

import 'caserito_palette.dart';

/// Estado de stock de un producto o lote.
enum StockStatus {
  normal('Normal', Icons.check_circle_rounded),
  low('Stock bajo', Icons.trending_down_rounded),
  out('Agotado', Icons.remove_shopping_cart_rounded),
  expiring('Por vencer', Icons.event_busy_rounded);

  const StockStatus(this.label, this.icon);

  /// Texto que acompaña siempre al color (nunca solo color).
  final String label;
  final IconData icon;
}

/// Colores de un estado: texto, fondo del chip y barra de acento.
@immutable
class StatusTone {
  const StatusTone({
    required this.foreground,
    required this.background,
    required this.accent,
  });

  final Color foreground;
  final Color background;
  final Color accent;

  static StatusTone lerp(StatusTone a, StatusTone b, double t) => StatusTone(
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
    background: Color.lerp(a.background, b.background, t)!,
    accent: Color.lerp(a.accent, b.accent, t)!,
  );
}

/// Colores de estado de inventario. "Por vencer" va en violeta (no naranja)
/// para no confundirse con "Stock bajo", también con daltonismo.
@immutable
class CaseritoStatusColors extends ThemeExtension<CaseritoStatusColors> {
  const CaseritoStatusColors({
    required this.normal,
    required this.low,
    required this.out,
    required this.expiring,
  });

  final StatusTone normal;
  final StatusTone low;
  final StatusTone out;
  final StatusTone expiring;

  StatusTone of(StockStatus status) => switch (status) {
    StockStatus.normal => normal,
    StockStatus.low => low,
    StockStatus.out => out,
    StockStatus.expiring => expiring,
  };

  static const light = CaseritoStatusColors(
    normal: StatusTone(
      foreground: Color(0xFF0B6B4B),
      background: Color(0xFFDDF4EA),
      accent: CaseritoPalette.emerald,
    ),
    low: StatusTone(
      foreground: Color(0xFF8A4B00),
      background: Color(0xFFFCEFD6),
      accent: Color(0xFFC97A00),
    ),
    out: StatusTone(
      foreground: Color(0xFFA61B1B),
      background: Color(0xFFFBE3E1),
      accent: Color(0xFFA61B1B),
    ),
    expiring: StatusTone(
      foreground: Color(0xFF5B2BB5),
      background: Color(0xFFECE6FA),
      accent: Color(0xFF5B2BB5),
    ),
  );

  static const dark = CaseritoStatusColors(
    normal: StatusTone(
      foreground: Color(0xFF6EE7B7),
      background: Color(0xFF0F3A2C),
      accent: Color(0xFF3DD9A0),
    ),
    low: StatusTone(
      foreground: Color(0xFFFFC46B),
      background: Color(0xFF3A2A0C),
      accent: Color(0xFFFFB547),
    ),
    out: StatusTone(
      foreground: Color(0xFFFF9C94),
      background: Color(0xFF3D1414),
      accent: Color(0xFFFF8178),
    ),
    expiring: StatusTone(
      foreground: Color(0xFFC9B2FF),
      background: Color(0xFF2C1E4D),
      accent: Color(0xFFB399FF),
    ),
  );

  @override
  CaseritoStatusColors copyWith({
    StatusTone? normal,
    StatusTone? low,
    StatusTone? out,
    StatusTone? expiring,
  }) => CaseritoStatusColors(
    normal: normal ?? this.normal,
    low: low ?? this.low,
    out: out ?? this.out,
    expiring: expiring ?? this.expiring,
  );

  @override
  CaseritoStatusColors lerp(CaseritoStatusColors? other, double t) {
    if (other == null) return this;
    return CaseritoStatusColors(
      normal: StatusTone.lerp(normal, other.normal, t),
      low: StatusTone.lerp(low, other.low, t),
      out: StatusTone.lerp(out, other.out, t),
      expiring: StatusTone.lerp(expiring, other.expiring, t),
    );
  }
}

/// Colores de marca que no caben en el [ColorScheme]:
/// - `money`: botón Vender / Cobrar (esmeralda).
/// - `hero*`: franja marina del encabezado con la cifra del día.
@immutable
class CaseritoBrandColors extends ThemeExtension<CaseritoBrandColors> {
  const CaseritoBrandColors({
    required this.money,
    required this.onMoney,
    required this.heroBackground,
    required this.heroRaised,
    required this.onHero,
    required this.onHeroMuted,
    required this.heroAccent,
    required this.positive,
    required this.negative,
    required this.warm,
    required this.warmText,
    required this.warmTint,
  });

  final Color money;
  final Color onMoney;
  final Color heroBackground;
  final Color heroRaised;
  final Color onHero;
  final Color onHeroMuted;
  final Color heroAccent;

  /// Variación positiva / negativa en textos (▲ / ▼), sobre la superficie.
  final Color positive;
  final Color negative;

  /// Acento cálido (terracota): toldo, ilustraciones, saludos. Nunca para
  /// acciones: el azul gestiona y el verde cobra.
  final Color warm;

  /// Terracota para texto sobre la superficie (contraste AA).
  final Color warmText;
  final Color warmTint;

  static const light = CaseritoBrandColors(
    money: CaseritoPalette.emerald,
    onMoney: CaseritoPalette.white,
    heroBackground: CaseritoPalette.navy,
    heroRaised: CaseritoPalette.navyRaised,
    onHero: CaseritoPalette.white,
    onHeroMuted: CaseritoPalette.navyOnDarkText,
    heroAccent: CaseritoPalette.mint,
    positive: Color(0xFF0B6B4B),
    negative: CaseritoPalette.red,
    warm: CaseritoPalette.terracotta,
    warmText: CaseritoPalette.terracottaDeep,
    warmTint: CaseritoPalette.terracottaTint,
  );

  static const dark = CaseritoBrandColors(
    money: CaseritoPalette.emerald,
    onMoney: CaseritoPalette.white,
    heroBackground: Color(0xFF102C4A),
    heroRaised: CaseritoPalette.navyRaised,
    onHero: CaseritoPalette.white,
    onHeroMuted: CaseritoPalette.navyOnDarkText,
    heroAccent: CaseritoPalette.mint,
    positive: Color(0xFF6EE7B7),
    negative: Color(0xFFFF9C94),
    warm: CaseritoPalette.terracotta,
    warmText: CaseritoPalette.terracottaDark,
    warmTint: Color(0xFF3D2216),
  );

  @override
  CaseritoBrandColors copyWith({
    Color? money,
    Color? onMoney,
    Color? heroBackground,
    Color? heroRaised,
    Color? onHero,
    Color? onHeroMuted,
    Color? heroAccent,
    Color? positive,
    Color? negative,
    Color? warm,
    Color? warmText,
    Color? warmTint,
  }) => CaseritoBrandColors(
    money: money ?? this.money,
    onMoney: onMoney ?? this.onMoney,
    heroBackground: heroBackground ?? this.heroBackground,
    heroRaised: heroRaised ?? this.heroRaised,
    onHero: onHero ?? this.onHero,
    onHeroMuted: onHeroMuted ?? this.onHeroMuted,
    heroAccent: heroAccent ?? this.heroAccent,
    positive: positive ?? this.positive,
    negative: negative ?? this.negative,
    warm: warm ?? this.warm,
    warmText: warmText ?? this.warmText,
    warmTint: warmTint ?? this.warmTint,
  );

  @override
  CaseritoBrandColors lerp(CaseritoBrandColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CaseritoBrandColors(
      money: l(money, other.money),
      onMoney: l(onMoney, other.onMoney),
      heroBackground: l(heroBackground, other.heroBackground),
      heroRaised: l(heroRaised, other.heroRaised),
      onHero: l(onHero, other.onHero),
      onHeroMuted: l(onHeroMuted, other.onHeroMuted),
      heroAccent: l(heroAccent, other.heroAccent),
      positive: l(positive, other.positive),
      negative: l(negative, other.negative),
      warm: l(warm, other.warm),
      warmText: l(warmText, other.warmText),
      warmTint: l(warmTint, other.warmTint),
    );
  }
}

/// Accesos cortos: `context.statusColors`, `context.brand`.
extension CaseritoThemeContext on BuildContext {
  CaseritoStatusColors get statusColors =>
      Theme.of(this).extension<CaseritoStatusColors>()!;
  CaseritoBrandColors get brand =>
      Theme.of(this).extension<CaseritoBrandColors>()!;
}

/// Parámetros del relieve suave (neumorfismo) y de la textura del fondo.
///
/// La luz viene de arriba a la izquierda: [highlight] se proyecta hacia
/// arriba-izquierda y [shade] hacia abajo-derecha.
@immutable
class CaseritoDepth extends ThemeExtension<CaseritoDepth> {
  const CaseritoDepth({
    required this.base,
    required this.well,
    required this.highlight,
    required this.shade,
    required this.bevel,
    required this.textureOpacity,
  });

  /// Color de las superficies en relieve (igual al fondo).
  final Color base;

  /// Color de los huecos (campos, pistas de selectores).
  final Color well;
  final Color highlight;
  final Color shade;

  /// Filo de luz de 1 px en el borde superior (efecto físico).
  final Color bevel;

  /// Opacidad del grano del fondo (0 = sin textura).
  final double textureOpacity;

  static const light = CaseritoDepth(
    base: CaseritoPalette.linen,
    well: CaseritoPalette.linenWell,
    highlight: CaseritoPalette.neuHighlight,
    shade: CaseritoPalette.neuShade,
    bevel: Color(0xCCFFFFFF),
    textureOpacity: 0.6,
  );

  static const dark = CaseritoDepth(
    base: CaseritoPalette.night,
    well: CaseritoPalette.nightWell,
    highlight: CaseritoPalette.neuHighlightDark,
    shade: CaseritoPalette.neuShadeDark,
    bevel: Color(0x1AFFFFFF),
    textureOpacity: 0.35,
  );

  /// Sombras de una superficie elevada. [level] 0..3 (0 = plano).
  List<BoxShadow> raised(double level) {
    if (level <= 0) return const [];
    final d = 2.0 + level * 2.5;
    return [
      BoxShadow(color: highlight, offset: Offset(-d, -d), blurRadius: d * 2.4),
      BoxShadow(color: shade, offset: Offset(d, d), blurRadius: d * 2.6),
    ];
  }

  @override
  CaseritoDepth copyWith({
    Color? base,
    Color? well,
    Color? highlight,
    Color? shade,
    Color? bevel,
    double? textureOpacity,
  }) => CaseritoDepth(
    base: base ?? this.base,
    well: well ?? this.well,
    highlight: highlight ?? this.highlight,
    shade: shade ?? this.shade,
    bevel: bevel ?? this.bevel,
    textureOpacity: textureOpacity ?? this.textureOpacity,
  );

  @override
  CaseritoDepth lerp(CaseritoDepth? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CaseritoDepth(
      base: l(base, other.base),
      well: l(well, other.well),
      highlight: l(highlight, other.highlight),
      shade: l(shade, other.shade),
      bevel: l(bevel, other.bevel),
      textureOpacity:
          textureOpacity + (other.textureOpacity - textureOpacity) * t,
    );
  }
}

/// Acceso corto: `context.depth`.
extension CaseritoDepthContext on BuildContext {
  CaseritoDepth get depth => Theme.of(this).extension<CaseritoDepth>()!;
}

/// Tono de una categoría de productos: icono y fondo.
@immutable
class CategoryTone {
  const CategoryTone(this.icon, this.foreground, this.background);
  final IconData icon;
  final Color foreground;
  final Color background;
}

/// Colores e iconos por categoría. Dan vida a la grilla de productos y
/// ayudan a encontrar rápido (el ojo busca color antes que texto).
/// Categorías desconocidas reciben un tono estable según su nombre.
@immutable
class CaseritoCategoryColors extends ThemeExtension<CaseritoCategoryColors> {
  const CaseritoCategoryColors(this.tones);

  /// Seis tonos: ámbar, verde azulado, cielo, terracota, violeta, verde.
  final List<(Color fg, Color bg)> tones;

  static const _known = <String, (int, IconData)>{
    'panaderia': (0, Icons.bakery_dining_outlined),
    'bebidas': (1, Icons.local_drink_outlined),
    'lacteos': (2, Icons.egg_outlined),
    'abarrotes': (3, Icons.rice_bowl_outlined),
    'limpieza': (4, Icons.cleaning_services_outlined),
    'frescos': (5, Icons.eco_outlined),
    'golosinas': (4, Icons.cookie_outlined),
    'licores': (1, Icons.wine_bar_outlined),
    'higiene': (2, Icons.soap_outlined),
  };

  CategoryTone of(String? category) {
    final key = _normalize(category ?? '');
    final known = _known[key];
    final index = known?.$1 ?? (key.hashCode.abs() % tones.length);
    final (fg, bg) = tones[index];
    return CategoryTone(known?.$2 ?? Icons.shopping_bag_outlined, fg, bg);
  }

  static String _normalize(String s) {
    const from = 'áéíóúü';
    const to = 'aeiouu';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().trim().split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString();
  }

  static const light = CaseritoCategoryColors([
    (Color(0xFF8A4B00), Color(0xFFFBE9C8)),
    (Color(0xFF0F5E5A), Color(0xFFD4EFEC)),
    (Color(0xFF164E7A), Color(0xFFDCEAF7)),
    (Color(0xFF8F3412), Color(0xFFF8DCCB)),
    (Color(0xFF5B2BB5), Color(0xFFE9E1F8)),
    (Color(0xFF2F5E14), Color(0xFFDDEDCB)),
  ]);

  static const dark = CaseritoCategoryColors([
    (Color(0xFFFFC46B), Color(0xFF3A2A0C)),
    (Color(0xFF7FD9CF), Color(0xFF0E3330)),
    (Color(0xFF9CC8FF), Color(0xFF13304A)),
    (Color(0xFFF2A07B), Color(0xFF3D2216)),
    (Color(0xFFC9B2FF), Color(0xFF2C1E4D)),
    (Color(0xFFB5E08C), Color(0xFF213511)),
  ]);

  @override
  CaseritoCategoryColors copyWith({List<(Color, Color)>? tones}) =>
      CaseritoCategoryColors(tones ?? this.tones);

  @override
  CaseritoCategoryColors lerp(CaseritoCategoryColors? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

/// Acceso corto: `context.categories`.
extension CaseritoCategoryContext on BuildContext {
  CaseritoCategoryColors get categories =>
      Theme.of(this).extension<CaseritoCategoryColors>()!;
}
