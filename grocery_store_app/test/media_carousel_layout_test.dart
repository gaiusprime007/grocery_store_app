import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/core/widgets/media_carousel.dart';
import 'package:grocery_store_app/models/products/product_media_model.dart';

/// The gallery is used two ways: in a scrolling page (height unbounded, so
/// aspect ratio + thumbnail strip), and inside the collapsing app bar on
/// product details, whose height is fixed. The second used to overflow the
/// bottom by the height of the thumbnails.
void main() {
  final media = [
    const ProductMediaModel(url: '/uploads/a.jpg', position: 0),
    const ProductMediaModel(url: '/uploads/b.jpg', position: 1),
  ];

  testWidgets('fits a fixed height (collapsing app bar)', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 375,
              height: 300, // SliverAppBar expandedHeight
              child: MediaCarousel(media: media, aspectRatio: 1),
            ),
          ),
        ),
      ),
    );

    expect(TestWidgetsFlutterBinding.instance.takeException(), isNull);
    expect(find.text('1/2'), findsOneWidget);
    // 300px is room for both: the gallery gives way, the strip stays.
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('drops the strip when the box is too short for both', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 375,
              height: 120,
              child: MediaCarousel(media: media, aspectRatio: 1),
            ),
          ),
        ),
      ),
    );

    expect(TestWidgetsFlutterBinding.instance.takeException(), isNull);
    expect(find.byType(ListView), findsNothing);
    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('keeps the thumbnail strip when height is free', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: MediaCarousel(media: media)),
        ),
      ),
    );

    expect(TestWidgetsFlutterBinding.instance.takeException(), isNull);
    expect(find.byType(ListView), findsOneWidget); // the thumbnails
  });
}
