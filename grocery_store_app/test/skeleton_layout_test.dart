import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/constants/app_theme.dart';
import 'package:grocery_store_app/core/widgets/skeleton.dart';

Future<void> _pump(WidgetTester tester, Widget child, ThemeData theme) async {
  tester.view.physicalSize = const Size(375 * 3, 667 * 3); // iPhone SE
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  // The crash was "Vertical viewport was given unbounded height": a skeleton
  // ListView nested inside another scrollable. These cover every shape the
  // app actually uses.
  testWidgets('inside a CustomScrollView sliver (storefront feed)', (t) async {
    await _pump(
      t,
      const CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: SkeletonList.products(itemCount: 3)),
        ],
      ),
      AppTheme.light,
    );
    expect(find.byType(Skeleton), findsWidgets);
  });

  testWidgets('inside a parent ListView (dashboard section)', (t) async {
    await _pump(
      t,
      ListView(children: const [SkeletonList(itemCount: 3)]),
      AppTheme.light,
    );
    expect(find.byType(Skeleton), findsWidgets);
  });

  testWidgets('inside a SingleChildScrollView + Column (reviews)', (t) async {
    await _pump(
      t,
      SingleChildScrollView(
        child: Column(
          children: const [
            Text('Reviews'),
            SkeletonList(itemCount: 2, padding: EdgeInsets.all(8)),
          ],
        ),
      ),
      AppTheme.light,
    );
    expect(find.byType(Skeleton), findsWidgets);
  });

  testWidgets('as a full screen body, dark theme', (t) async {
    await _pump(t, const SkeletonDetail(), AppTheme.dark);
    expect(find.byType(Skeleton), findsWidgets);
  });
}
