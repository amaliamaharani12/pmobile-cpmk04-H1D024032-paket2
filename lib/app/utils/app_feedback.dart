import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';

/// Helper snackbar + navigasi kembali.
///
/// Semua aksi (tambah, ubah, hapus, login, dll.) diberi snackbar.
class AppFeedback {
  AppFeedback._();

  static void success(String message) => _show(
        title: 'Berhasil',
        message: message,
        icon: Icons.check_circle_rounded,
        colors: const [AppColors.mint, AppColors.blueSoft],
      );

  static void error(String message) => _show(
        title: 'Ups, ada masalah',
        message: message,
        icon: Icons.error_rounded,
        colors: const [AppColors.pinkSoft, AppColors.pink],
      );

  static void info(String message) => _show(
        title: 'Info',
        message: message,
        icon: Icons.info_rounded,
        colors: const [AppColors.blueSoft, AppColors.purpleSoft],
      );

  static void _show({
    required String title,
    required String message,
    required IconData icon,
    required List<Color> colors,
  }) {
    // Di unit test tidak ada overlay, jadi snackbar dilewati.
    if (Get.testMode) return;
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    if (Get.overlayContext != null) {
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundGradient: LinearGradient(colors: colors),
        colorText: AppColors.ink,
        icon: Icon(icon, color: AppColors.ink),
        margin: const EdgeInsets.all(16),
        borderRadius: 20,
        duration: const Duration(seconds: 4),
        boxShadows: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      );
      return;
    }
    final ctx = Get.context;
    if (ctx != null) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        SnackBar(
          content: Text('$title: $message'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Kembali ke halaman sebelumnya dengan hasil [result].
  ///
  /// Memakai Navigator langsung karena `Get.back()` di GetX 4 hanya menutup
  /// snackbar (tidak menutup halaman) bila ada snackbar yang sedang tampil.
  static void back<T>([T? result]) {
    final nav = Get.key.currentState;
    if (nav != null && nav.canPop()) nav.pop<T>(result);
  }
}
