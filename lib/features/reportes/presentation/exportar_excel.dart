import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/presentation/compras_controller.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../ventas/presentation/historial_ventas.dart';
import '../data/excel_reporte.dart';
import 'reportes_controller.dart';

const _xlsxMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// Arma el Excel del periodo elegido y lo entrega:
/// - Windows: ventana "Guardar como".
/// - Android: menú Compartir (WhatsApp, Drive, correo…).
/// Nada se sube a internet por sí solo: la dueña decide a dónde va.
Future<void> exportReportToExcel(BuildContext context, WidgetRef ref) async {
  void toast(String text, {bool success = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              if (success) ...[
                const SuccessCheck(size: 26),
                const SizedBox(width: CaseritoSpacing.sm),
              ],
              Expanded(child: Text(text)),
            ],
          ),
        ),
      );
  }

  final now = ref.read(clockProvider)();
  final report = ref.read(reportProvider);
  final bytes = buildReportWorkbook(
    report: report,
    now: now,
    inventory: ref.read(inventoryProvider),
    lots: ref.read(lotsProvider),
    accounts: ref.read(accountsProvider),
    purchases: ref.read(purchasesProvider).purchases,
    customerNames: {
      for (final c in ref.read(fiadosProvider).customers) c.id: c.displayName,
    },
    fictitious: ref.read(salesHistoryProvider.notifier).hasFictitious,
  );
  final name =
      'Caserito-reporte-${report.period.name}-${now.year}-'
      '${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.xlsx';

  try {
    if (Platform.isAndroid || Platform.isIOS) {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}$name');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: _xlsxMime, name: name)],
          subject: 'Reporte Caserito',
        ),
      );
      return;
    }
    final location = await getSaveLocation(
      suggestedName: name,
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Excel', extensions: ['xlsx']),
      ],
    );
    if (location == null) return;
    var path = location.path;
    if (!path.toLowerCase().endsWith('.xlsx')) path = '$path.xlsx';
    await File(path).writeAsBytes(bytes, flush: true);
    if (context.mounted) toast('Excel guardado: $path', success: true);
  } catch (_) {
    if (context.mounted) {
      toast(
        'No se pudo crear el Excel. Revisa que la carpeta permita guardar.',
      );
    }
  }
}
