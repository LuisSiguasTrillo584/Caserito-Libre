import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'motion/motion.dart';

/// Una celda del bento: ocupa [cols] columnas y [rows] filas de la grilla.
@immutable
class BentoTile {
  const BentoTile({required this.child, this.cols = 1, this.rows = 1});

  final Widget child;
  final int cols;
  final int rows;
}

/// Posición calculada de una celda en la grilla.
@immutable
class BentoPlacement {
  const BentoPlacement(this.col, this.row, this.cols, this.rows);
  final int col;
  final int row;
  final int cols;
  final int rows;

  @override
  bool operator ==(Object other) =>
      other is BentoPlacement &&
      other.col == col &&
      other.row == row &&
      other.cols == cols &&
      other.rows == rows;

  @override
  int get hashCode => Object.hash(col, row, cols, rows);

  @override
  String toString() => 'BentoPlacement($col, $row, $cols x $rows)';
}

/// Acomoda celdas en orden, cada una en el primer hueco libre (de arriba a
/// abajo, de izquierda a derecha). Si una celda es más ancha que la grilla,
/// se recorta al ancho disponible.
List<BentoPlacement> packBento(
  List<({int cols, int rows})> sizes,
  int columns,
) {
  final occupied = <List<bool>>[];
  bool free(int c, int r, int w, int h) {
    for (var y = r; y < r + h; y++) {
      while (occupied.length <= y) {
        occupied.add(List.filled(columns, false));
      }
      for (var x = c; x < c + w; x++) {
        if (occupied[y][x]) return false;
      }
    }
    return true;
  }

  final result = <BentoPlacement>[];
  for (final s in sizes) {
    final w = math.min(s.cols, columns);
    final h = math.max(1, s.rows);
    var placed = false;
    for (var r = 0; !placed; r++) {
      for (var c = 0; c + w <= columns && !placed; c++) {
        if (free(c, r, w, h)) {
          for (var y = r; y < r + h; y++) {
            for (var x = c; x < c + w; x++) {
              occupied[y][x] = true;
            }
          }
          result.add(BentoPlacement(c, r, w, h));
          placed = true;
        }
      }
    }
  }
  return result;
}

/// Grilla bento: celdas de distintos tamaños sobre una cuadrícula fija.
///
/// La altura de cada fila crece con el tamaño de letra del sistema, para
/// que el texto ampliado no se salga de las celdas.
class BentoGrid extends StatelessWidget {
  const BentoGrid({
    super.key,
    required this.columns,
    required this.tiles,
    this.rowHeight = 116,
    this.gap = CaseritoSpacing.md,
    this.entranceGroup,
  });

  final int columns;
  final List<BentoTile> tiles;
  final double rowHeight;
  final double gap;

  /// Si se indica, las celdas entran en cascada la primera vez por sesión.
  final String? entranceGroup;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final unit = rowHeight * math.max(1, scale);
    final placements = packBento([
      for (final t in tiles) (cols: t.cols, rows: t.rows),
    ], columns);
    final totalRows = placements.fold<int>(
      0,
      (m, p) => math.max(m, p.row + p.rows),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellW = (constraints.maxWidth - gap * (columns - 1)) / columns;
        final height = totalRows * unit + (totalRows - 1) * gap;
        return SizedBox(
          height: math.max(0, height),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < tiles.length; i++)
                Positioned(
                  left: placements[i].col * (cellW + gap),
                  top: placements[i].row * (unit + gap),
                  width:
                      placements[i].cols * cellW +
                      (placements[i].cols - 1) * gap,
                  height:
                      placements[i].rows * unit +
                      (placements[i].rows - 1) * gap,
                  child: entranceGroup == null
                      ? tiles[i].child
                      : CaseritoEntrance(
                          group: entranceGroup!,
                          index: i,
                          child: tiles[i].child,
                        ),
                ),
            ],
          ),
        );
      },
    );
  }
}
