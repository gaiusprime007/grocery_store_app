import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// A Paystack reference is ~40 characters. In the payment card it sits on one
/// row beside its label, where it used to wrap onto a second line pressed
/// against "Transaction ID". It has to stay on one line and ellipsize.
void main() {
  testWidgets('a long reference stays on one line at phone width', (t) async {
    t.view.physicalSize = const Size(375, 700);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);

    const reference = 'GS-c7311e4b-9fbc-414e-8a23-12b6b7044d6b';

    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Transaction ID'),
                SizedBox(width: 12),
                Flexible(
                  child: Text(
                    reference,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(TestWidgetsFlutterBinding.instance.takeException(), isNull);

    final rendered = t.renderObject<RenderParagraph>(
      find.text(reference, findRichText: true),
    );
    expect(rendered.size.height, lessThan(30)); // one line, not two
  });
}
