import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../utils/app_feedback.dart';
import '../utils/error_mapper.dart';

/// Controller halaman login.
class LoginController extends GetxController {
  final AuthService _auth;

  LoginController(this._auth);

  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final errorMessage = RxnString();

  void toggleObscure() => obscurePassword.toggle();

  Future<void> login() async {
    FocusManager.instance.primaryFocus?.unfocus();
    errorMessage.value = null;
    if (!(formKey.currentState?.validate() ?? false)) {
      const msg = 'Periksa kembali format email dan password kamu.';
      errorMessage.value = msg;
      AppFeedback.error(msg);
      return;
    }

    isLoading.value = true;
    try {
      await _auth.login(email: emailC.text, password: passwordC.text);
      Get.offAllNamed(Routes.home);
      AppFeedback.success('Selamat datang kembali, ${_auth.email}');
    } catch (e) {
      final msg = ErrorMapper.message(e);
      errorMessage.value = msg;
      AppFeedback.error(msg);
    } finally {
      isLoading.value = false;
    }
  }

  void goToRegister() => Get.toNamed(Routes.register);

  @override
  void onClose() {
    emailC.dispose();
    passwordC.dispose();
    super.onClose();
  }
}
