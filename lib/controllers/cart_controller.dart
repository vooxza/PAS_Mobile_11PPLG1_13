import 'package:get/get.dart';
import 'package:pas_mobile_11pplg1_13/helpers/db_helper.dart';

class CartItem {
  int id;
  int productId;
  String title;
  double price;
  String image;
  int quantity;

  CartItem({
    required this.id,
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
  });

  double get subtotal => price * quantity;
}

class CartController extends GetxController {
  final DBHelper dbHelper = DBHelper();
  
  var cartItems = <CartItem>[].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  /// Load all cart items from database
  Future<void> loadCart() async {
    try {
      isLoading(true);
      final rawItems = await dbHelper.getCart();
      
      final items = rawItems.map((item) {
        return CartItem(
          id: item['id'] as int,
          productId: item['productId'] as int,
          title: item['title'] as String,
          price: item['price'] as double,
          image: item['image'] as String,
          quantity: item['quantity'] as int,
        );
      }).toList();
      
      cartItems.assignAll(items);
    } catch (e) {
      Get.snackbar("Error", "Failed to load cart: $e");
    } finally {
      isLoading(false);
    }
  }

  /// Get total number of items in cart
  int get totalItems {
    return cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Get total price of all items
  double get totalPrice {
    return cartItems.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  /// Update quantity of a cart item
  Future<bool> updateQuantity(int productId, int newQuantity) async {
    try {
      if (newQuantity <= 0) {
        return await removeFromCart(productId);
      }

      await dbHelper.updateCart(productId, newQuantity);
      
      final index = cartItems.indexWhere((item) => item.productId == productId);
      if (index != -1) {
        cartItems[index].quantity = newQuantity;
        cartItems.refresh();
      }
      
      return true;
    } catch (e) {
      Get.snackbar("Error", "Failed to update quantity: $e");
      return false;
    }
  }

  /// Increment quantity of a cart item
  Future<bool> incrementQuantity(int productId) async {
    final index = cartItems.indexWhere((item) => item.productId == productId);
    if (index != -1) {
      return await updateQuantity(productId, cartItems[index].quantity + 1);
    }
    return false;
  }

  /// Decrement quantity of a cart item
  Future<bool> decrementQuantity(int productId) async {
    final index = cartItems.indexWhere((item) => item.productId == productId);
    if (index != -1) {
      final newQuantity = cartItems[index].quantity - 1;
      return await updateQuantity(productId, newQuantity);
    }
    return false;
  }

  /// Remove item from cart
  Future<bool> removeFromCart(int productId) async {
    try {
      await dbHelper.deleteCartByProductId(productId);
      cartItems.removeWhere((item) => item.productId == productId);
      
      Get.snackbar(
        "Removed",
        "Item removed from cart",
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
      
      return true;
    } catch (e) {
      Get.snackbar("Error", "Failed to remove item: $e");
      return false;
    }
  }

  /// Clear entire cart
  Future<bool> clearCart() async {
    try {
      await dbHelper.clearCart();
      cartItems.clear();
      
      Get.snackbar(
        "Cleared",
        "Cart cleared successfully",
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
      
      return true;
    } catch (e) {
      Get.snackbar("Error", "Failed to clear cart: $e");
      return false;
    }
  }

  /// Checkout - process order and clear cart
  Future<bool> checkout() async {
    try {
      if (cartItems.isEmpty) {
        Get.snackbar("Info", "Cart is empty");
        return false;
      }

      // TODO: Implement API call to backend for order processing
      // For now, we'll just clear the cart
      
      Get.snackbar(
        "Success",
        "Order placed successfully!",
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
      
      await clearCart();
      return true;
    } catch (e) {
      Get.snackbar("Error", "Checkout failed: $e");
      return false;
    }
  }

  /// Check if cart is empty
  bool get isEmpty => cartItems.isEmpty;

  /// Refresh cart data from database
  Future<void> refreshCart() async {
    await loadCart();
  }

  /// Add item to cart and reload
  Future<bool> addItemToCart({
    required int productId,
    required String title,
    required double price,
    required String image,
    required int quantity,
  }) async {
    try {
      await dbHelper.insertCart(
        productId: productId,
        title: title,
        price: price,
        image: image,
        quantity: quantity,
      );
      
      // Reload cart from database to ensure UI updates
      await loadCart();
      return true;
    } catch (e) {
      Get.snackbar("Error", "Failed to add to cart: $e");
      return false;
    }
  }
}
