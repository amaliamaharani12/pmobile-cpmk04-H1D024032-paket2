import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../utils/app_feedback.dart';
import '../utils/error_mapper.dart';

/// Controller halaman register.
class RegisterController extends GetxController {
  final AuthService _auth;

  RegisterController(this._auth);

  final formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final confirmC = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final errorMessage = RxnString();

  void toggleObscure() => obscurePassword.toggle();

  Future<void> register() async {
    FocusManager.instance.primaryFocus?.unfocus();
    errorMessage.value = null;
    if (!(formKey.currentState?.validate() ?? false)) {
      const msg = 'Periksa kembali isian email dan password kamu.';
      errorMessage.value = msg;
      AppFeedback.error(msg);
      return;
    }

    isLoading.value = true;
    try {
      final loggedIn = await _auth.register(
        email: emailC.text,
        password: passwordC.text,
      );
      if (loggedIn) {
        Get.offAllNamed(Routes.home);
        AppFeedback.success('Akun berhasil dibuat. Selamat datang!');
      } else {
        // Konfirmasi email aktif di Supabase: user harus klik link di email.
        goToLogin();
        AppFeedback.info(
          'Akun dibuat. Cek email untuk konfirmasi, lalu login.',
        );
      }
    } catch (e) {
      final msg = ErrorMapper.message(e);
      errorMessage.value = msg;
      AppFeedback.error(msg);
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() {
    final nav = Get.key.currentState;
    if (nav != null && nav.canPop()) {
      AppFeedback.back();
    } else {
      Get.offAllNamed(Routes.login);
    }
  }

  @override
  void onClose() {
    emailC.dispose();
    passwordC.dispose();
    confirmC.dispose();
    super.onClose();
  }
}
