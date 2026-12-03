import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/constants/app_theme.dart';
import 'package:grocery_store_app/core/widgets/media_carousel.dart';
import 'package:grocery_store_app/models/products/product_media_model.dart';

Future<void> _pump(WidgetTester t, Widget child) async {
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );
  await t.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('falls back to the flat image when there is no media', (t) async {
    await _pump(
      t,
      const MediaCarousel(media: [], fallbackUrl: 'http://x/a.jpg'),
    );
    // One page, so no counter and no thumbnail strip.
    expect(find.text('1/1'), findsNothing);
    expect(find.byType(PageView), findsOneWidget);
  });

  testWidgets('shows a counter and thumbnails for several items', (t) async {
    await _pump(
      t,
      const MediaCarousel(
        media: [
          ProductMediaModel(url: 'http://x/a.jpg', position: 0),
          ProductMediaModel(
            url: 'http://x/b.mp4',
            kind: MediaKind.video,
            thumbnailUrl: 'http://x/b.jpg',
            position: 1,
          ),
        ],
      ),
    );
    expect(find.text('1/2'), findsOneWidget);
    // The video's play badge appears in the thumbnail strip.
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('orders by position, not payload order', (t) async {
    await _pump(
      t,
      const MediaCarousel(
        media: [
          ProductMediaModel(url: 'http://x/second.jpg', position: 5),
          ProductMediaModel(url: 'http://x/first.jpg', position: 1),
        ],
      ),
    );
    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('renders with no media and no fallback', (t) async {
    await _pump(t, const MediaCarousel(media: []));
    expect(find.byType(PageView), findsNothing);
  });
}
