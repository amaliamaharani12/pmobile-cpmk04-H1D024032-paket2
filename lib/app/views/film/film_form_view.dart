import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/film_form_controller.dart';
import '../../models/film.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_feedback.dart';
import '../../utils/validators.dart';
import '../widgets/cat_face.dart';
import '../widgets/film_widgets.dart';
import '../widgets/pastel_widgets.dart';

/// Halaman form tambah / ubah film.
class FilmFormView extends GetView<FilmFormController> {
  const FilmFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _topBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _PosterPickerCard(controller: controller),
                            const SizedBox(height: 18),
                            GlassCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextFormField(
                                    controller: controller.judulC,
                                    textInputAction: TextInputAction.next,
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    validator: Validators.judul,
                                    decoration: const InputDecoration(
                                      labelText: 'Judul Film',
                                      hintText: 'Contoh: Spirited Away',
                                      prefixIcon: Icon(Icons.movie_rounded),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Obx(
                                    () => DropdownButtonFormField<String>(
                                      initialValue: controller.genre.value,
                                      autovalidateMode:
                                          AutovalidateMode.onUserInteraction,
                                      validator: Validators.genre,
                                      decoration: const InputDecoration(
                                        labelText: 'Genre',
                                        prefixIcon:
                                            Icon(Icons.category_rounded),
                                      ),
                                      items: Film.genres
                                          .map((g) => DropdownMenuItem(
                                                value: g,
                                                child: Text(g),
                                              ))
                                          .toList(),
                                      onChanged: controller.setGenre,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: controller.tahunC,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    validator: Validators.tahun,
                                    decoration: InputDecoration(
                                      labelText: 'Tahun Rilis',
                                      hintText:
                                          '1900 - ${DateTime.now().year + 1}',
                                      prefixIcon: const Icon(
                                          Icons.calendar_month_rounded),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  _StatusAndRating(controller: controller),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            Obx(
                              () => GradientButton(
                                label: controller.isEdit
                                    ? 'Simpan Perubahan'
                                    : 'Tambah ke Koleksi',
                                icon: Icons.save_rounded,
                                loading: controller.isSaving.value,
                                onPressed: controller.save,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Kembali',
            onPressed: () => AppFeedback.back(false),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              controller.isEdit ? 'Ubah Film' : 'Tambah Film',
              style: AppTheme.display(size: 22),
            ),
          ),
          const CatFace(size: 38, mood: CatMood.wink),
        ],
      ),
    );
  }
}

class _PosterPickerCard extends StatelessWidget {
  final FilmFormController controller;

  const _PosterPickerCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        final newPoster = controller.newPoster.value;
        final existingUrl = controller.existingPosterUrl;
        final hasAnyPoster =
            newPoster != null || (existingUrl != null && existingUrl.isNotEmpty);

        return Row(
          children: [
            Container(
              width: 96,
              height: 136,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: AppColors.posterGradients.first,
                border: Border.all(color: Colors.white, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: newPoster != null
                  ? Image.memory(newPoster.bytes, fit: BoxFit.cover)
                  : (existingUrl != null && existingUrl.isNotEmpty)
                      ? Image.network(
                          existingUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: CatFace(size: 52, mood: CatMood.sad),
                          ),
                        )
                      : const Center(
                          child: CatFace(size: 54, mood: CatMood.wink),
                        ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Poster Film', style: AppTheme.display(size: 18)),
                  const SizedBox(height: 4),
                  const Text(
                    'Opsional, maks. 2 MB (JPG/PNG/WEBP).',
                    style: TextStyle(color: AppColors.inkSoft, fontSize: 12.5),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: controller.pickPoster,
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: Text(hasAnyPoster ? 'Ganti' : 'Pilih Galeri'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF8F76E8),
                          shape: const StadiumBorder(),
                        ),
                      ),
                      if (hasAnyPoster)
                        OutlinedButton.icon(
                          onPressed: controller.clearPoster,
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('Hapus'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            side: const BorderSide(color: AppColors.pink),
                            shape: const StadiumBorder(),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _StatusAndRating extends StatelessWidget {
  final FilmFormController controller;

  const _StatusAndRating({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final watched = controller.sudahDitonton.value;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  watched
                      ? Icons.check_circle_rounded
                      : Icons.bookmark_rounded,
                  color: watched ? const Color(0xFF53B890) : AppColors.pink,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sudah ditonton',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        watched
                            ? 'Beri rating 1 sampai 5 bintang di bawah.'
                            : 'Film masuk daftar Watchlist.',
                        style: const TextStyle(
                          color: AppColors.inkSoft,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: watched,
                  onChanged: controller.setSudahDitonton,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.purpleSoft),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Rating:',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(width: 10),
                StarRating(
                  value: controller.rating.value,
                  size: 30,
                  enabled: watched,
                  onChanged: controller.setRating,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
