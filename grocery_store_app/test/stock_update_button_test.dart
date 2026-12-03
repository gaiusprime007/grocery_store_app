import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/constants/app_theme.dart';
import 'package:grocery_store_app/features/admin/cubit/admin_categories_cubit.dart';
import 'package:grocery_store_app/features/admin/cubit/admin_inventory_cubit.dart';
import 'package:grocery_store_app/features/admin/cubit/admin_products_cubit.dart';
import 'package:grocery_store_app/features/admin/data/admin_repository.dart';
import 'package:grocery_store_app/features/admin/views/admin_product_details_screen.dart';
import 'package:grocery_store_app/models/products/product_inventory.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

class _Repo implements AdminRepository {
  int setCalls = 0;
  int adjustCalls = 0;
  int qty = 5;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  get api => throw UnimplementedError();

  @override
  Future<List<ProductInventoryModel>> fetchInventory() async => [
    ProductInventoryModel(id: '1', productId: 'p1', quantity: qty),
  ];

  @override
  Future<void> setStock({
    required String productId,
    required int quantity,
  }) async {
    setCalls++;
    qty = quantity;
  }

  @override
  Future<void> adjustStock({
    required String productId,
    required int adjustment,
    String? reason,
  }) async => adjustCalls++;

  @override
  Future<List<ProductModel>> fetchProducts() async => const [];
}

void main() {
  testWidgets('steppers stage a change; only Update commits it', (t) async {
    final repo = _Repo();
    final inventory = AdminInventoryCubit(repo: repo);
    await inventory.load();

    // Tall surface: the stock card sits below the media carousel, and a
    // ListView only builds what is visible.
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);

    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: inventory),
            BlocProvider(create: (_) => AdminProductsCubit(repo: repo)),
            BlocProvider(create: (_) => AdminCategoriesCubit(repo: repo)),
          ],
          child: AdminProductDetailsScreen(
            product: const ProductModel(id: 'p1', name: 'Banana'),
            onEdit: (_, _) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    // No pending change yet, so no Update button.
    expect(find.text('Update'), findsNothing);

    // Three taps on "+" — these must NOT hit the API.
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byIcon(Icons.add));
      await t.pump();
    }
    expect(repo.setCalls, 0, reason: 'staging must not call the API');
    expect(repo.adjustCalls, 0);
    expect(find.text('8'), findsOneWidget); // 5 + 3, staged
    expect(find.text('Update'), findsOneWidget);

    // Committing sends exactly one request for the whole change.
    await t.tap(find.text('Update'));
    await t.pumpAndSettle();
    expect(repo.setCalls, 1);
    expect(repo.qty, 8);
  });

  testWidgets('Cancel discards the staged figure', (t) async {
    final repo = _Repo();
    final inventory = AdminInventoryCubit(repo: repo);
    await inventory.load();

    // Tall surface: the stock card sits below the media carousel, and a
    // ListView only builds what is visible.
    t.view.physicalSize = const Size(1200, 3000);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);

    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: inventory),
            BlocProvider(create: (_) => AdminProductsCubit(repo: repo)),
            BlocProvider(create: (_) => AdminCategoriesCubit(repo: repo)),
          ],
          child: AdminProductDetailsScreen(
            product: const ProductModel(id: 'p1', name: 'Banana'),
            onEdit: (_, _) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    await t.tap(find.byIcon(Icons.add));
    await t.pump();
    expect(find.text('6'), findsOneWidget);

    await t.tap(find.text('Cancel'));
    await t.pump();

    expect(find.text('5'), findsOneWidget); // back to the server value
    expect(repo.setCalls, 0);
  });
}
