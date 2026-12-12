import 'package:flutter/foundation.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/formatting/telefono.dart';

enum EncargoStatus {
  pendiente('Pendiente'),
  listo('Listo para entregar'),
  entregado('Entregado'),
  cancelado('Cancelado');

  const EncargoStatus(this.label);
  final String label;

  bool get isOpen => this == pendiente || this == listo;
}

/// Un producto del encargo. Si está ligado al inventario se puede cobrar al
/// entregar; si es texto libre ("balón de gas") solo se anota.
@immutable
class EncargoItem {
  const EncargoItem({
    required this.name,
    required this.quantity,
    required this.unitShort,
    this.presentationId,
    this.typeId,
  });

  final String name;
  final double quantity;
  final String unitShort;
  final String? presentationId;
  final String? typeId;

  bool get fromInventory => presentationId != null;

  EncargoItem copyWith({double? quantity}) => EncargoItem(
    name: name,
    quantity: quantity ?? this.quantity,
    unitShort: unitShort,
    presentationId: presentationId,
    typeId: typeId,
  );
}

/// Encargo de un cliente: "guárdame 2 panetones para el sábado".
@immutable
class Encargo {
  const Encargo({
    required this.id,
    required this.customerName,
    required this.items,
    required this.createdAt,
    this.customerId,
    this.phone,
    this.due,
    this.note,
    this.status = EncargoStatus.pendiente,
    this.saleId,
    this.closedAt,
    this.isFictitious = false,
    this.consentAt,
  });

  final String id;

  /// Nombre de quien encarga (solo lo necesario).
  final String customerName;

  /// Si es cliente de fiados, su id (para poder fiarle al entregar).
  final String? customerId;
  final String? phone;
  final List<EncargoItem> items;
  final DateTime createdAt;

  /// Para cuándo lo quiere (nulo = sin fecha).
  final DateTime? due;
  final String? note;
  final EncargoStatus status;

  /// Venta con la que se entregó.
  final String? saleId;
  final DateTime? closedAt;
  final bool isFictitious;

  /// Cuándo se confirmó la mayoría de edad o el permiso de su madre, padre
  /// o tutor para anotar nombre y celular.
  final DateTime? consentAt;

  String get displayName =>
      isFictitious ? '$customerName (ficticio)' : customerName;

  bool isLateAt(DateTime now) =>
      status.isOpen && due != null && due!.isBefore(now);

  /// "2 Panetón, 1 balón de gas".
  String get summary => items
      .map(
        (i) =>
            '${formatQuantity(i.quantity)} ${i.unitShort == 'unid.' ? '' : '${i.unitShort} '}'
            '${i.name.replaceAll(' (ficticio)', '')}',
      )
      .join(', ');

  Encargo copyWith({
    String? customerName,
    String? customerId,
    String? phone,
    List<EncargoItem>? items,
    DateTime? due,
    bool clearDue = false,
    String? note,
    EncargoStatus? status,
    String? saleId,
    bool clearSale = false,
    DateTime? closedAt,
    bool clearClosed = false,
  }) => Encargo(
    id: id,
    customerName: customerName ?? this.customerName,
    customerId: customerId ?? this.customerId,
    phone: phone ?? this.phone,
    items: items ?? this.items,
    createdAt: createdAt,
    due: clearDue ? null : (due ?? this.due),
    note: note ?? this.note,
    status: status ?? this.status,
    saleId: clearSale ? null : (saleId ?? this.saleId),
    closedAt: clearClosed ? null : (closedAt ?? this.closedAt),
    isFictitious: isFictitious,
    consentAt: consentAt,
  );
}

/// Grupo por fecha para ordenar la lista de encargos abiertos.
enum DueGroup {
  atrasados('Atrasados'),
  hoy('Para hoy'),
  manana('Para mañana'),
  despues('Más adelante'),
  sinFecha('Sin fecha');

  const DueGroup(this.label);
  final String label;
}

DueGroup dueGroupOf(Encargo e, DateTime now) {
  final due = e.due;
  if (due == null) return DueGroup.sinFecha;
  if (due.isBefore(now)) return DueGroup.atrasados;
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(due.year, due.month, due.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return DueGroup.hoy;
  if (diff == 1) return DueGroup.manana;
  return DueGroup.despues;
}

/// "Hoy 5:00 p. m.", "Mañana 9:00 a. m.", "sáb 14/12 12:00 p. m.".
String dueLabel(DateTime due, DateTime now) {
  final h = due.hour % 12 == 0 ? 12 : due.hour % 12;
  final time =
      '$h:${due.minute.toString().padLeft(2, '0')} ${due.hour < 12 ? 'a. m.' : 'p. m.'}';
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(due.year, due.month, due.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'Hoy $time';
  if (diff == 1) return 'Mañana $time';
  if (diff == -1) return 'Ayer $time';
  const dias = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
  return '${dias[due.weekday - 1]} ${due.day.toString().padLeft(2, '0')}/'
      '${due.month.toString().padLeft(2, '0')} $time';
}

/// Mensaje para avisar por WhatsApp que el encargo está listo.
String readyMessage(Encargo e) =>
    'Hola ${e.customerName}, tu encargo ya está listo en la bodega '
    '(${e.summary}). ¡Te esperamos!';

/// Revisa un encargo antes de guardarlo.
List<String> validateEncargo(Encargo e) {
  final errors = <String>[];
  if (e.customerName.trim().isEmpty) errors.add('Escribe quién lo encarga.');
  if (e.items.isEmpty) errors.add('Agrega al menos un producto.');
  if (e.items.any((i) => i.quantity <= 0)) {
    errors.add('Cada producto debe tener una cantidad.');
  }
  final phone = e.phone?.trim() ?? '';
  if (phone.isNotEmpty && !isValidPhone(phone)) {
    errors.add('El celular debe tener 9 números y empezar con 9.');
  }
  return errors;
}
