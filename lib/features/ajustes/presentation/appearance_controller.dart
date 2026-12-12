import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/caserito_typography.dart';
import '../../../data/datos_cargados.dart';

/// Tamaño de la letra, en 5 pasos dentro de un rango seguro: ni tan chica
/// que cueste leer, ni tan grande que se partan las palabras. Se MULTIPLICA
/// por el tamaño de letra del celular, así que el zoom y la letra grande del
/// sistema siguen funcionando.
enum TextSize {
  compacta('Compacta', 0.9),
  algoCompacta('Algo compacta', 0.95),
  normal('Normal', 1.0),
  algoAmplia('Algo amplia', 1.08),
  amplia('Amplia', 1.15);

  const TextSize(this.label, this.factor);
  final String label;
  final double factor;
}

/// Preferencias visuales: tema, tipografía y tamaño de letra. Se guardan en
/// la base local y se recuerdan al reabrir la app.
@immutable
class AppearanceState {
  const AppearanceState({
    this.themeMode = ThemeMode.light,
    this.font = CaseritoFont.caserito,
    this.textSize = TextSize.normal,
  });

  final ThemeMode themeMode;
  final CaseritoFont font;
  final TextSize textSize;

  AppearanceState copyWith({
    ThemeMode? themeMode,
    CaseritoFont? font,
    TextSize? textSize,
  }) => AppearanceState(
    themeMode: themeMode ?? this.themeMode,
    font: font ?? this.font,
    textSize: textSize ?? this.textSize,
  );
}

class AppearanceController extends Notifier<AppearanceState> {
  // Solo para capturas en desarrollo:
  // --dart-define=CASERITO_TEMA=oscuro|claro|sistema
  // --dart-define=CASERITO_FUENTE=inter (nombre de CaseritoFont)
  // --dart-define=CASERITO_LETRA=compacta|algoCompacta|normal|algoAmplia|amplia
  static const _tema = String.fromEnvironment('CASERITO_TEMA');
  static const _fuente = String.fromEnvironment('CASERITO_FUENTE');
  static const _letra = String.fromEnvironment('CASERITO_LETRA');

  @override
  AppearanceState build() {
    // La apariencia es del equipo: se guarda en la tienda real.
    final loaded = ref.read(realLoadedDataProvider);
    // Las opciones de desarrollo (--dart-define) mandan sobre lo guardado.
    final ThemeMode theme = switch (_tema) {
      'oscuro' => ThemeMode.dark,
      'claro' => ThemeMode.light,
      'sistema' => ThemeMode.system,
      // Claro por defecto: es el estilo principal de la app.
      _ => loaded?.themeMode ?? ThemeMode.light,
    };
    return AppearanceState(
      themeMode: theme,
      font: _fuente.isNotEmpty
          ? CaseritoFont.fromName(_fuente)
          : (loaded?.font ?? CaseritoFont.caserito),
      textSize:
          TextSize.values.where((t) => t.name == _letra).firstOrNull ??
          loaded?.textSize ??
          TextSize.normal,
    );
  }

  void setThemeMode(ThemeMode mode) => state = state.copyWith(themeMode: mode);

  void setFont(CaseritoFont font) => state = state.copyWith(font: font);

  void setTextSize(TextSize size) => state = state.copyWith(textSize: size);
}

final appearanceProvider =
    NotifierProvider<AppearanceController, AppearanceState>(
      AppearanceController.new,
    );
