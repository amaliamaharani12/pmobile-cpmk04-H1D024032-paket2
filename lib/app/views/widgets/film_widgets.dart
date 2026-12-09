import 'package:flutter/material.dart';

import '../../models/film.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import 'cat_face.dart';

/// Poster film dari URL Supabase Storage, dengan placeholder lucu
/// bila poster kosong / gagal dimuat.
class PosterImage extends StatelessWidget {
  final Film film;
  final BoxFit fit;
  final double catSize;

  const PosterImage({
    super.key,
    required this.film,
    this.fit = BoxFit.cover,
    this.catSize = 64,
  });

  @override
  Widget build(BuildContext context) {
    if (!film.hasPoster) return _placeholder();
    return Image.network(
      film.posterUrl!,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Stack(
          fit: StackFit.expand,
          children: [
            _placeholder(showTitle: false),
            const Center(
              child: SizedBox.square(
                dimension: 26,
                child: CircularProgressIndicator(strokeWidth: 2.6),
              ),
            ),
          ],
        );
      },
      errorBuilder: (context, error, stack) => _placeholder(),
    );
  }

  Widget _placeholder({bool showTitle = true}) {
    final gradients = AppColors.posterGradients;
    final index = (film.judul.hashCode & 0x7fffffff) % gradients.length;
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(gradient: gradients[index]),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              Icons.movie_creation_rounded,
              size: catSize * 1.4,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CatFace(size: catSize, mood: CatMood.wink),
                  if (showTitle) ...[
                    const SizedBox(height: 8),
                    Text(
                      film.judul,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: catSize * 0.24),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bintang rating 1-5. Bila [onChanged] diisi, bintang bisa diketuk.
class StarRating extends StatelessWidget {
  final int? value;
  final double size;
  final ValueChanged<int>? onChanged;
  final bool enabled;

  const StarRating({
    super.key,
    required this.value,
    this.size = 22,
    this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final v = value ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < v;
        final star = Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: !enabled
              ? AppColors.inkSoft.withValues(alpha: 0.35)
              : (filled ? AppColors.star : AppColors.inkSoft.withValues(alpha: 0.6)),
        );
        if (onChanged == null) return star;
        return InkResponse(
          radius: size * 0.8,
          onTap: () => onChanged!(i + 1),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.06),
            child: star,
          ),
        );
      }),
    );
  }
}
