import 'package:excel/excel.dart';

import '../../../core/formatting/soles.dart';
import '../../compras/domain/compra.dart';
import '../../fiados/domain/fiado.dart';
import '../../inventario/domain/producto.dart';
import '../domain/reportes.dart';

/// Arma el libro de Excel del reporte (bytes de un .xlsx).
///
/// Hojas: Resumen, Ventas, Productos, Compras, Fiados e Inventario. Los
/// montos van como números (en soles, con 2 decimales) para que se puedan
/// sumar y graficar en Excel. Todo texto se escribe como texto (nunca como
/// fórmula), así un nombre que empiece con "=" no se ejecuta.
List<int> buildReportWorkbook({
  required ReportSummary report,
  required DateTime now,
  required List<ProductType> inventory,
  required List<Lot> lots,
  required List<CustomerAccount> accounts,
  required List<Purchase> purchases,
  required Map<String, String> customerNames,
  required bool fictitious,
}) {
  final excel = Excel.createExcel();
  final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';

  final header = CellStyle(
    bold: true,
    fontColorHex: ExcelColor.white,
    backgroundColorHex: ExcelColor.fromHexString('#12355B'),
  );
  final money = CellStyle(numberFormat: NumFormat.standard_2);
  final title = CellStyle(bold: true, fontSize: 14);

  CellValue t(String s) => TextCellValue(s);
  CellValue soles(int cents) => DoubleCellValue(cents / 100);
  CellValue n(num v) => v == v.roundToDouble()
      ? IntCellValue(v.round())
      : DoubleCellValue(v.toDouble());
  CellValue date(DateTime d) => DateTimeCellValue(
    year: d.year,
    month: d.month,
    day: d.day,
    hour: d.hour,
    minute: d.minute,
  );

  /// Crea una hoja con encabezado; [moneyCols] son las columnas en soles.
  Sheet sheet(String name, List<String> headers, List<double> widths) {
    final s = excel[name];
    s.appendRow([for (final h in headers) t(h)]);
    for (var i = 0; i < headers.length; i++) {
      s
              .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
              .cellStyle =
          header;
      s.setColumnWidth(i, widths[i]);
    }
    return s;
  }

  void styleMoney(Sheet s, List<int> cols) {
    for (var r = 1; r < s.maxRows; r++) {
      for (final c in cols) {
        s
                .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r))
                .cellStyle =
            money;
      }
    }
  }

  // Resumen.
  final resumen = excel['Resumen'];
  resumen.appendRow([t('Caserito · Reporte del negocio')]);
  resumen
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
          .cellStyle =
      title;
  final last = report.to.subtract(const Duration(days: 1));
  resumen.appendRow([
    t('Periodo'),
    t(
      '${report.period.label}: ${formatDate(report.from)} al ${formatDate(last)}',
    ),
  ]);
  resumen.appendRow([t('Generado'), date(now)]);
  if (fictitious) {
    resumen.appendRow([
      t('Atención'),
      t('Incluye datos FICTICIOS de demostración'),
    ]);
  }
  resumen.appendRow([]);
  final rows = <(String, int?)>[
    ('Ventas (cantidad)', null),
    ('Vendido', report.revenueCents),
    ('Costo de lo vendido', report.costCents),
    ('Ganancia', report.profitCents),
    ('Ticket promedio', report.averageTicketCents),
    ('Vendido al contado', report.cashSalesCents),
    ('Vendido fiado', report.creditSalesCents),
    ('Abonos de fiados cobrados', report.abonosCents),
    ('Compras pagadas', report.purchasesCents),
    ('Caja neta (contado + abonos − compras)', report.cashNetCents),
    ('Para la casa (a costo)', report.homeUseCents),
    ('Salió sin venderse por otros motivos (a costo)', report.shrinkCents),
  ];
  final firstValueRow = resumen.maxRows;
  for (final (label, cents) in rows) {
    resumen.appendRow([
      t(label),
      cents == null ? IntCellValue(report.salesCount) : soles(cents),
    ]);
  }
  resumen.appendRow([
    t('Margen'),
    t('${report.marginPercent.toStringAsFixed(1)} %'),
  ]);
  if (report.uncostedSales > 0) {
    resumen.appendRow([
      t('Nota'),
      t(
        '${report.uncostedSales} ventas incluyen mercadería sin compra '
        'registrada (sin costo conocido).',
      ),
    ]);
  }
  for (var r = firstValueRow + 1; r < firstValueRow + rows.length; r++) {
    resumen
            .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r))
            .cellStyle =
        money;
  }
  resumen.setColumnWidth(0, 42);
  resumen.setColumnWidth(1, 30);

  // Ventas.
  final ventas = sheet(
    'Ventas',
    [
      'Fecha y hora',
      'Productos',
      'Total (S/)',
      'Costo (S/)',
      'Ganancia (S/)',
      'Pago',
    ],
    [20, 60, 14, 14, 14, 24],
  );
  for (final s in report.sales) {
    ventas.appendRow([
      date(s.createdAt),
      t(
        s.lines
            .map(
              (l) =>
                  '${formatQuantity(l.quantity)} ${l.product.unit.short} '
                  '${l.product.name.replaceAll(' (ficticio)', '')}',
            )
            .join(', '),
      ),
      soles(s.totalCents),
      soles(s.costCents),
      soles(s.profitCents),
      t(
        s.fiadoCustomerId == null
            ? 'Contado'
            : 'Fiado: ${customerNames[s.fiadoCustomerId] ?? 'cliente'}',
      ),
    ]);
  }
  styleMoney(ventas, [2, 3, 4]);

  // Productos vendidos.
  final productos = sheet(
    'Productos',
    ['Producto', 'Cantidad', 'Unidad', 'Vendido (S/)', 'Ganancia (S/)'],
    [40, 12, 10, 14, 14],
  );
  for (final p in report.topProducts) {
    productos.appendRow([
      t(p.name),
      n(p.quantity),
      t(p.unitShort),
      soles(p.revenueCents),
      soles(p.profitCents),
    ]);
  }
  styleMoney(productos, [3, 4]);

  // Compras del periodo.
  final compras = sheet(
    'Compras',
    [
      'Fecha',
      'Dónde',
      'Producto',
      'Cantidad',
      'Unidad',
      'Pagado (S/)',
      'Costo por unidad (S/)',
      'Vence',
    ],
    [20, 22, 36, 10, 8, 14, 18, 12],
  );
  for (final p in purchases) {
    if (p.date.isBefore(report.from) || !p.date.isBefore(report.to)) continue;
    for (final l in p.lines) {
      compras.appendRow([
        date(p.date),
        t(p.supplier ?? ''),
        t(l.productName.replaceAll(' (ficticio)', '')),
        n(l.saleQuantity),
        t(l.saleUnitShort),
        soles(l.totalCostCents),
        soles(l.unitCostCents),
        t(l.expiry == null ? '' : formatDate(l.expiry!)),
      ]);
    }
  }
  styleMoney(compras, [5, 6]);

  // Fiados (estado actual).
  final fiados = sheet(
    'Fiados',
    ['Cliente', 'Debe (S/)', 'Días sin pagar', 'Atrasado', 'Límite (S/)'],
    [28, 12, 14, 10, 12],
  );
  for (final a in accounts.where((a) => a.owes)) {
    fiados.appendRow([
      t(a.customer.displayName),
      soles(a.balanceCents),
      IntCellValue(a.daysOwedAt(now)),
      t(a.isOverdueAt(now) ? 'Sí' : 'No'),
      a.customer.creditLimitCents == null
          ? t('')
          : soles(a.customer.creditLimitCents!),
    ]);
  }
  styleMoney(fiados, [1, 4]);

  // Inventario (estado actual).
  final inv = sheet(
    'Inventario',
    [
      'Producto',
      'Presentación',
      'Categoría',
      'Precio (S/)',
      'Unidad',
      'Stock',
      'Mínimo',
      'Estado',
      'Costo promedio (S/)',
      'Valor a costo (S/)',
      'Vence',
    ],
    [26, 16, 14, 12, 8, 10, 10, 12, 16, 16, 12],
  );
  for (final ty in inventory) {
    for (final p in ty.presentations) {
      final avg = averageCostCents(lots, p.id);
      final value = lots
          .where((l) => l.presentationId == p.id)
          .fold<int>(0, (s, l) => s + (l.remaining * l.unitCostCents).round());
      inv.appendRow([
        t(ty.displayName),
        t(p.label.isEmpty ? 'Unidad' : p.label),
        t(ty.category),
        soles(p.priceCents),
        t(p.unit.short),
        n(p.stock),
        n(p.minStock),
        t(ty.statusOf(p, now).label),
        avg == null ? t('') : soles(avg),
        soles(value),
        t(p.nearestExpiry == null ? '' : formatDate(p.nearestExpiry!)),
      ]);
    }
  }
  styleMoney(inv, [3, 8, 9]);

  excel.setDefaultSheet('Resumen');
  if (defaultSheet != 'Resumen') excel.delete(defaultSheet);
  return excel.encode() ?? const [];
}
