import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/illustrations/tiendita.dart';

/// Cartel tamaño A4 con el código QR del enlace, para imprimir y pegar.
/// Fondo blanco para gastar poca tinta.
class CartelPainter extends CustomPainter {
  CartelPainter({required this.name, required this.link})
    : _qr = QrImage(
        QrCode(
          payload: QrPayload.fromString(link),
          // Se lee aunque se manche o se arrugue un poco.
          errorCorrectLevel: QrErrorCorrectLevel.quartile,
        ),
      );

  final String name;
  final String link;
  final QrImage _qr;

  /// Medidas del dibujo; se agranda a lo que haga falta.
  static const size = Size(1000, 1414);

  static const _ink = Color(0xFF221F1C);
  static const _coral = Color(0xFFB4461A);

  @override
  void paint(Canvas canvas, Size box) {
    canvas
      ..save()
      ..scale(box.width / size.width, box.height / size.height)
      ..drawRect(Offset.zero & size, Paint()..color = Colors.white);

    // Toldo.
    const stripes = 14;
    final w = size.width / stripes;
    for (var i = 0; i < stripes; i += 2) {
      canvas.drawPath(
        Path()
          ..addRect(Rect.fromLTWH(i * w, 0, w, 56))
          ..addArc(Rect.fromLTWH(i * w, 56 - w / 2, w, w), 0, math.pi),
        Paint()..color = _coral,
      );
    }

    canvas
      ..save()
      ..translate(500 - 140, 118);
    TienditaPainter(
      progress: null,
      motion: TienditaMotion.none,
      ground: _ink,
    ).paint(canvas, const Size(280, 252));
    canvas.restore();

    _text(canvas, 'Mira lo que hay hoy', top: 392, size: 84, lines: 1);
    _text(canvas, name, top: 500, size: 50, lines: 2, color: _coral);

    // Código: módulos enteros, con su margen blanco alrededor.
    const side = 560.0;
    const left = (1000 - side) / 2;
    const top = 640.0;
    final n = _qr.moduleCount;
    final m = side / n;
    final dark = Path();
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        // Un pelo más grandes: que no queden rayitas entre ellos.
        if (_qr.isDark(r, c)) {
          dark.addRect(
            Rect.fromLTWH(left + c * m, top + r * m, m + 0.3, m + 0.3),
          );
        }
      }
    }
    canvas.drawPath(dark, Paint()..color = Colors.black);

    _text(
      canvas,
      'Apunta con la cámara de tu celular\ny arma tu pedido por WhatsApp',
      top: 1238,
      size: 40,
      lines: 2,
      serif: false,
    );
    _text(
      canvas,
      link.replaceFirst(RegExp(r'^https?://'), ''),
      top: 1354,
      size: 26,
      lines: 1,
      serif: false,
    );
    canvas.restore();
  }

  /// Texto centrado que se achica hasta entrar completo.
  void _text(
    Canvas canvas,
    String text, {
    required double top,
    required double size,
    required int lines,
    bool serif = true,
    Color color = _ink,
  }) {
    for (var s = size; ; s -= 2) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style:
              (serif
                      ? CaseritoTypography.serif(s, weight: 700)
                      : TextStyle(
                          fontFamily: 'AtkinsonHyperlegible',
                          fontWeight: FontWeight.w700,
                          fontSize: s,
                          height: 1.25,
                        ))
                  .copyWith(color: color),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: lines,
      )..layout(minWidth: 880, maxWidth: 880);
      if (!painter.didExceedMaxLines || s <= 16) {
        painter
          ..paint(canvas, Offset(60, top))
          ..dispose();
        return;
      }
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(CartelPainter old) => old.name != name || old.link != link;
}

/// El cartel como imagen, con calidad para imprimir en A4 (300 puntos por
/// pulgada).
Future<Uint8List> cartelPng({
  required String name,
  required String link,
}) async {
  const pixels = Size(2480, 3507);
  final recorder = ui.PictureRecorder();
  CartelPainter(name: name, link: link).paint(Canvas(recorder), pixels);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    pixels.width.toInt(),
    pixels.height.toInt(),
  );
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}
