// utils/dummy_data.dart
import 'package:grocery_store_app/models/products/category_model.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

class DummyData {
  static List<ProductModel> generateProducts({int count = 20}) {
    final List<ProductModel> products = [];

    /// ✅ Categories
    final List<CategoryModel> categories = [
      const CategoryModel(id: 1, name: 'Fruits'),
      const CategoryModel(id: 2, name: 'Vegetables'),
      const CategoryModel(id: 3, name: 'Dairy'),
      const CategoryModel(id: 4, name: 'Meat'),
      const CategoryModel(id: 5, name: 'Bakery'),
      const CategoryModel(id: 6, name: 'Organic'),
      const CategoryModel(id: 7, name: 'Seasonal'),
      const CategoryModel(id: 8, name: 'Local Favorites'),
      const CategoryModel(id: 9, name: 'Exotic'),
      const CategoryModel(id: 10, name: 'Herbs'),
    ];

    final List<String> foodItems = [
      'Fresh Apples',
      'Organic Tomatoes',
      'Sweet Corn',
      'Green Peas',
      'Red Bell Pepper',
      'Sweet Potatoes',
      'Fresh Lettuce',
      'Carrots',
      'Broccoli',
      'Cauliflower',
      'Spinach',
      'Cucumbers',
      'Onions',
      'Garlic',
      'Ginger',
      'Strawberries',
      'Blueberries',
      'Bananas',
      'Oranges',
      'Lemons',
      'Avocados',
      'Mangoes',
      'Pineapple',
      'Watermelon',
      'Grapes',
    ];

    final List<String> farmNames = [
      'Green Valley Farms',
      'Organic Harvest',
      'Sunshine Fields',
      'Fresh Garden Co.',
      'Nature\'s Best',
      'Happy Farm Produce',
      'Local Roots Farm',
      'Pure Harvest Organics',
      'Family Farm Co.',
      'Golden Harvest',
    ];

    final List<String> statuses = [
      'In Stock',
      'Low Stock',
      'Out of Stock'
    ];

    final List<String> imageUrls = [
      'https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400',
      'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400',
      'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?w=400',
      'https://images.unsplash.com/photo-1579113800032-c38bd7635818?w=400',
      'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=400',
    ];

    final List<String> descriptions = [
      'Freshly harvested, rich in vitamins and minerals',
      'Organically grown without pesticides',
      'Sweet and juicy, perfect for salads',
      'Crisp and refreshing, great for snacking',
      'Farm-to-table quality guaranteed',
    ];

    final List<String> units = ['kg', 'bunch', 'piece', 'pack'];

    for (int i = 0; i < count; i++) {
      final foodItem = foodItems[i % foodItems.length];
      final farmName = farmNames[i % farmNames.length];
      final price = 5.0 + (i * 1.25);
      final discount = price * 0.9;
      final imageUrl = imageUrls[i % imageUrls.length];
      final status = statuses[i % statuses.length];
      final rating = 3.5 + (i % 3) * 0.5;
      final category = categories[i % categories.length];
      final unit = units[i % units.length];
      final description = descriptions[i % descriptions.length];
      final isOrganic = i % 3 == 0;
      final isFavorite = i % 5 == 0;

      products.add(
        ProductModel(
          id: i + 1,
          name: foodItem,
          supplier: farmName,
          price: double.parse(price.toStringAsFixed(2)),
          discountPrice: double.parse(discount.toStringAsFixed(2)),
          imageUrl: imageUrl,
          status: status,
          ratings: rating,
          category: category,
          unit: unit,
          description: description,
          isOrganic: isOrganic,
          isFavorite: isFavorite,
          isActive: status != 'Out of Stock',
        ),
      );
    }

    return products;
  }

  /// ✅ Filter by Category Name
  static List<ProductModel> getProductsByCategory(String categoryName) {
    return generateProducts()
        .where((product) =>
            product.category?.name == categoryName)
        .toList();
  }

  /// ✅ Featured (first 6)
  static List<ProductModel> getFeaturedProducts() {
    return generateProducts().take(6).toList();
  }

  /// ✅ Organic Products
  static List<ProductModel> getOrganicProducts() {
    return generateProducts()
        .where((product) => product.isOrganic == true)
        .toList();
  }
}

