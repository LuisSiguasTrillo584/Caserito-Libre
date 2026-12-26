import 'package:flutter/material.dart';

/// Paleta base de Caserito, dirección visual B "Tienda viva".
///
/// Son valores crudos. Las pantallas no deben usarlos directamente:
/// leen el [ColorScheme] o las extensiones de tema ([CaseritoBrandColors],
/// [CaseritoStatusColors]) para que el modo oscuro funcione solo.
///
/// Cada par texto/fondo está verificado con contraste WCAG AA (4.5:1 o más)
/// en `test/core/theme/contrast_test.dart`.
abstract final class CaseritoPalette {
  // Azul marino: navegación, gestión, encabezados.
  static const navy = Color(0xFF12355B);
  static const navyDeep = Color(0xFF0B2440);
  static const navyRaised = Color(0xFF1E4A78);
  static const navyTint = Color(0xFFDCE8F5);
  static const navyOnDarkText = Color(0xFFB9CCE3);
  static const skyDark = Color(0xFF9CC8FF);

  // Verde esmeralda: "entra dinero" (vender, cobrar).
  static const emerald = Color(0xFF0B7A55);
  static const emeraldDeep = Color(0xFF0B4F38);
  static const emeraldTint = Color(0xFFDDF4EA);
  static const mint = Color(0xFF7FE0B8);
  static const mintDark = Color(0xFF3DD9A0);

  // Neutros "lino": crema cálida, como papel de cuaderno de bodega. Base
  // del relieve suave: las tarjetas tienen el mismo color que el fondo y se
  // separan con luz (arriba a la izquierda) y sombra cálida (abajo a la
  // derecha).
  static const linen = Color(0xFFF2EDE5);
  static const linenLight = Color(0xFFFAF7F2);
  static const linenWell = Color(0xFFE7E1D7);
  static const linenHighest = Color(0xFFDDD5C9);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF221F1C);
  static const inkMuted = Color(0xFF5C564E);
  static const line = Color(0xFF7A746B);
  static const lineSoft = Color(0xFFD6CEC2);

  // Luz y sombra del relieve (claro). La sombra es cálida, no gris.
  static const neuHighlight = Color(0xF2FFFFFF);
  static const neuShade = Color(0x80B8A994);

  // Terracota: acento cálido para el toldo, ilustraciones y saludos.
  static const terracotta = Color(0xFFB4461A);
  static const terracottaDeep = Color(0xFF9A3412);
  static const terracottaTint = Color(0xFFF8DCCB);
  static const terracottaDark = Color(0xFFF2A07B);

  // Fondo oscuro: carbón cálido.
  static const night = Color(0xFF1E1A17);
  static const nightLow = Color(0xFF221E1A);
  static const nightMid = Color(0xFF26211D);
  static const nightHigh = Color(0xFF2E2823);
  static const nightHighest = Color(0xFF38312B);
  static const snow = Color(0xFFEFE9E1);
  static const snowMuted = Color(0xFFB5ACA0);
  static const nightLine = Color(0xFF8A8178);
  static const nightLineSoft = Color(0xFF3A332D);
  static const nightWell = Color(0xFF161310);

  // Luz y sombra del relieve (oscuro).
  static const neuHighlightDark = Color(0x14FFFFFF);
  static const neuShadeDark = Color(0x99000000);

  // Error y borrar: rojo ladrillo suave, de la misma familia que los
  // estados.
  static const red = Color(0xFF8C3A26);
  static const redTint = Color(0xFFF3CFC4);
  static const redDeep = Color(0xFF5A2114);
  static const redDark = Color(0xFFF2B5A3);
}
