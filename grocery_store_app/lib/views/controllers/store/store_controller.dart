import 'package:get/get.dart';
import 'package:grocery_store_app/routes/route_names.dart';

import '../../../configs/test_data/test_products.dart';
import '../../../models/products/product_model.dart';

class StoreController extends GetxController {
  //Navbar
  final RxInt currentNavTabIndex = 0.obs;


  final List<String> routeNames = [
    RouteNames.store,
    RouteNames.orders,
    RouteNames.cart,
    RouteNames.profile,
  ];

  void changePage(int index) {
    if (index != currentNavTabIndex.value) {
      currentNavTabIndex.value = index;
    }
  }

  String get currentRoute => routeNames[currentNavTabIndex.value];

  var selectedTab = 'All Products'.obs;
  void switchTab(String tab) {
    selectedTab.value = tab;
  }

  final RxList<ProductModel> allProducts = <ProductModel>[].obs;
  final RxList<ProductModel> filteredProducts = <ProductModel>[].obs;
  final RxString selectedCategory = 'All'.obs;
  final RxString searchQuery = ''.obs;

   // Add this for current product details
  final Rx<Product?> currentProduct = Rx<Product?>(null);

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  void loadProducts() {
    allProducts.value = DummyData.generateProducts(count: 30);
    filteredProducts.value = allProducts;
  }

  // Add this method to get a single product by ID
  Product? getProductById(int id) {
    return allProducts.firstWhereOrNull((product) => product.id == id);
  }

  // Add this method to set current product
  void setCurrentProduct(int id) {
    currentProduct.value = getProductById(id);
  }

  // Add this method to get product by ID or return a default
  Product getProductDetails(int id) {
    final product = getProductById(id);
    if (product != null) {
      return product;
    }
    
    // Return a default product if not found
    return Product(
      id: id,
      name: 'Fresh Vegetables Mix',
      farmName: 'Green Valley Farm',
      price: 12.99,
      imageUrl: 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=400&h=300&fit=crop',
      status: 'In Stock',
      rating: 4.8,
      category: 'Vegetables',
      unit: 'kg',
      description: 'Fresh seasonal vegetables harvested daily from our organic farm. Includes a mix of leafy greens, peppers, and root vegetables.',
      isOrganic: true,
      isFavorite: false,
    );
  }


  void filterByCategory(String category) {
    selectedCategory.value = category;
    if (category == 'All') {
      filteredProducts.value = allProducts;
    } else {
      filteredProducts.value = allProducts
          .where((product) => product.category == category)
          .toList();
    }
  }

  void searchProducts(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filterByCategory(selectedCategory.value);
    } else {
      filteredProducts.value = allProducts
          .where(
            (product) =>
                product.name.toLowerCase().contains(query.toLowerCase()) ||
                product.farmName.toLowerCase().contains(query.toLowerCase()) ||
                product.category.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
  }

  void toggleFavorite(int productId) {
    final index = allProducts.indexWhere((p) => p.id == productId);
    if (index != -1) {
      allProducts[index] = Product(
        id: allProducts[index].id,
        name: allProducts[index].name,
        farmName: allProducts[index].farmName,
        price: allProducts[index].price,
        imageUrl: allProducts[index].imageUrl,
        status: allProducts[index].status,
        rating: allProducts[index].rating,
        category: allProducts[index].category,
        unit: allProducts[index].unit,
        description: allProducts[index].description,
        isOrganic: allProducts[index].isOrganic,
        isFavorite: !allProducts[index].isFavorite,
      );
      // Update filtered list too
      final filteredIndex = filteredProducts.indexWhere(
        (p) => p.id == productId,
      );
      if (filteredIndex != -1) {
        filteredProducts[filteredIndex] = allProducts[index];
      }

      // Update current product if it's the same
      if (currentProduct.value?.id == productId) {
        currentProduct.value = allProducts[index];
      }
    }
  }

  List<String> get categories {
    final allCats = allProducts.map((p) => p.category).toSet().toList();
    return ['All', ...allCats];
  }
}
