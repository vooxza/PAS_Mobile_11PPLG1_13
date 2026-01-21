import 'package:get/get.dart';
import 'package:pas_mobile_11pplg1_13/models/product_model.dart';
import 'package:pas_mobile_11pplg1_13/helpers/db_helper.dart';
import 'package:pas_mobile_11pplg1_13/controllers/cart_controller.dart';

class ProductDetailController extends GetxController {
  late ProductModel product;
  var quantity = 1.obs;
  var isAddingToCart = false.obs;
  final DBHelper dbHelper = DBHelper();

  @override
  void onInit() {
    super.onInit();
    // Get the product from arguments passed via Get.to()
    if (Get.arguments != null && Get.arguments is ProductModel) {
      product = Get.arguments as ProductModel;
    }
  }

  /// Increment product quantity
  void incrementQuantity() {
    quantity.value++;
  }

  /// Decrement product quantity (minimum is 1)
  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  /// Reset quantity to 1
  void resetQuantity() {
    quantity.value = 1;
  }

  /// Add product to cart with current quantity
  Future<bool> addToCart() async {
    try {
      isAddingToCart(true);
      
      // Get or create CartController
      CartController cartController;
      if (Get.isRegistered<CartController>()) {
        cartController = Get.find<CartController>();
      } else {
        cartController = Get.put(CartController());
      }
      
      // Add item through CartController which will reload the cart
      await cartController.addItemToCart(
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.image,
        quantity: quantity.value,
      );

      // Show success message
      Get.snackbar(
        "Success",
        "${product.title} added to cart!",
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );

      return true;
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to add to cart: $e",
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
      return false;
    } finally {
      isAddingToCart(false);
    }
  }

  /// Check if product is in cart
  Future<bool> isProductInCart() async {
    try {
      final cartItems = await dbHelper.getCart();
      return cartItems.any((item) => item['productId'] == product.id);
    } catch (e) {
      return false;
    }
  }

  /// Get quantity of product in cart
  Future<int> getCartQuantity() async {
    try {
      final cartItems = await dbHelper.getCart();
      final item = cartItems.firstWhereOrNull((item) => item['productId'] == product.id);
      return item?['quantity'] ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Update product quantity in cart
  Future<bool> updateCartQuantity(int newQuantity) async {
    try {
      await dbHelper.updateCart(product.id, newQuantity);
      return true;
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to update cart: $e",
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
  }

  /// Remove product from cart
  Future<bool> removeFromCart() async {
    try {
      await dbHelper.deleteCartByProductId(product.id);
      Get.snackbar(
        "Removed",
        "${product.title} removed from cart",
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to remove from cart: $e",
        snackPosition: SnackPosition.TOP,
      );
      return false;
    }
  }
}
