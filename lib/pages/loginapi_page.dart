import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pas_mobile_11pplg1_13/controllers/loginapi_controller.dart';
import 'package:pas_mobile_11pplg1_13/pages/home_page.dart';
import 'package:pas_mobile_11pplg1_13/pages/registerapi_page.dart';
import 'package:pas_mobile_11pplg1_13/widgets/responsive_layout.dart';

class LoginApiPage extends StatefulWidget {
  const LoginApiPage({super.key});

  @override
  State<LoginApiPage> createState() => _LoginApiPageState();
}

class _LoginApiPageState extends State<LoginApiPage> {
  late LoginApiController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(LoginApiController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveLayout(
        mobile: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 70),
              const Text(
                "Welcome Back!",
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Image.asset('assets/image.png', width: 150, height: 150),
              const SizedBox(height: 10),

              TextField(
                controller: controller.username,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Username',
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: controller.password,
                obscureText: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Password',
                ),
              ),
              const SizedBox(height: 20),

              Obx(() {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, 45),
                  ),
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          await controller.login();

                          if (controller.loginStatus.value
                              .toLowerCase()
                              .contains("success")) {
                            Get.snackbar(
                              "Login Berhasil",
                              "Selamat datang kembali!",
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.green.shade600,
                              colorText: Colors.white,
                            );
                            Get.offAll(() => HomePage());
                          }
                        },
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.black,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text("Login"),
                );
              }),

              const SizedBox(height: 20),

              TextButton(
                onPressed: () => Get.to(() => RegisterapiPage()),
                child: const Text("Belum punya akun? Register di sini"),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blue,
              ),
              ),
            ],
          ),
        ),
        tablet: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 500,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 30),
                    const Text(
                      "Welcome Back!",
                      style: TextStyle(
                        fontSize: 28,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Image.asset('assets/image.png', width: 200, height: 200),
                    const SizedBox(height: 20),
                    TextField(
                      controller: controller.username,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Username',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller.password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Password',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Obx(() {
                      return SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          onPressed: controller.isLoading.value
                              ? null
                              : () async {
                                  await controller.login();
                                  if (controller.loginStatus.value
                                      .toLowerCase()
                                      .contains("success")) {
                                    Get.snackbar(
                                      "Login Berhasil",
                                      "Selamat datang kembali!",
                                      snackPosition: SnackPosition.TOP,
                                      backgroundColor: Colors.green.shade600,
                                      colorText: Colors.white,
                                    );
                                    Get.offAll(() => HomePage());
                                  }
                                },
                          child: controller.isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.black,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text("Login"),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Get.to(() => RegisterapiPage()),
                      child: const Text("Belum punya akun? Register di sini"),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
