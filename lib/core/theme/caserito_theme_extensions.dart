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

/// Los estados van solo en cremas suaves, según lo que queda: crema, naranja
/// crema y rojo crema. El estante usa estos mismos tonos.
const _creamLight = StatusTone(
  foreground: Color(0xFF5C4A2E),
  background: Color(0xFFEFE6D3),
  accent: Color(0xFF8A7347),
);
const _orangeCreamLight = StatusTone(
  foreground: Color(0xFF6B4310),
  background: Color(0xFFF6DDBF),
  accent: Color(0xFFB0702A),
);
const _redCreamLight = StatusTone(
  foreground: Color(0xFF74301F),
  background: Color(0xFFF3CFC4),
  accent: Color(0xFFB0583F),
);
const _creamDark = StatusTone(
  foreground: Color(0xFFE6D3B0),
  background: Color(0xFF322A1E),
  accent: Color(0xFFB59B6C),
);
const _orangeCreamDark = StatusTone(
  foreground: Color(0xFFF0C890),
  background: Color(0xFF3A2C18),
  accent: Color(0xFFD9A05C),
);
const _redCreamDark = StatusTone(
  foreground: Color(0xFFF2B5A3),
  background: Color(0xFF40241C),
  accent: Color(0xFFD98A74),
);

/// Colores de estado de inventario. "Por vencer" comparte el naranja crema
/// con "Stock bajo": los distinguen el icono y la palabra, que siempre van.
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
    normal: _creamLight,
    low: _orangeCreamLight,
    out: _redCreamLight,
    expiring: _orangeCreamLight,
  );

  static const dark = CaseritoStatusColors(
    normal: _creamDark,
    low: _orangeCreamDark,
    out: _redCreamDark,
    expiring: _orangeCreamDark,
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
    negative: CaseritoPalette.redDark,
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
    required this.sheen,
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

  /// Cuánto blanco se mezcla en la esquina que mira a la luz (0 a 1). De
  /// noche va muy bajo: si no, deja una mancha gris detrás de las letras.
  final double sheen;

  /// Opacidad del grano del fondo (0 = sin textura).
  final double textureOpacity;

  static const light = CaseritoDepth(
    base: CaseritoPalette.linen,
    well: CaseritoPalette.linenWell,
    highlight: CaseritoPalette.neuHighlight,
    shade: CaseritoPalette.neuShade,
    bevel: Color(0xCCFFFFFF),
    sheen: 0.28,
    textureOpacity: 0.6,
  );

  static const dark = CaseritoDepth(
    base: CaseritoPalette.night,
    well: CaseritoPalette.nightWell,
    highlight: CaseritoPalette.neuHighlightDark,
    shade: CaseritoPalette.neuShadeDark,
    bevel: Color(0x1AFFFFFF),
    sheen: 0.05,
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
    double? sheen,
    double? textureOpacity,
  }) => CaseritoDepth(
    base: base ?? this.base,
    well: well ?? this.well,
    highlight: highlight ?? this.highlight,
    shade: shade ?? this.shade,
    bevel: bevel ?? this.bevel,
    sheen: sheen ?? this.sheen,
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
      sheen: sheen + (other.sheen - sheen) * t,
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

  /// Seis tonos: ámbar, verde azulado, cielo, terracota, rosa viejo, verde.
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
    (Color(0xFF7A3B4E), Color(0xFFF3DFE2)),
    (Color(0xFF2F5E14), Color(0xFFDDEDCB)),
  ]);

  static const dark = CaseritoCategoryColors([
    (Color(0xFFFFC46B), Color(0xFF3A2A0C)),
    (Color(0xFF7FD9CF), Color(0xFF0E3330)),
    (Color(0xFF9CC8FF), Color(0xFF13304A)),
    (Color(0xFFF2A07B), Color(0xFF3D2216)),
    (Color(0xFFE8BBC6), Color(0xFF3A2329)),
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

/// Colores del estante y de la lista de compra: madera, papel y envases.
/// Los estados van solo en cremas suaves (naranja crema y rojo crema) y
/// siempre acompañados de una palabra.
@immutable
class CaseritoShelf extends ThemeExtension<CaseritoShelf> {
  const CaseritoShelf({
    required this.wood,
    required this.woodLight,
    required this.paper,
    required this.glass,
    required this.outline,
    required this.content,
    required this.contentLow,
    required this.contentCritical,
    required this.low,
    required this.critical,
  });

  final Color wood;
  final Color woodLight;
  final Color paper;
  final Color glass;
  final Color outline;
  final Color content;
  final Color contentLow;
  final Color contentCritical;

  /// Queda poco o vence pronto.
  final StatusTone low;

  /// Por agotarse o agotado.
  final StatusTone critical;

  static const light = CaseritoShelf(
    wood: Color(0xFFD3BF9F),
    woodLight: Color(0xFFE9DAC0),
    paper: Color(0xFFFDFAF4),
    glass: Color(0xFFFDFBF7),
    outline: Color(0xFF6B5B43),
    content: Color(0xFFDCC39A),
    contentLow: Color(0xFFEDBB82),
    contentCritical: Color(0xFFE3A08C),
    low: _orangeCreamLight,
    critical: _redCreamLight,
  );

  static const dark = CaseritoShelf(
    wood: Color(0xFF54432F),
    woodLight: Color(0xFF6B573F),
    paper: Color(0xFF2A241F),
    glass: Color(0xFF2E2823),
    outline: Color(0xFFC9B595),
    content: Color(0xFF7D6847),
    contentLow: Color(0xFF9A6A35),
    contentCritical: Color(0xFF99574A),
    low: _orangeCreamDark,
    critical: _redCreamDark,
  );

  @override
  CaseritoShelf copyWith({
    Color? wood,
    Color? woodLight,
    Color? paper,
    Color? glass,
    Color? outline,
    Color? content,
    Color? contentLow,
    Color? contentCritical,
    StatusTone? low,
    StatusTone? critical,
  }) => CaseritoShelf(
    wood: wood ?? this.wood,
    woodLight: woodLight ?? this.woodLight,
    paper: paper ?? this.paper,
    glass: glass ?? this.glass,
    outline: outline ?? this.outline,
    content: content ?? this.content,
    contentLow: contentLow ?? this.contentLow,
    contentCritical: contentCritical ?? this.contentCritical,
    low: low ?? this.low,
    critical: critical ?? this.critical,
  );

  @override
  CaseritoShelf lerp(CaseritoShelf? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CaseritoShelf(
      wood: l(wood, other.wood),
      woodLight: l(woodLight, other.woodLight),
      paper: l(paper, other.paper),
      glass: l(glass, other.glass),
      outline: l(outline, other.outline),
      content: l(content, other.content),
      contentLow: l(contentLow, other.contentLow),
      contentCritical: l(contentCritical, other.contentCritical),
      low: StatusTone.lerp(low, other.low, t),
      critical: StatusTone.lerp(critical, other.critical, t),
    );
  }
}

/// Acceso corto: `context.shelf`.
extension CaseritoShelfContext on BuildContext {
  CaseritoShelf get shelf => Theme.of(this).extension<CaseritoShelf>()!;
}
