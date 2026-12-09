import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'cat_face.dart';

/// Dialog konfirmasi hapus memakai `Get.dialog`.
/// Mengembalikan `true` bila user memilih "Hapus".
Future<bool> showDeleteConfirmDialog(String judul) async {
  final result = await Get.dialog<bool>(
    Builder(
      builder: (context) => AlertDialog(
        icon: const CatBadge(size: 72, mood: CatMood.sad),
        title: Text('Hapus film?', style: AppTheme.display(size: 22)),
        content: Text(
          '"$judul" akan dihapus dari koleksi beserta posternya. '
          'Aksi ini tidak bisa dibatalkan.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.inkSoft, height: 1.4),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              side: const BorderSide(color: AppColors.purple),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
            child: const Text('Batal'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_rounded),
            label: const Text('Hapus'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            ),
          ),
        ],
      ),
    ),
    barrierColor: AppColors.ink.withValues(alpha: 0.35),
  );
  return result ?? false;
}

/// Dialog konfirmasi logout memakai `Get.dialog`.
Future<bool> showLogoutConfirmDialog() async {
  final result = await Get.dialog<bool>(
    Builder(
      builder: (context) => AlertDialog(
        icon: const CatBadge(size: 72, mood: CatMood.sleepy),
        title: Text('Keluar dari akun?', style: AppTheme.display(size: 22)),
        content: const Text(
          'Kamu perlu login lagi untuk melihat koleksi film.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.inkSoft),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF8F76E8),
              shape: const StadiumBorder(),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    ),
    barrierColor: AppColors.ink.withValues(alpha: 0.35),
  );
  return result ?? false;
}
