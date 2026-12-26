import 'package:flutter/foundation.dart';

import '../../inventario/domain/producto.dart';

/// Qué cambió en la tienda desde la última lista publicada.
@immutable
class ListChanges {
  const ListChanges({this.prices = 0, this.gone = 0, this.added = 0});

  /// Compara lo que se publicó (presentación → precio, nulo si fue sin
  /// precios) con lo que saldría ahora.
  factory ListChanges.between(
    Map<String, int?> sent,
    List<(String, List<(ProductType, Presentation)>)> current,
  ) {
    final now = {
      for (final (_, items) in current)
        for (final (_, p) in items) p.id: p.priceCents,
    };
    return ListChanges(
      prices: [
        for (final MapEntry(:key, :value) in sent.entries)
          if (value != null && now[key] != null && now[key] != value) key,
      ].length,
      gone: sent.keys.where((id) => !now.containsKey(id)).length,
      added: now.keys.where((id) => !sent.containsKey(id)).length,
    );
  }

  final int prices;

  /// Se agotaron, se quitaron o ya no van en la lista.
  final int gone;
  final int added;

  bool get isEmpty => prices == 0 && gone == 0 && added == 0;

  /// "Cambiaron 3 precios, ya no hay 2 productos y hay 1 nuevo".
  String get text {
    final parts = [
      if (prices > 0)
        prices == 1 ? 'cambió 1 precio' : 'cambiaron $prices precios',
      if (gone > 0)
        'ya no ${gone == 1 ? 'va 1 producto' : 'van $gone productos'}',
      if (added > 0) added == 1 ? 'hay 1 nuevo' : 'hay $added nuevos',
    ];
    if (parts.isEmpty) return '';
    final all = parts.length == 1
        ? parts.single
        : '${parts.take(parts.length - 1).join(', ')} y ${parts.last}';
    return '${all[0].toUpperCase()}${all.substring(1)}.';
  }
}
