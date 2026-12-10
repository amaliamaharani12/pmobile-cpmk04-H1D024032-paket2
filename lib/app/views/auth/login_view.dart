import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/login_controller.dart';
import '../../utils/validators.dart';
import '../widgets/pastel_widgets.dart';
import 'auth_widgets.dart';

/// Halaman login (email + password).
class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Halo lagi!',
      subtitle: 'Masuk untuk melihat koleksi film kamu.',
      footer: AuthFooterLink(
        question: 'Belum punya akun?',
        action: 'Daftar sekarang',
        onTap: controller.goToRegister,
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
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_rounded),
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: controller.passwordC,
              label: 'Password',
              obscure: controller.obscurePassword,
              onToggle: controller.toggleObscure,
              validator: Validators.password,
              onSubmitted: controller.login,
            ),
            const SizedBox(height: 22),
            Obx(() => AuthErrorBanner(message: controller.errorMessage.value)),
            Obx(
              () => GradientButton(
                label: 'Masuk',
                icon: Icons.login_rounded,
                loading: controller.isLoading.value,
                onPressed: controller.login,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
