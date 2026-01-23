import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pas_mobile_11pplg1_13/models/product_model.dart';

class ProductController extends GetxController {
  var isLoading = false.obs;
  var products = <ProductModel>[].obs;

  final firestore = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  /// 🔹 Ambil produk dari API + sinkron bookmark dari Firestore
  void fetchProducts() async {
    const url = 'https://fakestoreapi.com/products';

    try {
      isLoading(true);

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        final List<ProductModel> loadedProducts =
            data.map((item) => ProductModel.fromJson(item)).toList();

        // ambil data favorite dari firestore
        final favSnapshot = await firestore.collection('favorites').get();
        final favIds =
            favSnapshot.docs.map((e) => e['productId'] as int).toSet();

        // set bookmark status
        for (var p in loadedProducts) {
          p.isBookmarked = favIds.contains(p.id);
        }

        products.assignAll(loadedProducts);

        // 🔥 optional: simpan semua produk ke firestore (sekali saja)
        await syncProductsToFirestore(loadedProducts);
      } else {
        Get.snackbar("Error", "Failed to load data: ${response.statusCode}");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading(false);
    }
  }

  /// 🔹 Simpan produk API ke Firestore (biar bisa CRUD + stok nanti)
  Future<void> syncProductsToFirestore(List<ProductModel> items) async {
    for (var p in items) {
      final exist = await firestore
          .collection('products')
          .where('productId', isEqualTo: p.id)
          .get();

      if (exist.docs.isEmpty) {
        await firestore.collection('products').add({
          'productId': p.id,
          'title': p.title,
          'price': p.price,
          'description': p.description,
          'image': p.image,
          'isBookmarked': false,
        });
      }
    }
  }

  /// 🔹 Toggle bookmark (Firestore version)
  void toggleBookmark(ProductModel produk) async {
    final idx = products.indexWhere((p) => p.id == produk.id);
    if (idx == -1) return;

    final newValue = !products[idx].isBookmarked;
    products[idx].isBookmarked = newValue;
    products.refresh();

    try {
      // cek apakah sudah ada di favorites
      final existing = await firestore
          .collection('favorites')
          .where('productId', isEqualTo: produk.id)
          .get();

      if (newValue) {
        // tambah favorite
        if (existing.docs.isEmpty) {
          await firestore.collection('favorites').add({
            'productId': produk.id,
          });
        }
      } else {
        // hapus favorite
        for (var doc in existing.docs) {
          await doc.reference.delete();
        }
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to update bookmark: $e");
    }
  }
}
