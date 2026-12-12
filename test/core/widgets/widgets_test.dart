import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/theme/caserito_theme.dart';
import 'package:caserito/core/widgets/widgets.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: CaseritoTheme.light(),
  home: Scaffold(
    body: SingleChildScrollView(
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

void main() {
  group('PinPad', () {
    testWidgets('PIN completo llama onCompleted con los 4 dígitos', (t) async {
      String? received;
      await t.pumpWidget(
        _wrap(
          PinPad(
            onCompleted: (pin) async {
              received = pin;
              return true;
            },
          ),
        ),
      );
      for (final d in ['1', '2', '3', '4']) {
        await t.tap(find.bySemanticsLabel(d));
        await t.pump();
      }
      expect(received, '1234');
    });

    testWidgets('PIN incorrecto muestra error y limpia', (t) async {
      await t.pumpWidget(_wrap(PinPad(onCompleted: (_) async => false)));
      for (final d in ['9', '9', '9', '9']) {
        await t.tap(find.bySemanticsLabel(d));
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(find.text('PIN incorrecto. Inténtalo otra vez.'), findsOneWidget);
      expect(
        find.bySemanticsLabel('0 de 4 dígitos ingresados'),
        findsOneWidget,
      );
    });

    testWidgets('cuenta aunque el dedo se mueva o toque el borde', (t) async {
      String? received;
      await t.pumpWidget(
        _wrap(
          // Dentro de algo que se desplaza, como la pantalla de acceso.
          SingleChildScrollView(
            child: PinPad(
              onCompleted: (pin) async {
                received = pin;
                return true;
              },
            ),
          ),
        ),
      );
      // 1: el dedo se arrastra 30 px (antes se perdía como "deslizar").
      final g = await t.startGesture(t.getCenter(find.text('1')));
      await g.moveBy(const Offset(0, 30));
      await g.up();
      await t.pump();
      // 2: toque en el borde de la celda, fuera del círculo.
      await t.tapAt(t.getCenter(find.text('2')) + const Offset(42, 42));
      await t.pump();
      // 3 y 4: dos toques rápidos, uno encima del otro.
      final a = await t.startGesture(t.getCenter(find.text('3')));
      final b = await t.startGesture(t.getCenter(find.text('4')), pointer: 9);
      await a.up();
      await b.up();
      await t.pump();
      expect(received, '1234');
    });

    testWidgets('Borrar quita el último dígito', (t) async {
      await t.pumpWidget(_wrap(PinPad(onCompleted: (_) async => true)));
      await t.tap(find.bySemanticsLabel('5'));
      await t.tap(find.bySemanticsLabel('6'));
      await t.pump();
      await t.tap(find.bySemanticsLabel('Borrar'));
      await t.pump();
      expect(
        find.bySemanticsLabel('1 de 4 dígitos ingresados'),
        findsOneWidget,
      );
    });
  });

  group('DecimalField', () {
    testWidgets('acepta coma decimal y reporta el valor', (t) async {
      double? value;
      await t.pumpWidget(
        _wrap(DecimalField(label: 'Cantidad', onChanged: (v) => value = v)),
      );
      await t.enterText(find.byType(TextField), '2,75');
      expect(value, 2.75);
    });

    testWidgets('bloquea más decimales de los permitidos', (t) async {
      await t.pumpWidget(
        _wrap(const DecimalField(label: 'Precio', decimals: 2)),
      );
      await t.enterText(find.byType(TextField), '4.50');
      await t.enterText(find.byType(TextField), '4.505');
      expect(find.text('4.50'), findsOneWidget);
    });

    testWidgets('valida máximo y muestra el error', (t) async {
      double? value = 1;
      await t.pumpWidget(
        _wrap(
          DecimalField(label: 'Precio', max: 100, onChanged: (v) => value = v),
        ),
      );
      await t.enterText(find.byType(TextField), '150');
      await t.pump();
      expect(value, isNull);
      expect(find.text('Máximo 100'), findsOneWidget);
    });

    testWidgets('botón + suma el paso', (t) async {
      double? value;
      await t.pumpWidget(
        _wrap(
          DecimalField(
            label: 'Cantidad',
            initialValue: 1,
            step: 0.5,
            onChanged: (v) => value = v,
          ),
        ),
      );
      await t.tap(find.byTooltip('Sumar 0.5'));
      await t.pump();
      expect(value, 1.5);
    });
  });

  testWidgets('showConfirmDialog devuelve true al confirmar', (t) async {
    bool? result;
    await t.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showConfirmDialog(
              context,
              title: '¿Anular?',
              message: 'Mensaje',
              confirmLabel: 'Anular venta',
              destructive: true,
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await t.tap(find.text('abrir'));
    await t.pumpAndSettle();
    await t.tap(find.text('Anular venta'));
    await t.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('StatusChip muestra texto además del color', (t) async {
    await t.pumpWidget(_wrap(const StatusChip(status: StockStatus.expiring)));
    expect(find.text('Por vencer'), findsOneWidget);
  });
}
