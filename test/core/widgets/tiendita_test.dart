import 'package:caserito/app.dart';
import 'package:caserito/core/widgets/illustrations/tiendita.dart';
import 'package:caserito/core/widgets/pin_pad.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 26, 15);

  test('la entrada solo sale tras 3 horas sin usar la app', () {
    bool after(Duration d) => shouldShowIntro(now.subtract(d), now);
    expect(shouldShowIntro(null, now), isTrue);
    expect(after(const Duration(minutes: 10)), isFalse);
    expect(after(const Duration(hours: 2, minutes: 59)), isFalse);
    expect(after(const Duration(hours: 3)), isTrue);
    expect(after(const Duration(hours: -1)), isTrue);
  });

  Future<ProviderContainer> open(WidgetTester t, {DateTime? lastUse}) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        if (lastUse != null)
          lastUseProvider.overrideWith(() => _LastUse(lastUse)),
      ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(container: c, child: const CaseritoApp()),
    );
    await t.pump();
    return c;
  }

  double padOpacity(WidgetTester t) => t
      .widgetList<Opacity>(
        find.ancestor(of: find.byType(PinPad), matching: find.byType(Opacity)),
      )
      .fold(1.0, (a, o) => a * o.opacity);

  testWidgets('la tiendita empieza al centro, sube y aparece el PIN', (
    t,
  ) async {
    await open(t);
    await t.pump(const Duration(milliseconds: 1000));
    final start = t.getCenter(find.byType(Tiendita));
    expect(start.dx, moreOrLessEquals(195, epsilon: 1));
    expect(start.dy, moreOrLessEquals(422, epsilon: 1));
    expect(padOpacity(t), 0);
    await t.pumpAndSettle();
    expect(t.getCenter(find.byType(Tiendita)).dy, lessThan(300));
    expect(padOpacity(t), 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('quien tiene prisa toca y escribe su PIN enseguida', (t) async {
    final c = await open(t);
    await t.pump(const Duration(milliseconds: 300));
    await t.tapAt(const Offset(195, 422));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(padOpacity(t), 1);
    expect(c.read(sessionProvider).unlocked, isFalse);
    for (final d in '1234'.split('')) {
      await t.tap(find.bySemanticsLabel(d).first);
      await t.pump(const Duration(milliseconds: 20));
    }
    await t.pump(const Duration(milliseconds: 300));
    expect(c.read(sessionProvider).unlocked, isTrue);
    expect(c.read(lastUseProvider), now);
    await t.pumpAndSettle();
  });

  testWidgets('si la usó hace poco, el PIN está de inmediato', (t) async {
    await open(t, lastUse: now.subtract(const Duration(minutes: 20)));
    expect(padOpacity(t), 1);
    expect(
      t.widget<Tiendita>(find.byType(Tiendita)).motion,
      TienditaMotion.none,
    );
  });

  testWidgets('con "quitar animaciones" aparece ya lista', (t) async {
    await t.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(home: Tiendita(motion: TienditaMotion.opening)),
      ),
    );
    final paint = t
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<TienditaPainter>()
        .single;
    expect(paint.progress, isNull);
    await t.pumpAndSettle();
  });
}

class _LastUse extends LastUseController {
  _LastUse(this.value);
  final DateTime value;
  @override
  DateTime? build() => value;
}
