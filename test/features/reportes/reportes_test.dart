import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';
import 'package:caserito/core/router/app_router.dart';
import 'package:caserito/features/compras/domain/compra.dart';
import 'package:caserito/features/fiados/domain/fiado.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/reportes/data/excel_reporte.dart';
import 'package:caserito/features/reportes/domain/reportes.dart';
import 'package:caserito/features/ventas/domain/carrito.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:caserito/features/ventas/domain/venta.dart';

final _now = DateTime(2026, 12, 2, 15);

const _pan = SaleProduct(
  id: 'pan',
  name: 'Pan',
  unit: SaleUnit.unidad,
  priceCents: 30,
  stock: 100,
  category: 'Panadería',
);
const _arroz = SaleProduct(
  id: 'arroz',
  name: 'Arroz',
  unit: SaleUnit.kg,
  priceCents: 450,
  stock: 50,
  category: 'Abarrotes',
);

Sale _sale(
  String id,
  DateTime at,
  Cart cart, {
  int cost = 0,
  String? fiado,
  int uncosted = 0,
}) => Sale(
  id: id,
  lines: cart.lines,
  totalCents: cart.totalCents,
  createdAt: at,
  receivedCents: fiado == null ? cart.totalCents : null,
  fiadoCustomerId: fiado,
  costCents: cost,
  uncostedLines: uncosted,
);

void main() {
  final sales = [
    // Hoy: 10 panes (S/ 3.00, costo 2.00) y 2 kg de arroz fiado (S/ 9.00, costo 7.60).
    _sale('a', DateTime(2026, 12, 2, 9), const Cart().add(_pan, 10), cost: 200),
    _sale(
      'b',
      DateTime(2026, 12, 2, 11),
      const Cart().add(_arroz, 2),
      cost: 760,
      fiado: 'c1',
    ),
    // Ayer: 1 kg de arroz sin costo conocido.
    _sale(
      'c',
      DateTime(2026, 12, 1, 18),
      const Cart().add(_arroz, 1),
      uncosted: 1,
    ),
    // Hace 20 días.
    _sale(
      'd',
      DateTime(2026, 11, 12, 10),
      const Cart().add(_pan, 5),
      cost: 100,
    ),
  ];
  final purchases = [
    Purchase(
      id: 'p1',
      date: DateTime(2026, 12, 2, 7),
      supplier: 'Mayorista',
      lines: const [
        PurchaseLine(
          presentationId: 'arroz',
          productName: 'Arroz',
          purchaseUnit: 'Saco',
          factor: 50,
          purchaseQuantity: 1,
          totalCostCents: 19000,
          saleUnitShort: 'kg',
        ),
      ],
    ),
  ];
  final movements = [
    CreditMovement(
      id: 'm1',
      customerId: 'c1',
      kind: MovementKind.abono,
      amountCents: 500,
      date: DateTime(2026, 12, 2, 12),
    ),
  ];

  ReportSummary report(ReportPeriod p) => buildReport(
    period: p,
    now: _now,
    sales: sales,
    purchases: purchases,
    movements: movements,
  );

  test('hoy: vendido, costo, ganancia, contado, fiado, abonos y caja', () {
    final r = report(ReportPeriod.hoy);
    expect(r.salesCount, 2);
    expect(r.revenueCents, 1200);
    expect(r.costCents, 960);
    expect(r.profitCents, 240);
    expect(r.marginPercent, closeTo(20, 0.01));
    expect(r.cashSalesCents, 300);
    expect(r.creditSalesCents, 900);
    expect(r.abonosCents, 500);
    expect(r.purchasesCents, 19000);
    expect(r.cashNetCents, 300 + 500 - 19000);
    expect(r.averageTicketCents, 600);
  });

  test('ayer avisa ventas sin costo conocido', () {
    final r = report(ReportPeriod.ayer);
    expect(r.salesCount, 1);
    expect(r.uncostedSales, 1);
  });

  test('7 días: un punto por día, con ceros', () {
    final r = report(ReportPeriod.semana);
    expect(r.byDay, hasLength(7));
    expect(r.byDay.last.day, DateTime(2026, 12, 2));
    expect(r.byDay.last.revenueCents, 1200);
    expect(r.byDay.first.revenueCents, 0);
  });

  test('este mes no incluye noviembre; todo sí', () {
    expect(report(ReportPeriod.mes).salesCount, 3);
    expect(report(ReportPeriod.todo).salesCount, 4);
  });

  test('más vendidos y por categoría reparten el costo por línea', () {
    final r = report(ReportPeriod.hoy);
    expect(r.topProducts.first.name, 'Arroz');
    expect(r.topProducts.first.profitCents, 900 - 760);
    expect(r.byCategory.first, ('Abarrotes', 900));
  });

  test('valor del inventario a costo', () {
    expect(
      inventoryValueCents([
        Lot(
          id: 'l',
          presentationId: 'x',
          quantity: 10,
          remaining: 4,
          unitCostCents: 250,
          receivedAt: _now,
        ),
      ]),
      1000,
    );
  });

  test('el Excel trae las 6 hojas y los datos', () {
    final bytes = buildReportWorkbook(
      report: report(ReportPeriod.hoy),
      now: _now,
      inventory: const [
        ProductType(
          id: 't',
          name: '=Arroz',
          category: 'Abarrotes',
          presentations: [
            Presentation(
              id: 'arroz',
              label: 'A granel',
              unit: SaleUnit.kg,
              priceCents: 450,
              stock: 50,
            ),
          ],
        ),
      ],
      lots: const [],
      accounts: [
        CustomerAccount(const Customer(id: 'c1', name: 'Rosa'), [
          CreditMovement(
            id: 'f',
            customerId: 'c1',
            kind: MovementKind.fiado,
            amountCents: 900,
            date: DateTime(2026, 12, 2, 11),
          ),
        ]),
      ],
      purchases: purchases,
      customerNames: const {'c1': 'Rosa'},
      fictitious: false,
    );
    final book = Excel.decodeBytes(bytes);
    expect(book.tables.keys.toSet(), {
      'Resumen',
      'Ventas',
      'Productos',
      'Compras',
      'Fiados',
      'Inventario',
    });
    final ventas = book.tables['Ventas']!;
    expect(ventas.maxRows, 3); // encabezado + 2 ventas de hoy
    expect(ventas.rows[2][5]!.value.toString(), 'Fiado: Rosa');
    // Un nombre que empieza con "=" se guarda como texto, no como fórmula.
    final inv = book.tables['Inventario']!;
    expect(inv.rows[1][0]!.value, isA<TextCellValue>());
    expect(inv.rows[1][0]!.value.toString(), '=Arroz');
  });

  for (final (name, size) in [
    ('móvil', const Size(390, 844)),
    ('tablet', const Size(820, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('reportes sin desbordes en todos los periodos ($name)', (
      t,
    ) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await t.pumpWidget(
        UncontrolledProviderScope(container: c, child: const CaseritoApp()),
      );
      await t.pumpAndSettle();
      for (final d in '1234'.split('')) {
        await t.tap(find.bySemanticsLabel(d).first);
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      c.read(routerProvider).go('/reportes');
      await t.pumpAndSettle();
      expect(find.text('Ganancia'), findsWidgets);
      for (final p in ReportPeriod.values) {
        await t.tap(find.bySemanticsLabel('Periodo: ${p.label}'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: p.label);
      }
    });
  }
}
