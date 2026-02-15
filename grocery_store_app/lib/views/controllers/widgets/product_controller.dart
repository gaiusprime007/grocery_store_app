// controllers/product_controller.dart
import 'package:get/get.dart';
import '../../../configs/test_data/test_products.dart';
import '../../../models/products/product_model.dart';


class ProductController extends GetxController {
  final RxList<ProductModel> allProducts = <ProductModel>[].obs;
  final RxList<ProductModel> filteredProducts = <ProductModel>[].obs;
  final RxString selectedCategory = 'All'.obs;
  final RxString searchQuery = ''.obs;
  
  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }
  
  void loadProducts() {
    allProducts.value = DummyData.generateProducts(count: 30);
    filteredProducts.value = allProducts;
  }
  
  void filterByCategory(String category) {
    selectedCategory.value = category;
    if (category == 'All') {
      filteredProducts.value = allProducts.toList();
    } else {
      filteredProducts.value = allProducts
          .where((product) => (product.category?.toString() ?? '') == category)
          .toList();
    }
  }
  
  void searchProducts(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filterByCategory(selectedCategory.value);
    } else {
      filteredProducts.value = allProducts
          .where((product) =>
              product.name!.toLowerCase().contains(query.toLowerCase()) ||
              product.supplier!.toLowerCase().contains(query.toLowerCase()) ||
              (product.category?.toString() ?? '')
                  .toLowerCase()
                  .contains(query.toLowerCase()))
          .toList();
    }
  }
  
  void toggleFavorite(String productId) {
    final index = allProducts.indexWhere((p) => p.id == productId);
    if (index != -1) {
      allProducts[index] = ProductModel(
        id: allProducts[index].id,
        name: allProducts[index].name,
        supplier: allProducts[index].supplier,
        price: allProducts[index].price,
        imageUrl: allProducts[index].imageUrl,
        status: allProducts[index].status,
        ratings: allProducts[index].ratings,
        category: allProducts[index].category,
        unit: allProducts[index].unit,
        description: allProducts[index].description,
        isOrganic: allProducts[index].isOrganic,
        isFavorite: allProducts[index].isFavorite,
      );
      // Update filtered list too
      final filteredIndex = filteredProducts.indexWhere((p) => p.id == productId);
      if (filteredIndex != -1) {
        filteredProducts[filteredIndex] = allProducts[index];
      }
    }
  // List<String> get categories {
  //   final allCat = allProducts
  //       .map((p) => p.category?.toString() ?? '')
  //       .toSet()
  //       .where((s) => s.isNotEmpty)
  //       .toList();
  //   return ['All', ...allCat];
  // }
    // return ['All', ...allCat];
  }
}