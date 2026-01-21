import 'package:get/get.dart';
import 'package:pas_mobile_11pplg1_13/controllers/cart_controller.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CartController>(() => CartController());
  }
}
