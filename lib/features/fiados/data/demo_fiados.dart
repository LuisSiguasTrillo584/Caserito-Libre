import '../domain/fiado.dart';

/// CUADERNO DE FIADOS FICTICIO. Solo se usa en modo debug: personas,
/// montos y fechas son inventados y se marcan "(ficticio)".
({List<Customer> customers, List<CreditMovement> movements}) buildDemoFiados(
  DateTime now,
) {
  DateTime ago(int days) => now.subtract(Duration(days: days));
  const customers = [
    // Celulares de ejemplo con los 4 últimos números ocultos: nunca son
    // de una persona real.
    Customer(
      id: 'c-rosa',
      name: 'Rosa',
      phone: '98741****',
      isFictitious: true,
    ),
    Customer(
      id: 'c-julio',
      name: 'Don Julio',
      phone: '95612****',
      creditLimitCents: 4000,
      isFictitious: true,
    ),
    Customer(id: 'c-carmen', name: 'Carmen', isFictitious: true),
    Customer(
      id: 'c-luis',
      name: 'Luis',
      creditLimitCents: 3000,
      isFictitious: true,
    ),
  ];
  final movements = [
    CreditMovement(
      id: 'm1',
      customerId: 'c-julio',
      kind: MovementKind.fiado,
      amountCents: 2800,
      date: ago(38),
      detail: '1 × Aceite vegetal 1 L, 4 × Fideo spaghetti 500 g',
    ),
    CreditMovement(
      id: 'm2',
      customerId: 'c-julio',
      kind: MovementKind.fiado,
      amountCents: 2000,
      date: ago(12),
      detail: '2 × Arroz extra Bolsa 5 kg (parcial)',
    ),
    CreditMovement(
      id: 'm3',
      customerId: 'c-rosa',
      kind: MovementKind.fiado,
      amountCents: 1850,
      date: ago(6),
      detail: '10 × Pan francés, 1 × Yogur de fresa 1 L',
    ),
    CreditMovement(
      id: 'm4',
      customerId: 'c-rosa',
      kind: MovementKind.fiado,
      amountCents: 1000,
      date: ago(3),
      detail: '1 × Gaseosa 3 L',
    ),
    CreditMovement(
      id: 'm5',
      customerId: 'c-rosa',
      kind: MovementKind.abono,
      amountCents: 500,
      date: ago(1),
      detail: 'Abono en efectivo',
    ),
    CreditMovement(
      id: 'm6',
      customerId: 'c-carmen',
      kind: MovementKind.fiado,
      amountCents: 1200,
      date: ago(20),
      detail: '1 × Detergente 500 g, 1 × Avena a granel',
    ),
    CreditMovement(
      id: 'm7',
      customerId: 'c-carmen',
      kind: MovementKind.abono,
      amountCents: 1200,
      date: ago(9),
      detail: 'Pagó todo',
    ),
    CreditMovement(
      id: 'm8',
      customerId: 'c-luis',
      kind: MovementKind.fiado,
      amountCents: 840,
      date: ago(2),
      detail: '1 × Aceite vegetal 600 ml, 1 × Gaseosa 500 ml',
    ),
  ];
  return (customers: customers, movements: movements);
}
