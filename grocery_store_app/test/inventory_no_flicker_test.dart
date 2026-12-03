import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/features/admin/cubit/admin_inventory_cubit.dart';
import 'package:grocery_store_app/features/admin/data/admin_repository.dart';
import 'package:grocery_store_app/models/products/product_inventory.dart';

class _Repo implements AdminRepository {
  _Repo({this.fail = false});
  final bool fail;
  int adjustCalls = 0;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  get api => throw UnimplementedError();

  /// Rows the "server" holds. setStock upserts, like the real endpoint.
  final List<ProductInventoryModel> _rows = [
    const ProductInventoryModel(
      id: '1',
      productId: 'a',
      quantity: 5,
      flatName: 'Banana',
    ),
    const ProductInventoryModel(
      id: '2',
      productId: 'b',
      quantity: 9,
      flatName: 'Yam',
    ),
  ];

  @override
  Future<List<ProductInventoryModel>> fetchInventory() async =>
      List.unmodifiable(_rows);

  int setCalls = 0;

  @override
  Future<void> setStock({
    required String productId,
    required int quantity,
  }) async {
    setCalls++;
    final i = _rows.indexWhere((r) => r.productId == productId);
    if (i == -1) {
      _rows.add(
        ProductInventoryModel(
          id: 'new',
          productId: productId,
          quantity: quantity,
        ),
      );
    } else {
      _rows[i] = _rows[i].copyWith(quantity: quantity);
    }
  }

  @override
  Future<void> adjustStock({
    required String productId,
    required int adjustment,
    String? reason,
  }) async {
    adjustCalls++;
    if (fail) {
      throw ApiException(
        message: 'nope',
        type: ApiErrorType.badRequest,
        statusCode: 400,
      );
    }
  }
}

void main() {
  test('an untracked product is created, not adjusted', () async {
    // 'c' has no inventory row. The backend rejects an adjust on that with
    // "Inventory record not found", so the first tap must set an absolute
    // quantity instead — which upserts the row.
    final repo = _Repo();
    final c = AdminInventoryCubit(repo: repo);
    await c.load();

    await c.adjust('c', 1);

    expect(repo.adjustCalls, 0, reason: 'must not call adjust on a new row');
    expect(repo.setCalls, 1);
    // And it shows up straight away rather than looking like nothing happened.
    final loaded = c.state as AdminInventoryLoaded;
    expect(loaded.items.any((i) => i.productId == 'c'), isTrue);
  });

  test(
    'only the tapped product is pending — others never rebuild busy',
    () async {
      final c = AdminInventoryCubit(repo: _Repo());
      await c.load();

      final states = <AdminInventoryLoaded>[];
      c.stream.listen((s) {
        if (s is AdminInventoryLoaded) states.add(s);
      });

      await c.adjust('a', 1);

      // At no point is product 'b' marked busy.
      expect(states.every((s) => !s.isPending('b')), isTrue);
      // And 'a' is settled again at the end.
      final last = c.state as AdminInventoryLoaded;
      expect(last.isPending('a'), isFalse);
      expect(last.items.firstWhere((i) => i.productId == 'a').quantity, 6);
      // Untouched product keeps its value.
      expect(last.items.firstWhere((i) => i.productId == 'b').quantity, 9);
    },
  );

  test(
    'a failed change rolls back only that tile and keeps the list',
    () async {
      final c = AdminInventoryCubit(repo: _Repo(fail: true));
      await c.load();

      await c.adjust('a', -1);

      final s = c.state;
      expect(s, isA<AdminInventoryLoaded>()); // list not torn down
      final loaded = s as AdminInventoryLoaded;
      expect(loaded.items, hasLength(2));
      expect(loaded.items.firstWhere((i) => i.productId == 'a').quantity, 5);
      expect(loaded.error, 'nope');
    },
  );
}
