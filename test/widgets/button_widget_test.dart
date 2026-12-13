import 'package:docdoc/presentation/widgets/button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child) =>
      MaterialApp(home: Scaffold(body: Center(child: child)));

  testWidgets('ButtonWidget shows its label', (tester) async {
    await tester.pumpWidget(host(ButtonWidget(text: 'Book now', onTap: () {})));

    expect(find.text('Book now'), findsOneWidget);
  });

  testWidgets('ButtonWidget calls onTap once per tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(ButtonWidget(text: 'Book now', onTap: () => taps++)),
    );

    await tester.tap(find.text('Book now'));
    await tester.pump();

    expect(taps, 1);
  });
}
