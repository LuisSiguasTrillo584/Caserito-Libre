import 'package:flutter/foundation.dart';

/// Cliente de fiado. Solo los datos necesarios (Ley 29733): nombre y,
/// si la dueña quiere, teléfono. Todo queda en este equipo.
@immutable
class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.note,
    this.creditLimitCents,
    this.isFictitious = false,
    this.consentAt,
  });

  final String id;
  final String name;
  final String? phone;
  final String? note;

  /// Límite de fiado opcional. Pasarlo solo avisa: decide la dueña.
  final int? creditLimitCents;
  final bool isFictitious;

  /// Cuándo se confirmó la mayoría de edad o el permiso de su madre, padre
  /// o tutor para anotar sus datos.
  final DateTime? consentAt;

  String get displayName => isFictitious ? '$name (ficticio)' : name;

  /// Iniciales para el avatar ("Rosa María" → "RM").
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  Customer copyWith({
    String? name,
    String? phone,
    String? note,
    int? creditLimitCents,
    bool clearPhone = false,
    bool clearLimit = false,
    bool clearNote = false,
    DateTime? consentAt,
  }) => Customer(
    id: id,
    name: name ?? this.name,
    phone: clearPhone ? null : (phone ?? this.phone),
    note: clearNote ? null : (note ?? this.note),
    creditLimitCents: clearLimit
        ? null
        : (creditLimitCents ?? this.creditLimitCents),
    isFictitious: isFictitious,
    consentAt: consentAt ?? this.consentAt,
  );
}

enum MovementKind { fiado, abono }

/// Un apunte del cuaderno de fiados: lo que se llevó o lo que pagó.
@immutable
class CreditMovement {
  const CreditMovement({
    required this.id,
    required this.customerId,
    required this.kind,
    required this.amountCents,
    required this.date,
    this.detail,
    this.saleId,
  });

  final String id;
  final String customerId;
  final MovementKind kind;
  final int amountCents;
  final DateTime date;

  /// Qué se llevó ("4 × Pan francés, 1 × Gaseosa") o nota del abono.
  final String? detail;

  /// Venta que originó el fiado (para "Deshacer").
  final String? saleId;
}

/// Cuenta de un cliente: sus apuntes y lo que debe.
@immutable
class CustomerAccount {
  const CustomerAccount(this.customer, this.movements);

  final Customer customer;

  /// Apuntes del cliente, del más antiguo al más reciente.
  final List<CreditMovement> movements;

  /// Días sin pagar a partir de los cuales una deuda está "atrasada".
  static const overdueDays = 30;

  int get balanceCents => movements.fold(
    0,
    (sum, m) =>
        sum + (m.kind == MovementKind.fiado ? m.amountCents : -m.amountCents),
  );

  bool get owes => balanceCents > 0;

  bool get exceedsLimit {
    final limit = customer.creditLimitCents;
    return limit != null && balanceCents > limit;
  }

  /// Fecha del fiado más antiguo que sigue sin pagarse. Los abonos pagan
  /// primero lo más antiguo (como se hace en el cuaderno).
  DateTime? get oldestUnpaidDate {
    var paid = movements
        .where((m) => m.kind == MovementKind.abono)
        .fold<int>(0, (s, m) => s + m.amountCents);
    for (final m in movements.where((m) => m.kind == MovementKind.fiado)) {
      if (paid >= m.amountCents) {
        paid -= m.amountCents;
      } else {
        return m.date;
      }
    }
    return null;
  }

  int daysOwedAt(DateTime now) {
    final d = oldestUnpaidDate;
    return d == null ? 0 : now.difference(d).inDays;
  }

  bool isOverdueAt(DateTime now) => owes && daysOwedAt(now) > overdueDays;

  DateTime? get lastMovementDate =>
      movements.isEmpty ? null : movements.last.date;
}

/// Mensaje de recordatorio para enviar por WhatsApp (lo envía la dueña
/// desde su propio teléfono; la app no envía nada sola).
String reminderMessage(CustomerAccount a, String formattedBalance) =>
    'Hola ${a.customer.name}, te saluda la bodega. Tu cuenta de fiado está '
    'en $formattedBalance. Cuando puedas, pasa a ponerte al día. ¡Gracias!';
