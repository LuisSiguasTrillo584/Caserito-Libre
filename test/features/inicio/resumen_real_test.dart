import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/features/ajustes/data/contacto.dart';
import 'package:caserito/features/inicio/domain/resumen_real.dart';
import 'package:caserito/features/ventas/domain/venta.dart';

Sale _sale(String id, int cents, DateTime at) =>
    Sale(id: id, lines: const [], totalCents: cents, createdAt: at);

void main() {
  final now = DateTime(2026, 12, 2, 18);

  group('buildDashboard', () {
    test('sin ventas no hay resumen', () {
      expect(
        buildDashboard(
          now: now,
          sales: const [],
          purchases: const [],
          movements: const [],
          products: const [],
        ),
        isNull,
      );
    });

    test('suma hoy, compara con ayer y arma 7 días', () {
      final s = buildDashboard(
        now: now,
        sales: [
          _sale('a', 1000, DateTime(2026, 12, 2, 9)),
          _sale('b', 500, DateTime(2026, 12, 2, 10)),
          _sale('c', 1000, DateTime(2026, 12, 1, 9)),
        ],
        purchases: const [],
        movements: const [],
        products: const [],
      )!;
      expect(s.soldToday, 15.0);
      expect(s.salesCount, 2);
      expect(s.salesDeltaPercent, closeTo(50, 0.001));
      expect(s.week, hasLength(7));
      expect(s.week.last.revenueCents, 1500);
      expect(s.isFictitious, isFalse);
    });

    test('sin ventas ayer no inventa porcentaje', () {
      final s = buildDashboard(
        now: now,
        sales: [_sale('venta-demo-1', 1000, DateTime(2026, 12, 2, 9))],
        purchases: const [],
        movements: const [],
        products: const [],
      )!;
      expect(s.salesDeltaPercent, isNull);
      expect(s.isFictitious, isTrue);
    });
  });

  group('correo al desarrollador', () {
    test('asunto fijo en mayúsculas', () {
      expect(
        contactSubject(ContactTopic.consulta, detail: 'Respaldos'),
        '[CASERITO] CONSULTA – Respaldos',
      );
      expect(contactSubject(ContactTopic.mejoras), '[CASERITO] MEJORAS');
    });

    test('el enlace lleva el asunto codificado y nada más', () {
      final uri = contactUri(ContactTopic.consulta, detail: 'R-1');
      expect(uri.scheme, 'mailto');
      expect(uri.query, startsWith('subject=%5BCASERITO%5D%20CONSULTA'));
      expect(uri.query, isNot(contains('body=')));
    });
  });
}
