import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/constants/app_theme.dart';

/// The app theme sizes buttons with `Size.fromHeight(54)` — infinite minimum
/// *width*. That is right for a full-width button in a Column and fatal for
/// one placed in a Row, which hands non-flex children unbounded width.
///
/// This pins the shape of the cancel row in order details: a themed button
/// beside an Expanded label must lay out, not throw.
void main() {
  testWidgets('an outlined button in a Row lays out under the app theme', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Row(
            children: [
              const Expanded(child: Text('You can still cancel this order.')),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(0, 40),
                ),
                child: const Text('Cancel order'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester_exception(), isNull);
    expect(find.text('Cancel order'), findsOneWidget);
  });
}

Object? tester_exception() =>
    TestWidgetsFlutterBinding.instance.takeException();
