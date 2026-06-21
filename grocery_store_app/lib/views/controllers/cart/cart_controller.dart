

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/models/cart/cart_items_model.dart';
import 'package:grocery_store_app/models/products/product_model.dart';

class CartController extends GetxController {
  // Reactive cart items list
  final RxList<CartItemsModel> _cartItems = <CartItemsModel>[].obs;
  
  // Getter for cart items (immutable)
  List<CartItemsModel> get cartItems => _cartItems.toList();
  
  // Get cart item count
  RxInt get totalItems => RxInt(
    _cartItems.fold(0, (total, item) => total + item.quantity)
  );
  
  // Check if cart is empty
  RxBool get isCartEmpty => RxBool(_cartItems.isEmpty);
  
  // Calculate total cart amount
  RxDouble get totalAmount => RxDouble(
    _cartItems.fold(0.0, (total, item) => total + item.totalPrice)
  );
  
  // Get item count for specific product
  int getProductQuantity(int productId) {
    final item = _cartItems.firstWhereOrNull((item) => item.product!.id == productId);
    return item?.quantity ?? 0;
  }
  
  // Check if product is in cart
  bool isProductInCart(int productId) {
    return _cartItems.any((item) => item.product!.id == productId);
  }
  
  // Get cart item by product ID
  CartItemsModel? getCartItem(int productId) {
    return _cartItems.firstWhereOrNull((item) => item.product!.id == productId);
  }
  
  // Add product to cart
  void addToCart(ProductModel product, {int quantity = 1}) {
    final existingIndex = _cartItems.indexWhere((item) => item.product!.id == product.id);
    
    if (existingIndex >= 0) {
      // Product exists, update quantity
      final existingItem = _cartItems[existingIndex];
      _cartItems[existingIndex] = existingItem.copywith(
        quantity: existingItem.quantity + quantity,
      );
    } else {
      // Product doesn't exist, add new item
      _cartItems.add(CartItemsModel(
        product: product,
        quantity: quantity, price: 1,
      ));
    }
    
    _showSuccessSnackbar('${product.name} added to cart');
    update();
  }
  
  // Add to cart with dialog option
  void addToCartWithDialog(ProductModel product, BuildContext context) {
    if (isProductInCart(product.id!)) {
      increaseQuantity(product.id!);
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add to Cart'),
        content: Text('Add "${product.name}" to your cart?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              addToCart(product);
              Get.back();
            },
            child: const Text('Add to Cart'),
          ),
        ],
      ),
    );
  }
  
  // Remove product from cart
  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.product!.id == productId);
    _showSuccessSnackbar('Item removed from cart');
    update();
  }
  
  // Remove product from cart with confirmation
  void removeFromCartWithConfirmation(int productId, BuildContext context) {
    final item = getCartItem(productId);
    if (item == null) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text('Remove "${item.product!.name}" from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              removeFromCart(productId);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  
  // Update product quantity
  void updateQuantity(int productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(productId);
      return;
    }
    
    final existingIndex = _cartItems.indexWhere((item) => item.product!.id== productId);
    
    if (existingIndex >= 0) {
      final existingItem = _cartItems[existingIndex];
      _cartItems[existingIndex] = existingItem.copywith(
        quantity: newQuantity,
      );
    }
    
    update();
  }
  
  // Increase quantity by 1
  void increaseQuantity(int productId) {
    final existingIndex = _cartItems.indexWhere((item) => item.product!.id == productId);
    
    if (existingIndex >= 0) {
      final existingItem = _cartItems[existingIndex];
      updateQuantity(productId, existingItem.quantity + 1);
    }
  }
  
  // Decrease quantity by 1
  void decreaseQuantity(int productId) {
    final existingIndex = _cartItems.indexWhere((item) => item.product!.id == productId);
    
    if (existingIndex >= 0) {
      final existingItem = _cartItems[existingIndex];
      updateQuantity(productId, existingItem.quantity - 1);
    }
  }
  
  // Clear entire cart
  void clearCart() {
    if (_cartItems.isNotEmpty) {
      _cartItems.clear();
      Get.snackbar(
        'Cart Cleared',
        'All items removed from cart',
        snackPosition: SnackPosition.BOTTOM,
      );
      update();
    }
  }
  
  // Clear cart with confirmation
  void clearCartWithConfirmation(BuildContext context) {
    if (_cartItems.isEmpty) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to remove all items from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              clearCart();
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Clear All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  
  // Get shipping cost
  double getShippingCost() {
    if (totalAmount.value >= 50.0) return 0.0;
    return 5.0; // Standard shipping
  }
  
  // Get tax amount (8% example)
  double getTaxAmount() {
    return totalAmount.value * 0.08;
  }
  
  // Get final total (subtotal + shipping + tax)
  double getFinalTotal() {
    return totalAmount.value + getShippingCost() + getTaxAmount();
  }
  
  // Format price
  String formatPrice(double price) {
    return '\$${price.toStringAsFixed(2)}';
  }
  
  // Checkout method
  Future<void> checkout() async {
    if (_cartItems.isEmpty) {
      Get.snackbar(
        'Cart Empty',
        'Add items to your cart before checkout',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    // Show loading
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    
    // Simulate processing
    await Future.delayed(const Duration(seconds: 2));
    
    Get.back(); // Close loading
    
    // Show success
    Get.defaultDialog(
      title: 'Order Successful!',
      middleText: 'Your order of ${formatPrice(getFinalTotal())} has been placed.',
      textConfirm: 'OK',
      onConfirm: () {
        clearCart();
        Get.back();
      },
    );
  }
  
  // Move item to wishlist (you'll need a WishlistController)
  void moveToWishlist(int productId) {
    final item = getCartItem(productId);
    if (item != null) {
      // Call wishlist controller here
      // wishlistController.addToWishlist(item.product);
      removeFromCart(productId);
    }
  }
  
  // Save for later (move to separate list)
  void saveForLater(int productId) {
    // Implement if needed
  }
  
  // Helper method for snackbars
  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green.withOpacity(0.9),
      colorText: Colors.white,
    );
  }
  
  // Helper method for error snackbars
  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.red.withOpacity(0.9),
      colorText: Colors.white,
    );
  }
}