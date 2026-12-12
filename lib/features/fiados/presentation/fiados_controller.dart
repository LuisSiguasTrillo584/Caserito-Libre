import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/texto.dart';
import '../../acceso/presentation/session_controller.dart';
import '../data/demo_fiados.dart';
import '../domain/fiado.dart';
import '../../../data/datos_cargados.dart';
import '../../../data/tiendas.dart';

@immutable
class FiadosState {
  const FiadosState({this.customers = const [], this.movements = const []});

  final List<Customer> customers;
  final List<CreditMovement> movements;

  FiadosState copyWith({
    List<Customer>? customers,
    List<CreditMovement>? movements,
  }) => FiadosState(
    customers: customers ?? this.customers,
    movements: movements ?? this.movements,
  );
}

/// Cuaderno de fiados. En memoria por ahora (en debug, datos ficticios);
/// en la Fase C se guarda en la base de datos local.
class FiadosController extends Notifier<FiadosState> {
  @override
  FiadosState build() {
    final loaded = ref.read(loadedDataProvider);
    if (loaded != null) {
      return FiadosState(
        customers: loaded.customers,
        movements: loaded.movements,
      );
    }
    if (!ref.read(demoDataProvider)) return const FiadosState();
    final demo = buildDemoFiados(ref.read(clockProvider)());
    return FiadosState(customers: demo.customers, movements: demo.movements);
  }

  DateTime _now() => ref.read(clockProvider)();
  // Hora + contador: dos altas en el mismo instante no comparten id.
  static var _seq = 0;
  static String _id(String p) =>
      '$p-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  Customer? customerById(String id) {
    for (final c in state.customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  CustomerAccount? accountOf(String id) {
    final c = customerById(id);
    if (c == null) return null;
    return CustomerAccount(
      c,
      [
        for (final m in state.movements)
          if (m.customerId == id) m,
      ]..sort((a, b) => a.date.compareTo(b.date)),
    );
  }

  /// Crea un cliente y devuelve su id.
  String addCustomer({
    required String name,
    String? phone,
    int? creditLimitCents,
    String? note,
    DateTime? consentAt,
  }) {
    final c = Customer(
      id: _id('c'),
      name: name.trim(),
      phone: phone,
      creditLimitCents: creditLimitCents,
      note: note,
      consentAt: consentAt ?? _now(),
    );
    state = state.copyWith(customers: [...state.customers, c]);
    return c.id;
  }

  void updateCustomer(Customer c) => state = state.copyWith(
    customers: [for (final x in state.customers) x.id == c.id ? c : x],
  );

  /// Borra al cliente y todos sus apuntes (derecho a eliminar sus datos).
  void deleteCustomer(String id) => state = FiadosState(
    customers: [
      for (final c in state.customers)
        if (c.id != id) c,
    ],
    movements: [
      for (final m in state.movements)
        if (m.customerId != id) m,
    ],
  );

  void addFiado(
    String customerId,
    int amountCents, {
    String? detail,
    String? saleId,
  }) {
    if (amountCents <= 0) return;
    state = state.copyWith(
      movements: [
        ...state.movements,
        CreditMovement(
          id: _id('m'),
          customerId: customerId,
          kind: MovementKind.fiado,
          amountCents: amountCents,
          date: _now(),
          detail: detail,
          saleId: saleId,
        ),
      ],
    );
  }

  /// Registra un abono. No puede ser mayor que la deuda.
  /// Devuelve un mensaje de error o nulo si se registró.
  String? addAbono(String customerId, int amountCents, {String? note}) {
    final account = accountOf(customerId);
    if (account == null) return 'Cliente no encontrado.';
    if (amountCents <= 0) return 'Escribe cuánto pagó.';
    if (amountCents > account.balanceCents) {
      return 'El abono es mayor que la deuda.';
    }
    state = state.copyWith(
      movements: [
        ...state.movements,
        CreditMovement(
          id: _id('m'),
          customerId: customerId,
          kind: MovementKind.abono,
          amountCents: amountCents,
          date: _now(),
          detail: note == null || note.trim().isEmpty ? null : note.trim(),
        ),
      ],
    );
    return null;
  }

  /// Quita el fiado de una venta anulada ("Deshacer").
  void removeBySale(String saleId) => state = state.copyWith(
    movements: [
      for (final m in state.movements)
        if (m.saleId != saleId) m,
    ],
  );

  /// Quita el último apunte de un cliente (para corregir un error).
  void removeMovement(String movementId) => state = state.copyWith(
    movements: [
      for (final m in state.movements)
        if (m.id != movementId) m,
    ],
  );
}

final fiadosProvider = NotifierProvider<FiadosController, FiadosState>(
  FiadosController.new,
);

/// Cuentas de todos los clientes: primero los que deben más.
final accountsProvider = Provider<List<CustomerAccount>>((ref) {
  final s = ref.watch(fiadosProvider);
  final byCustomer = <String, List<CreditMovement>>{};
  for (final m in s.movements) {
    byCustomer.putIfAbsent(m.customerId, () => []).add(m);
  }
  final accounts = [
    for (final c in s.customers)
      CustomerAccount(
        c,
        (byCustomer[c.id] ?? [])..sort((a, b) => a.date.compareTo(b.date)),
      ),
  ];
  accounts.sort((a, b) {
    final byBalance = b.balanceCents.compareTo(a.balanceCents);
    return byBalance != 0
        ? byBalance
        : a.customer.name.compareTo(b.customer.name);
  });
  return accounts;
});

/// Total por cobrar y cuántos clientes deben.
final receivableProvider = Provider<({int totalCents, int debtors})>((ref) {
  final accounts = ref.watch(accountsProvider);
  final debtors = accounts.where((a) => a.owes).toList();
  return (
    totalCents: debtors.fold(0, (s, a) => s + a.balanceCents),
    debtors: debtors.length,
  );
});

/// Búsqueda de clientes sin tildes ni mayúsculas.
List<CustomerAccount> filterAccounts(
  List<CustomerAccount> all,
  String query, {
  bool onlyDebtors = false,
}) {
  final q = normalizeForSearch(query);
  return [
    for (final a in all)
      if ((!onlyDebtors || a.owes) &&
          (q.isEmpty ||
              normalizeForSearch(a.customer.name).contains(q) ||
              (a.customer.phone ?? '').contains(q)))
        a,
  ];
}
