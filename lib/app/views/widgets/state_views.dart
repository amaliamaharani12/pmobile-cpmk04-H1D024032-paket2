import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'cat_face.dart';
import 'pastel_widgets.dart';

/// Tampilan loading.
class LoadingState extends StatelessWidget {
  final String message;

  const LoadingState({super.key, this.message = 'Sebentar ya, memuat film...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CatBadge(size: 96, mood: CatMood.wink),
          const SizedBox(height: 20),
          const SizedBox(
            width: 140,
            child: LinearProgressIndicator(
              minHeight: 6,
              borderRadius: BorderRadius.all(Radius.circular(6)),
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          Text(message, style: const TextStyle(color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}

/// Kerangka umum untuk tampilan kosong / error yang tetap bisa
/// di-scroll, sehingga pull-to-refresh tetap berfungsi.
class _ScrollableMessage extends StatelessWidget {
  final Widget child;

  const _ScrollableMessage({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tampilan saat data kosong.
class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return _ScrollableMessage(
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CatBadge(size: 104, mood: CatMood.sleepy),
            const SizedBox(height: 18),
            Text(title,
                textAlign: TextAlign.center, style: AppTheme.display(size: 22)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.inkSoft, height: 1.4),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Tampilan error dengan tombol coba lagi.
class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return _ScrollableMessage(
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CatBadge(size: 104, mood: CatMood.sad),
            const SizedBox(height: 18),
            Text('Yah, gagal memuat',
                textAlign: TextAlign.center, style: AppTheme.display(size: 22)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.inkSoft, height: 1.4),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: 'Coba Lagi',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
              height: 50,
            ),
          ],
        ),
      ),
    );
  }
}
