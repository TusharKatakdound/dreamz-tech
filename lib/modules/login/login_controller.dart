import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../auth/auth_controller.dart';

class LoginController extends GetxController {
  final AuthController _authController = Get.find<AuthController>();

  final usernameController = TextEditingController(text: 'dragonforcetst.98@gmail.com');
  final passwordController = TextEditingController(text: 'Dragon@123');
  final formKey = GlobalKey<FormState>();

  var isPasswordVisible = false.obs;

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void onLoginClick() {
    if (formKey.currentState?.validate() ?? false) {
      _authController.login(
        usernameController.text.trim(),
        passwordController.text.trim(),
      );
    }
  }

  bool get isLoading => _authController.isLoading.value;
}
