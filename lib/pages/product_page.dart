import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pas_mobile_11pplg1_13/controllers/product_controller.dart';
import 'package:pas_mobile_11pplg1_13/controllers/bottomnav_controller.dart';
import 'package:pas_mobile_11pplg1_13/pages/product_detail_page.dart';
import 'package:pas_mobile_11pplg1_13/widgets/widget_bookmark.dart';
import 'package:pas_mobile_11pplg1_13/widgets/responsive_layout.dart';

class ProductPage extends StatelessWidget {
  ProductPage({super.key});

  final controller = Get.find<ProductController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),

      // ... (keep other parts same)

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          "Product Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // TOMBOL MENUJU KERANJANG
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              // Pindah tab ke index 2 (Cart) di HomePage
              Get.find<BottomNavController>().changeTab(2);
              // Kembali ke halaman utama (HomePage)
              Get.back(); 
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      


      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final listWidget = RefreshIndicator(
          onRefresh: () async {
            controller.fetchProducts();
          },
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: controller.products.length,
            itemBuilder: (context, index) {
              final produk = controller.products[index];

              return GestureDetector(
                onTap: () {
                  Get.to(() => ProductDetailPage(product: produk));
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Material(
                    elevation: 3,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              produk.image,
                              width: 50,
                              height: 50,
                              fit: BoxFit.contain,
                            ),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  produk.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  "\$${produk.price}",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          WidgetBookmark(
                            initialValue: produk.isBookmarked,
                            onChanged: (value) =>
                                controller.toggleBookmark(produk),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );

        final gridWidget = RefreshIndicator(
          onRefresh: () async {
            controller.fetchProducts();
          },
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
            ),
            itemCount: controller.products.length,
            itemBuilder: (context, index) {
              final produk = controller.products[index];
              return GestureDetector(
                onTap: () {
                  Get.to(() => ProductDetailPage(product: produk));
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(6),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              produk.image,
                              width: 40,
                              height: 40,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              produk.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "\$${produk.price}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                WidgetBookmark(
                                  initialValue: produk.isBookmarked,
                                  onChanged: (value) =>
                                      controller.toggleBookmark(produk),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        return ResponsiveLayout(
          mobile: listWidget,
          tablet: gridWidget,
        );
      }),
    );
  }
}
