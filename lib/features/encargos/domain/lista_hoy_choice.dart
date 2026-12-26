import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Qué va en la lista del día.
@immutable
class TodayListChoice {
  const TodayListChoice({this.hidden, this.prices = true});

  /// Secciones que NO manda (nulo: la sugerencia de Caserito).
  final Set<String>? hidden;
  final bool prices;

  String toJson() =>
      jsonEncode({'ocultas': hidden?.toList(), 'precios': prices});

  static TodayListChoice? fromJson(String? text) {
    if (text == null) return null;
    try {
      final m = jsonDecode(text) as Map<String, dynamic>;
      return TodayListChoice(
        hidden: (m['ocultas'] as List?)?.cast<String>().toSet(),
        prices: m['precios'] as bool? ?? true,
      );
    } catch (_) {
      return null;
    }
  }
}
