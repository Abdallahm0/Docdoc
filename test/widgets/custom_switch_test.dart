import 'package:docdoc/presentation/widgets/custom_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host({required bool initial, required List<bool> log}) {
    return MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            var value = initial;
            return StatefulBuilder(
              builder: (context, setInner) => CustomSwitch(
                value: value,
                onChanged: (v) {
                  log.add(v);
                  setInner(() => value = v);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  testWidgets('tapping an off switch reports true and moves the knob right',
      (tester) async {
    final log = <bool>[];
    await tester.pumpWidget(host(initial: false, log: log));

    expect(tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment,
        Alignment.centerLeft);

    await tester.tap(find.byType(CustomSwitch));
    await tester.pumpAndSettle();

    expect(log, [true]);
    expect(tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment,
        Alignment.centerRight);
  });

  testWidgets('tapping an on switch reports false', (tester) async {
    final log = <bool>[];
    await tester.pumpWidget(host(initial: true, log: log));

    await tester.tap(find.byType(CustomSwitch));
    await tester.pumpAndSettle();

    expect(log, [false]);
  });
}
