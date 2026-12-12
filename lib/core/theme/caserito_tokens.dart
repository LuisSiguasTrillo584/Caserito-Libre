import 'package:flutter/material.dart';

/// Espaciado en múltiplos de 4 dp.
abstract final class CaseritoSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Radios de esquina. Grandes y amables en móvil; la versión de escritorio
/// usa [CaseritoRadii.sm] en tablas para no verse pesada.
abstract final class CaseritoRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 20;
  static const double sheet = 24;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius field = BorderRadius.all(Radius.circular(md));
  static const BorderRadius sell = BorderRadius.all(Radius.circular(xl));
}

/// Tamaños táctiles y de componentes. Nada interactivo baja de 48 dp.
abstract final class CaseritoSizes {
  static const double minTap = 48;
  static const double button = 56;
  static const double sellButton = 60;
  static const double field = 56;
  static const double listRow = 72;
  static const double pinKey = 72;
  static const double icon = 24;
  static const double statusBar = 6;
}

/// Breakpoints del layout adaptativo.
abstract final class CaseritoBreakpoints {
  /// Por debajo: móvil (navegación inferior).
  static const double tablet = 600;

  /// Por encima: escritorio (NavigationRail / menú lateral, tablas).
  static const double desktop = 1024;
}

/// Duraciones y curvas. Cortas: la app es una herramienta de trabajo.
///
/// Reglas (Emil Kowalski): animar solo con propósito; nada en acciones de
/// teclado; entrar con ease-out fuerte; nada por encima de 300 ms salvo
/// hojas y avisos; con "reducir movimiento", solo fundidos.
abstract final class CaseritoMotion {
  static const Duration press = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration entrance = Duration(milliseconds: 280);
  static const Duration sheet = Duration(milliseconds: 320);

  /// Ease-out fuerte para entradas y respuestas.
  static const Curve out = Cubic(0.23, 1, 0.32, 1);

  /// Movimiento en pantalla (ease-in-out fuerte).
  static const Curve inOut = Cubic(0.77, 0, 0.175, 1);

  /// Hojas deslizables (curva tipo iOS).
  static const Curve drawer = Cubic(0.32, 0.72, 0, 1);

  /// Retrasos de cascada no uniformes (más rápidos al final).
  static const List<int> staggerMs = [0, 45, 80, 110, 135, 155, 170, 185];
  static Duration stagger(int i) =>
      Duration(milliseconds: staggerMs[i.clamp(0, staggerMs.length - 1)]);

  /// Animación de hojas (bottom sheets) de la app.
  static const sheetStyle = AnimationStyle(
    duration: sheet,
    reverseDuration: Duration(milliseconds: 220),
    curve: drawer,
  );
}
