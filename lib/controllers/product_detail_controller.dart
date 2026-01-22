import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pas_mobile_11pplg1_13/models/product_model.dart';
import 'package:pas_mobile_11pplg1_13/controllers/cart_controller.dart';

class ProductDetailController extends GetxController {
  late ProductModel product;
  var quantity = 1.obs;
  var isAddingToCart = false.obs;

  final firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is ProductModel) {
      product = Get.arguments as ProductModel;
    }
  }

  /// ➕ Tambah quantity
  void incrementQuantity() {
    quantity.value++;
  }

  /// ➖ Kurangi quantity (min 1)
  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  /// 🔄 Reset ke 1
  void resetQuantity() {
    quantity.value = 1;
  }

  /// 🛒 Add to Cart (Firestore)
  Future<bool> addToCart() async {
    try {
      isAddingToCart(true);

      // cek apakah produk sudah ada di cart
      final existing = await firestore
          .collection('cart')
          .where('productId', isEqualTo: product.id)
          .get();

      if (existing.docs.isNotEmpty) {
        // kalau sudah ada → update quantity
        final doc = existing.docs.first;
        final oldQty = doc['quantity'] as int;

        await doc.reference.update({
          'quantity': oldQty + quantity.value,
        });
      } else {
        // kalau belum ada → tambah baru
        await firestore.collection('cart').add({
          'productId': product.id,
          'title': product.title,
          'price': product.price,
          'image': product.image,
          'quantity': quantity.value,
        });
      }

      // refresh cart controller kalau ada
      if (Get.isRegistered<CartController>()) {
        Get.find<CartController>().fetchCart();
      }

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

  /// 🔍 Cek apakah produk ada di cart
  Future<bool> isProductInCart() async {
    try {
      final snapshot = await firestore
          .collection('cart')
          .where('productId', isEqualTo: product.id)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// 🔢 Ambil quantity produk di cart
  Future<int> getCartQuantity() async {
    try {
      final snapshot = await firestore
          .collection('cart')
          .where('productId', isEqualTo: product.id)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first['quantity'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  /// ✏️ Update quantity di cart
  Future<bool> updateCartQuantity(int newQuantity) async {
    try {
      final snapshot = await firestore
          .collection('cart')
          .where('productId', isEqualTo: product.id)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await snapshot.docs.first.reference.update({
          'quantity': newQuantity,
        });
      }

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

  /// ❌ Hapus produk dari cart
  Future<bool> removeFromCart() async {
    try {
      final snapshot = await firestore
          .collection('cart')
          .where('productId', isEqualTo: product.id)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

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
