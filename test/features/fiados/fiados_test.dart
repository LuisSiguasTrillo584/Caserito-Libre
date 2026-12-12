import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/fiados/domain/fiado.dart';
import 'package:caserito/features/fiados/presentation/fiados_controller.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';

void main() {
  var now = DateTime(2026, 12, 1, 10);
  late ProviderContainer c;

  setUp(() {
    now = DateTime(2026, 12, 1, 10);
    c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    // Cuaderno vacío para cada prueba.
    final f = c.read(fiadosProvider.notifier);
    for (final cu in [...c.read(fiadosProvider).customers]) {
      f.deleteCustomer(cu.id);
    }
  });
  tearDown(() => c.dispose());

  FiadosController f() => c.read(fiadosProvider.notifier);

  test('fiados suman, abonos restan', () {
    final id = f().addCustomer(name: 'Rosa');
    f().addFiado(id, 1850);
    f().addFiado(id, 1000);
    expect(f().addAbono(id, 500), isNull);
    expect(f().accountOf(id)!.balanceCents, 2350);
  });

  test('no se puede abonar más de lo que debe', () {
    final id = f().addCustomer(name: 'Rosa');
    f().addFiado(id, 1000);
    expect(f().addAbono(id, 1500), 'El abono es mayor que la deuda.');
    expect(f().addAbono(id, 0), 'Escribe cuánto pagó.');
    expect(f().accountOf(id)!.balanceCents, 1000);
  });

  test('los abonos pagan primero lo más antiguo y marcan atrasos', () {
    final id = f().addCustomer(name: 'Julio');
    now = DateTime(2026, 10, 1);
    f().addFiado(id, 2000);
    now = DateTime(2026, 11, 20);
    f().addFiado(id, 1000);
    now = DateTime(2026, 12, 1);
    // Aún debe el fiado del 1 de octubre: 61 días, atrasado.
    var a = f().accountOf(id)!;
    expect(a.daysOwedAt(now), 61);
    expect(a.isOverdueAt(now), isTrue);
    // Paga S/ 20: queda solo el fiado del 20 de noviembre.
    f().addAbono(id, 2000);
    a = f().accountOf(id)!;
    expect(a.oldestUnpaidDate, DateTime(2026, 11, 20));
    expect(a.isOverdueAt(now), isFalse);
  });

  test('aviso de límite', () {
    final id = f().addCustomer(name: 'Luis', creditLimitCents: 3000);
    f().addFiado(id, 3500);
    expect(f().accountOf(id)!.exceedsLimit, isTrue);
  });

  test('borrar cliente elimina también su historial', () {
    final id = f().addCustomer(name: 'Carmen');
    f().addFiado(id, 1200);
    f().deleteCustomer(id);
    expect(f().accountOf(id), isNull);
    expect(c.read(fiadosProvider).movements, isEmpty);
  });

  test('por cobrar y orden por deuda', () {
    final a = f().addCustomer(name: 'Ana');
    final b = f().addCustomer(name: 'Beto');
    f().addCustomer(name: 'Cata');
    f().addFiado(a, 500);
    f().addFiado(b, 900);
    final r = c.read(receivableProvider);
    expect(r.totalCents, 1400);
    expect(r.debtors, 2);
    expect(c.read(accountsProvider).map((x) => x.customer.name).take(2), [
      'Beto',
      'Ana',
    ]);
  });

  test('búsqueda de clientes sin tildes', () {
    f().addCustomer(
      name: 'José Pérez',
      phone: '90011****',
    ); // ejemplo: números ocultos
    final all = c.read(accountsProvider);
    expect(filterAccounts(all, 'jose').length, 1);
    expect(filterAccounts(all, '90011').length, 1);
    expect(filterAccounts(all, 'jose', onlyDebtors: true), isEmpty);
  });

  test('iniciales del avatar', () {
    expect(const Customer(id: '1', name: 'Rosa María').initials, 'RM');
    expect(const Customer(id: '2', name: 'don julio').initials, 'DJ');
  });

  test('vender fiado lo anota y deshacer lo quita', () async {
    final id = f().addCustomer(name: 'Rosa');
    final sale = c.read(saleControllerProvider.notifier);
    final pan = c.read(saleCatalogProvider).firstWhere((p) => p.id == 'f-pan');
    sale.add(pan, 10);
    await sale.checkout(fiadoCustomerId: id);
    final a = f().accountOf(id)!;
    expect(a.balanceCents, 300);
    expect(a.movements.single.detail, contains('Pan francés'));
    await sale.undoLast();
    expect(f().accountOf(id)!.balanceCents, 0);
  });

  test('mensaje de recordatorio', () {
    final id = f().addCustomer(name: 'Rosa');
    f().addFiado(id, 2350);
    final msg = reminderMessage(f().accountOf(id)!, 'S/ 23.50');
    expect(msg, contains('Rosa'));
    expect(msg, contains('S/ 23.50'));
  });
}
