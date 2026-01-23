import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:pas_mobile_11pplg1_13/pages/payment_page.dart';

// --- BAGIAN MODEL TIDAK DIUBAH ---
class CartItemModel {
  String docId;
  int productId;
  String title;
  double price;
  String image;
  int quantity;

  CartItemModel({
    required this.docId,
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  factory CartItemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CartItemModel(
      docId: doc.id,
      productId: data['productId'],
      title: data['title'],
      price: (data['price'] as num).toDouble(),
      image: data['image'],
      quantity: data['quantity'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'image': image,
      'quantity': quantity,
    };
  }
}

class CartController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  var cartItems = <CartItemModel>[].obs;
  var isLoading = false.obs;

  CollectionReference get cartRef => firestore.collection('cart');

  @override
  void onInit() {
    super.onInit();
    fetchCart();
  }

  Future<void> proceedToPayment() async {
    if (cartItems.isEmpty) {
      Get.snackbar("Info", "Keranjang kosong!");
      return;
    }

    try {
      isLoading(true);

      // BIAR GAK ERROR 500: Gunakan random agar Order ID selalu beda jauh
      String orderId =
          "PAS-${DateTime.now().millisecondsSinceEpoch}-${StackTrace.current.hashCode}";

      // BIAR MIDTRANS MAU MENERIMA: Gunakan .round() agar murni Integer tanpa sisa desimal
      int idrAmount = (totalPrice * 15000).round();

      print("📦 Mengirim ke Laravel: $orderId | Rp $idrAmount");

      final response = await http
          .post(
            Uri.parse("http://172.20.10.5:8000/api/get-snap-url"),
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode({
              "order_id": orderId,
              "amount": idrAmount,
              "customer_name": "User PAS",
              "customer_email": "test@user.com",
            }),
          )
          .timeout(const Duration(seconds: 15));

      print("📩 Respon Laravel: ${response.statusCode} - ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String? snapUrl = data['snap_url'];

        if (snapUrl != null && snapUrl.isNotEmpty) {
          isLoading(false);
          await Get.to(
            () => PaymentPage(
              snapUrl: snapUrl,
              orderId: orderId,
              amount: totalPrice,
            ),
          );
        }
      } else {
        // Ini akan memunculkan pesan error asli dari Laravel di layar HP lo
        final errorBody = jsonDecode(response.body);
        throw errorBody['error'] ?? "Server Error: ${response.statusCode}";
      }
    } catch (e) {
      isLoading(false);
      print("❌ ERROR DETAIL: $e");
      Get.snackbar("Error", "Gagal: $e");
    }
  }

  // --- KODE ASLI KAMU DIBAWAH INI (SAMA SEKALI TIDAK DIUBAH) ---
  Future<void> fetchCart() async {
    try {
      isLoading(true);
      final snapshot = await cartRef.get();
      final items = snapshot.docs
          .map((doc) => CartItemModel.fromFirestore(doc))
          .toList();
      cartItems.assignAll(items);
    } catch (e) {
      Get.snackbar("Error", "Fetch cart failed: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> addItemToCart({
    required int productId,
    required String title,
    required double price,
    required String image,
    required int quantity,
  }) async {
    try {
      final query = await cartRef
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final oldQty = doc['quantity'];
        await cartRef.doc(doc.id).update({'quantity': oldQty + quantity});
      } else {
        await cartRef.add({
          'productId': productId,
          'title': title,
          'price': price,
          'image': image,
          'quantity': quantity,
        });
      }
      await fetchCart();
    } catch (e) {
      Get.snackbar("Error", "Add to cart failed: $e");
    }
  }

  Future<void> incrementQuantity(int productId) async {
    try {
      final query = await cartRef
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final qty = doc['quantity'];
        await cartRef.doc(doc.id).update({'quantity': qty + 1});
        await fetchCart();
      }
    } catch (e) {
      Get.snackbar("Error", "Update quantity failed: $e");
    }
  }

  Future<void> decrementQuantity(int productId) async {
    try {
      final query = await cartRef
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        final qty = doc['quantity'];
        if (qty > 1) {
          await cartRef.doc(doc.id).update({'quantity': qty - 1});
        } else {
          await cartRef.doc(doc.id).delete();
        }
        await fetchCart();
      }
    } catch (e) {
      Get.snackbar("Error", "Update quantity failed: $e");
    }
  }

  Future<void> removeFromCart(int productId) async {
    try {
      final query = await cartRef
          .where('productId', isEqualTo: productId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        await cartRef.doc(query.docs.first.id).delete();
        await fetchCart();
      }
    } catch (e) {
      Get.snackbar("Error", "Remove failed: $e");
    }
  }

  Future<void> clearCart() async {
    try {
      final snapshot = await cartRef.get();
      for (var doc in snapshot.docs) {
        await cartRef.doc(doc.id).delete();
      }
      cartItems.clear();
    } catch (e) {
      Get.snackbar("Error", "Clear cart failed: $e");
    }
  }

  double get totalPrice {
    double total = 0;
    for (var item in cartItems) {
      total += item.subtotal;
    }
    return total;
  }

  Future<void> checkout() async {
    await clearCart();
    Get.snackbar("Success", "Checkout successful!");
  }

  Future<void> refreshCart() async {
    await fetchCart();
  }
}
