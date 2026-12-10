import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../widgets/cat_face.dart';

/// Kerangka halaman login/register: latar gradasi, logo kucing, judul.
class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final CatMood mood;
  final Widget child;
  final Widget footer;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.footer,
    this.mood = CatMood.happy,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.background),
        child: Stack(
          children: [
            const _AuthDecor(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      children: [
                        CatBadge(size: 116, mood: mood),
                        const SizedBox(height: 18),
                        ShaderMask(
                          shaderCallback: (r) => const LinearGradient(
                            colors: [Color(0xFF7FA8F5), Color(0xFF9D7FF0), Color(0xFFF07CB6)],
                          ).createShader(r),
                          child: Text(
                            'Kitty Watchlist',
                            style: AppTheme.display(
                              size: 34,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Koleksi dan watchlist film kamu, rapi dan menggemaskan',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.inkSoft.withValues(alpha: 0.95),
                          ),
                        ),
                        const SizedBox(height: 26),
                        Container(
                          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.white),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.purple.withValues(alpha: 0.2),
                                blurRadius: 34,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: AppTheme.display(size: 26)),
                              const SizedBox(height: 4),
                              Text(
                                subtitle,
                                style: const TextStyle(color: AppColors.inkSoft),
                              ),
                              const SizedBox(height: 22),
                              child,
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        footer,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthDecor extends StatelessWidget {
  const _AuthDecor();

  @override
  Widget build(BuildContext context) {
    Widget blob(double size, Color color) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              color.withValues(alpha: 0.45),
              color.withValues(alpha: 0),
            ]),
          ),
        );
    Widget paw(double size, double angle) => Transform.rotate(
          angle: angle,
          child: Icon(Icons.pets_rounded,
              size: size, color: Colors.white.withValues(alpha: 0.6)),
        );
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(top: -70, right: -60, child: blob(240, AppColors.pink)),
          Positioned(top: 220, left: -90, child: blob(240, AppColors.blue)),
          Positioned(bottom: -80, right: -40, child: blob(280, AppColors.purple)),
          Positioned(top: 70, left: 30, child: paw(28, -0.4)),
          Positioned(top: 170, right: 36, child: paw(22, 0.5)),
          Positioned(bottom: 90, left: 44, child: paw(24, 0.3)),
          Positioned(bottom: 30, right: 90, child: paw(18, -0.2)),
        ],
      ),
    );
  }
}

/// Tautan teks kecil di bawah kartu auth.
class AuthFooterLink extends StatelessWidget {
  final String question;
  final String action;
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: const TextStyle(color: AppColors.inkSoft)),
        TextButton(
          onPressed: onTap,
          child: Text(
            action,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF8F76E8),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kotak pesan error di dalam form auth agar user langsung melihat alasannya.
class AuthErrorBanner extends StatelessWidget {
  final String? message;

  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.pinkSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.danger, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message!,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Field password dengan tombol lihat / sembunyikan.
class PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final RxBool obscure;
  final VoidCallback onToggle;
  final String? Function(String?) validator;
  final TextInputAction action;
  final VoidCallback? onSubmitted;

  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.obscure,
    required this.onToggle,
    required this.validator,
    this.action = TextInputAction.done,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => TextFormField(
        controller: controller,
        obscureText: obscure.value,
        textInputAction: action,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onFieldSubmitted: (_) => onSubmitted?.call(),
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.lock_rounded),
          suffixIcon: IconButton(
            tooltip: obscure.value ? 'Lihat password' : 'Sembunyikan password',
            onPressed: onToggle,
            icon: Icon(obscure.value
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded),
          ),
        ),
      ),
    );
  }
}
