import 'package:caserito/core/theme/caserito_theme.dart';
import 'package:caserito/features/compras/domain/compra.dart';
import 'package:caserito/features/compras/presentation/compras_controller.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/presentation/widgets/ficha_presentacion.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 25, 10);

class _Lots extends LotsController {
  _Lots(this.lots);
  final List<Lot> lots;
  @override
  List<Lot> build() => lots;
}

Lot _lot(String id, double left, int cost, DateTime? expiry) => Lot(
  id: id,
  presentationId: 'p',
  quantity: left,
  remaining: left,
  unitCostCents: cost,
  receivedAt: _now,
  expiry: expiry,
);

Future<void> _show(WidgetTester t, int price, List<Lot> lots) async {
  final p = Presentation(
    id: 'p',
    label: 'Botella 900 ml',
    unit: SaleUnit.unidad,
    priceCents: price,
    stock: 6,
    minStock: 2,
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [lotsProvider.overrideWith(() => _Lots(lots))],
      child: MaterialApp(
        theme: CaseritoTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: PresentationCard(
              type: ProductType(
                id: 't',
                name: 'Aceite',
                category: 'Abarrotes',
                presentations: [p],
              ),
              presentation: p,
              now: _now,
            ),
          ),
        ),
      ),
    ),
  );
  expect(t.takeException(), isNull);
}

void main() {
  testWidgets('cada precio con su nombre y la ganancia en soles', (t) async {
    await _show(t, 920, [_lot('a', 6, 718, null)]);
    expect(find.text('Precio de venta'), findsOneWidget);
    expect(find.text('S/ 9.20'), findsOneWidget);
    expect(find.text('S/ 7.18'), findsOneWidget);
    expect(find.text('Ganas'), findsOneWidget);
    expect(find.text('S/ 2.02 (22 %)'), findsOneWidget);
    expect(find.text('Vencimiento'), findsNothing);
  });

  testWidgets('si vende por debajo del costo, lo dice sin signo menos', (
    t,
  ) async {
    await _show(t, 700, [_lot('a', 6, 718, null)]);
    expect(find.text('Pierdes'), findsOneWidget);
    expect(find.textContaining('S/ 0.18'), findsOneWidget);
  });

  testWidgets('sin compras no inventa un costo', (t) async {
    await _show(t, 920, const []);
    expect(find.text('Sin compras aún'), findsOneWidget);
    expect(find.text('Ganas'), findsNothing);
  });

  testWidgets('los lotes, lo que vence primero arriba', (t) async {
    await _show(t, 920, [
      _lot('b', 4, 700, DateTime(2027, 6, 1)),
      _lot('a', 2, 700, DateTime(2026, 12, 26)),
    ]);
    expect(find.text('Vencimiento por lote'), findsOneWidget);
    final near = find.text('Vence mañana (26/12/2026)');
    expect(near, findsOneWidget);
    expect(
      t.getTopLeft(near).dy,
      lessThan(t.getTopLeft(find.text('01/06/2027')).dy),
    );
  });
}
