import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/register_controller.dart';
import '../../utils/validators.dart';
import '../widgets/cat_face.dart';
import '../widgets/pastel_widgets.dart';
import 'auth_widgets.dart';

/// Halaman register (email + password + ulangi password).
class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Buat akun baru',
      subtitle: 'Gratis, dan koleksimu tersimpan aman di cloud.',
      mood: CatMood.wink,
      footer: AuthFooterLink(
        question: 'Sudah punya akun?',
        action: 'Masuk di sini',
        onTap: controller.goToLogin,
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          children: [
            TextFormField(
              controller: controller.emailC,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: Validators.email,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_rounded),
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: controller.passwordC,
              label: 'Password (min. 6 karakter)',
              obscure: controller.obscurePassword,
              onToggle: controller.toggleObscure,
              validator: Validators.password,
              action: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: controller.confirmC,
              label: 'Ulangi password',
              obscure: controller.obscurePassword,
              onToggle: controller.toggleObscure,
              validator: (v) =>
                  Validators.confirmPassword(v, controller.passwordC.text),
              onSubmitted: controller.register,
            ),
            const SizedBox(height: 22),
            Obx(() => AuthErrorBanner(message: controller.errorMessage.value)),
            Obx(
              () => GradientButton(
                label: 'Daftar',
                icon: Icons.person_add_alt_1_rounded,
                loading: controller.isLoading.value,
                onPressed: controller.register,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
