import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datos_cargados.dart';
import '../domain/lista_hoy_choice.dart';

/// Las secciones y los precios que eligió para su lista. Se recuerdan: si
/// no, mañana se publicaría otra cosa sin querer.
class TodayListPrefs extends Notifier<TodayListChoice> {
  @override
  TodayListChoice build() =>
      ref.read(loadedDataProvider)?.todayList ?? const TodayListChoice();

  void setHidden(Set<String> h) =>
      state = TodayListChoice(hidden: h, prices: state.prices);
  void setPrices(bool v) =>
      state = TodayListChoice(hidden: state.hidden, prices: v);
}

final todayListPrefsProvider =
    NotifierProvider<TodayListPrefs, TodayListChoice>(TodayListPrefs.new);
