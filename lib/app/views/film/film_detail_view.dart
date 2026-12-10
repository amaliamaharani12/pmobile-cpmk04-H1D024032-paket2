import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/film_detail_controller.dart';
import '../../models/film.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../widgets/cat_face.dart';
import '../widgets/dialogs.dart';
import '../widgets/film_widgets.dart';
import '../widgets/pastel_widgets.dart';
import '../widgets/state_views.dart';

/// Halaman detail film: poster penuh, genre, tahun, status, rating bintang,
/// serta tombol Ubah dan Hapus.
class FilmDetailView extends GetView<FilmDetailController> {
  const FilmDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.close();
      },
      child: Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: Obx(() {
              final film = controller.film.value;
              if (controller.isLoading.value && film == null) {
                return const LoadingState();
              }
              if (controller.errorMessage.value != null && film == null) {
                return Column(
                  children: [
                    _topBar(null),
                    Expanded(
                      child: ErrorState(
                        message: controller.errorMessage.value!,
                        onRetry: controller.reload,
                      ),
                    ),
                  ],
                );
              }
              if (film == null) {
                return Column(
                  children: [
                    _topBar(null),
                    const Expanded(
                      child: EmptyState(
                        title: 'Film tidak ditemukan',
                        message: 'Data film mungkin sudah dihapus.',
                      ),
                    ),
                  ],
                );
              }
              return _content(context, film);
            }),
          ),
        ),
      ),
    );
  }

  Widget _topBar(Film? film) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Kembali',
            onPressed: controller.close,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Detail Film',
              style: AppTheme.display(size: 22),
            ),
          ),
          if (film != null) ...[
            GlassIconButton(
              icon: Icons.edit_rounded,
              tooltip: 'Ubah film',
              onPressed: controller.openEdit,
            ),
            const SizedBox(width: 8),
            Obx(
              () => GlassIconButton(
                icon: Icons.delete_rounded,
                tooltip: 'Hapus film',
                color: AppColors.danger,
                onPressed: controller.isDeleting.value
                    ? null
                    : () async {
                        if (await showDeleteConfirmDialog(film.judul)) {
                          controller.delete();
                        }
                      },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _content(BuildContext context, Film film) {
    return Column(
      children: [
        _topBar(film),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => controller.reload(silent: false),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Poster card
                      Center(
                        child: Container(
                          width: 230,
                          height: 330,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.purple.withValues(alpha: 0.24),
                                blurRadius: 28,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Hero(
                              tag: 'poster-${film.id}',
                              child: PosterImage(film: film, catSize: 84),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      // Info card
                      GlassCard(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    film.judul,
                                    style: AppTheme.display(size: 26),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CatFace(
                                  size: 40,
                                  mood: film.sudahDitonton
                                      ? CatMood.happy
                                      : CatMood.wink,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                PastelChip(
                                  label: film.genre,
                                  icon: Icons.category_rounded,
                                  color: AppColors.blueSoft,
                                ),
                                PastelChip(
                                  label: '${film.tahun}',
                                  icon: Icons.calendar_month_rounded,
                                  color: AppColors.purpleSoft,
                                ),
                                PastelChip(
                                  label: film.sudahDitonton
                                      ? 'Sudah Ditonton'
                                      : 'Watchlist',
                                  icon: film.sudahDitonton
                                      ? Icons.check_circle_rounded
                                      : Icons.bookmark_rounded,
                                  color: film.sudahDitonton
                                      ? AppColors.mint
                                      : AppColors.pinkSoft,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const Divider(height: 1, color: Colors.white),
                            const SizedBox(height: 18),
                            const Text(
                              'Rating Kamu',
                              style: TextStyle(
                                color: AppColors.inkSoft,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (film.sudahDitonton && film.rating != null)
                              Row(
                                children: [
                                  StarRating(value: film.rating, size: 30),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${film.rating} / 5',
                                    style: AppTheme.display(size: 18),
                                  ),
                                ],
                              )
                            else
                              const Text(
                                'Belum diberi rating (masih di watchlist).',
                                style: TextStyle(
                                  color: AppColors.inkSoft,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: GradientButton(
                              label: 'Ubah Film',
                              icon: Icons.edit_rounded,
                              onPressed: controller.openEdit,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Obx(
                            () => OutlinedButton.icon(
                              onPressed: controller.isDeleting.value
                                  ? null
                                  : () async {
                                      if (await showDeleteConfirmDialog(
                                          film.judul)) {
                                        controller.delete();
                                      }
                                    },
                              icon: controller.isDeleting.value
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Icon(Icons.delete_rounded),
                              label: const Text('Hapus'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.7),
                                side: const BorderSide(color: AppColors.pink),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
