import 'package:caserito/features/encargos/domain/leer_pedido.dart';
import 'package:caserito/features/encargos/domain/mensajes_pedido.dart';
import 'package:caserito/features/inventario/data/productos_ejemplo.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:flutter_test/flutter_test.dart';

/// Inventario de ejemplo; [stock] cambia el de algunas presentaciones.
List<ProductType> _inv([Map<String, double> stock = const {}]) => [
  for (final t in buildExampleInventory())
    t.copyWith(
      presentations: [
        for (final p in t.presentations) p.copyWith(stock: stock[p.id]),
      ],
    ),
];

/// "none:ej-pan-u x10" o "which:a|b".
String _show(OrderLine l) => l.doubt == OrderDoubt.which
    ? 'which:${l.options.map((o) => o.presentation.id).join('|')}'
    : '${l.doubt.name}:${l.pick?.presentation.id ?? ''} '
          'x${l.pick?.quantity ?? 0}';

void main() {
  test('el pedido de ejemplo: entiende tres y pregunta por dos', () {
    const m =
        'Buenas seño, me manda 2 kilos de arroz, 6 huevos, 10 panes, 1 leche '
        'y 1 aceite capri porfa, va mi hijito';
    final r = readOrder(m, _inv({'ej-aceite-capri-900': 0}));
    expect(r.map(_show), [
      'none:ej-arroz-granel-kg x2.0',
      'none:ej-huevos-u x6.0',
      'none:ej-pan-u x10.0',
      'which:ej-leche-gloria-400|ej-leche-laive-400|ej-leche-ideal-395',
      'out:ej-aceite-capri-900 x1.0',
    ]);
    // Ofrece primero el de precio más parecido.
    expect(r.last.options.map((o) => o.presentation.id), [
      'ej-aceite-cocinero-1',
      'ej-aceite-primor-900',
    ]);
    expect(r.last.asked, '1 aceite capri');
    expect(m.substring(r[3].start, r[3].end), '1 leche');
  });

  // Mensajes como los escribe la gente.
  const cases = {
    'medio kilo de azucar': ['none:ej-azucar-granel-kg x0.5'],
    '1/2 kg asucar': ['none:ej-azucar-granel-kg x0.5'],
    '½ kilo de arroz': ['none:ej-arroz-granel-kg x0.5'],
    'kilo y medio de arroz': ['none:ej-arroz-granel-kg x1.5'],
    '2 kilos y medio de arroz': ['none:ej-arroz-granel-kg x2.5'],
    'un cuarto de arroz': ['none:ej-arroz-granel-kg x0.25'],
    // Justo lo que trae la bolsa de 750 g: puede ser cualquiera.
    'tres cuartos de kilo de arroz': [
      'which:ej-arroz-granel-kg|ej-arroz-costeno-750',
    ],
    '250 g de arroz': ['none:ej-arroz-granel-kg x0.25'],
    '2,5 kg de arroz': ['none:ej-arroz-granel-kg x2.5'],
    'una docena de huevos': ['none:ej-huevos-u x12.0'],
    'media docena de huevos': ['none:ej-huevos-u x6.0'],
    '1 kg de huevos': ['none:ej-huevos-kg x1.0'],
    'seis huevitos y un pancito': [
      'none:ej-huevos-u x6.0',
      'none:ej-pan-u x1.0',
    ],
    '3 soles de pan': ['none:ej-pan-u x10.0'],
    'S/ 3 de pan': ['none:ej-pan-u x10.0'],
    'pan 10': ['none:ej-pan-u x10.0'],
    '2 leche gloria 1 aceite primor 6 huevos': [
      'none:ej-leche-gloria-400 x2.0',
      'none:ej-aceite-primor-900 x1.0',
      'none:ej-huevos-u x6.0',
    ],
    'huevos 6 aceite primor 1': [
      'none:ej-huevos-u x6.0',
      'none:ej-aceite-primor-900 x1.0',
    ],
    '2 kg de arroz 1 kg de pechuga': [
      'none:ej-arroz-granel-kg x2.0',
      'none:ej-pollo-pechuga-kg x1.0',
    ],
    '1 inca kola de 1.5 l': ['none:ej-inca-kola-1500 x1.0'],
    '1 inca cola de litro y medio': ['none:ej-inca-kola-1500 x1.0'],
    '2 cocacola 500ml': ['none:ej-coca-cola-500 x2.0'],
    '1 agua cielo 625': ['none:ej-agua-cielo-625 x1.0'],
    '1 atun a-1': ['none:ej-atun-a1-170 x1.0'],
    '1 aseite primor': ['none:ej-aceite-primor-900 x1.0'],
    '- 2 leche gloria\n- 1 sublime\n': [
      'none:ej-leche-gloria-400 x2.0',
      'none:ej-sublime-u x1.0',
    ],
    '[25/12 8:10 a. m.] Rosa: 10 panes\n[25/12 8:11 a. m.] Rosa: 2 sublime': [
      'none:ej-pan-u x10.0',
      'none:ej-sublime-u x2.0',
    ],
    // Dudas: nunca adivina.
    '1 inca kola': [
      'which:ej-inca-kola-500|ej-inca-kola-1500|ej-inca-kola-3000',
    ],
    '1 inca kola 2 l': [
      'which:ej-inca-kola-500|ej-inca-kola-1500|ej-inca-kola-3000',
    ],
    '1 kg de azucar': [
      'which:ej-azucar-granel-kg|ej-azucar-cartavio-1|ej-azucar-dulfina-1',
    ],
    '5 kg de arroz': ['which:ej-arroz-granel-kg|ej-arroz-paisana-5'],
    '1 pollo': ['which:ej-pollo-entero-kg|ej-pollo-pechuga-kg'],
    '3 platanos': ['which:ej-platano-seda-u|ej-platano-isla-u'],
    '1 leche condensada': [
      'which:ej-leche-gloria-400|ej-leche-laive-400|ej-leche-ideal-395',
    ],
    '100 huevos': ['short:ej-huevos-u x100.0'],
    '1 foco': ['unknown: x0.0'],
    'papel higienico': ['unknown: x0.0'],
    // Nada que pedir.
    'hola buenas tardes, gracias': <String>[],
    '': <String>[],
    '👍': <String>[],
  };
  for (final MapEntry(key: m, value: want) in cases.entries) {
    test('lee "${m.replaceAll('\n', ' / ')}"', () {
      expect(readOrder(m, _inv()).map(_show), want);
    });
  }

  test('no se cae con textos raros ni con una tienda vacía', () {
    for (final m in [
      '1/0 arroz', '0 huevos', '999999999999 pan', '.,;:', 's/', 'y medio', //
      'kilo', '½', 'İ 2 arroz 😀 y', '2' * 400, 'arroz ' * 500,
    ]) {
      final r = readOrder(m, _inv());
      for (final l in r) {
        expect(l.start, lessThan(l.end));
        expect(l.end, lessThanOrEqualTo(m.length));
      }
    }
    expect(readOrder('2 arroz', const []).single.doubt, OrderDoubt.unknown);
  });

  test('si no alcanza, ofrece lo que queda', () {
    final l = readOrder('100 huevos', _inv()).single;
    expect(l.options.first.quantity, 90);
  });

  test('la lista de hoy: frescos primero, sin agotados, con o sin precio', () {
    final s = todaySections(_inv({'ej-aceite-capri-900': 0}));
    expect(s.first.$1, 'Frescos');
    final m = todayListMessage(s, when: 'Viernes 25', withPrices: true);
    expect(m, contains('• Arroz extra: S/ 4.50 el kg'));
    expect(m, contains('• Huevos rosados: S/ 0.60 c/u'));
    expect(m, isNot(contains('Capri')));
    final sin = todayListMessage(s, when: 'Viernes 25', withPrices: false);
    expect(sin, isNot(contains('S/')));
  });

  test('la respuesta suma, pregunta por el cambio y avisa lo que no hay', () {
    final inv = _inv({'ej-aceite-capri-900': 0});
    final r = readOrder('2 kg de arroz, 1 aceite capri', inv);
    final text = replyMessage('Rosa', [
      ReplyLine(asked: r[0].asked, pick: r[0].pick),
      ReplyLine(
        asked: r[1].asked,
        pick: r[1].options.first,
        replaces: r[1].pick,
      ),
      const ReplyLine(asked: '1 foco'),
      const ReplyLine(asked: 'bajo en 10 minutos', isProduct: false),
    ]);
    expect(text, startsWith('Hola Rosa, tu pedido suma *S/ 18.50*:'));
    expect(
      text,
      contains(
        'No hay Aceite Capri Botella 900 ml, pero sí Aceite Cocinero '
        'Botella 1 L.',
      ),
    );
    expect(text, contains('Sin eso sería S/ 9.00.'));
    expect(text, contains('Hoy no tengo: 1 foco.'));
    expect(text, isNot(contains('minutos')));
  });

  test('un pedido con los nombres completos se entiende sin preguntar', () {
    final inv = _inv();
    final items = [for (final (_, list) in todaySections(inv)) ...list];
    final lines = [
      for (final (t, p) in items)
        '• 1 ${p.unit == SaleUnit.unidad ? '' : '${p.unit.short} de '}'
            '${plainProductName(t, p)}',
    ];
    final r = readOrder('Hola, quisiera pedir:\n${lines.join('\n')}', inv);
    expect(
      [for (final l in r) l.pick?.presentation.id],
      [for (final (_, p) in items) p.id],
    );
    expect(r.map((l) => l.doubt).toSet(), {OrderDoubt.none});
  });
}
