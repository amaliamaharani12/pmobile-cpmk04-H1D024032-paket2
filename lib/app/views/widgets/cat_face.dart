import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Ekspresi kucing.
enum CatMood { happy, wink, sleepy, sad }

/// Ikon kucing lucu yang digambar dengan CustomPainter (tanpa aset gambar).
class CatFace extends StatelessWidget {
  final double size;
  final CatMood mood;
  final Color furColor;
  final Color earColor;

  const CatFace({
    super.key,
    this.size = 64,
    this.mood = CatMood.happy,
    this.furColor = Colors.white,
    this.earColor = AppColors.pink,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _CatPainter(mood: mood, fur: furColor, ear: earColor),
      ),
    );
  }
}

/// Kucing di dalam lingkaran gradasi, dipakai sebagai logo / avatar.
class CatBadge extends StatelessWidget {
  final double size;
  final CatMood mood;

  const CatBadge({super.key, this.size = 56, this.mood = CatMood.happy});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blueSoft, AppColors.purpleSoft, AppColors.pinkSoft],
        ),
        border: Border.all(color: Colors.white, width: size * 0.05),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.30),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: CatFace(size: size * 0.74, mood: mood),
    );
  }
}

class _CatPainter extends CustomPainter {
  final CatMood mood;
  final Color fur;
  final Color ear;

  _CatPainter({required this.mood, required this.fur, required this.ear});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset p(double x, double y) => Offset(x * s, y * s);

    final outline = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.035
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final furPaint = Paint()..color = fur;
    final earPaint = Paint()..color = ear;
    final inkFill = Paint()..color = AppColors.ink;

    // ---------------------------------------------------------- telinga
    Path ear0(Offset a, Offset b, Offset c) => Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();

    final leftEar = ear0(p(0.15, 0.48), p(0.21, 0.10), p(0.47, 0.30));
    final rightEar = ear0(p(0.85, 0.48), p(0.79, 0.10), p(0.53, 0.30));
    for (final e in [leftEar, rightEar]) {
      canvas.drawPath(e, furPaint);
      canvas.drawPath(e, outline);
    }
    canvas.drawPath(
        ear0(p(0.23, 0.38), p(0.245, 0.19), p(0.39, 0.31)), earPaint);
    canvas.drawPath(
        ear0(p(0.77, 0.38), p(0.755, 0.19), p(0.61, 0.31)), earPaint);

    // ------------------------------------------------------------ kepala
    final head = Rect.fromCenter(
        center: p(0.5, 0.60), width: s * 0.80, height: s * 0.62);
    canvas.drawOval(head, furPaint);
    canvas.drawOval(head, outline);

    // -------------------------------------------------------------- pipi
    final blush = Paint()..color = AppColors.pink.withValues(alpha: 0.55);
    canvas.drawOval(
        Rect.fromCenter(center: p(0.26, 0.69), width: s * 0.13, height: s * 0.08),
        blush);
    canvas.drawOval(
        Rect.fromCenter(center: p(0.74, 0.69), width: s * 0.13, height: s * 0.08),
        blush);

    // -------------------------------------------------------------- mata
    void openEye(Offset c) {
      canvas.drawOval(
          Rect.fromCenter(center: c, width: s * 0.085, height: s * 0.11),
          inkFill);
      canvas.drawCircle(c.translate(-s * 0.013, -s * 0.022), s * 0.017,
          Paint()..color = Colors.white);
    }

    void happyEye(Offset c) {
      // lengkung seperti huruf n
      final r = Rect.fromCenter(center: c, width: s * 0.11, height: s * 0.09);
      canvas.drawArc(r, math.pi, math.pi, false, outline);
    }

    void sleepyEye(Offset c) {
      // lengkung seperti huruf u (mata terpejam)
      final r = Rect.fromCenter(
          center: c.translate(0, -s * 0.02), width: s * 0.11, height: s * 0.08);
      canvas.drawArc(r, 0, math.pi, false, outline);
    }

    final le = p(0.355, 0.57);
    final re = p(0.645, 0.57);
    switch (mood) {
      case CatMood.happy:
        openEye(le);
        openEye(re);
        break;
      case CatMood.wink:
        openEye(le);
        happyEye(re);
        break;
      case CatMood.sleepy:
        sleepyEye(le);
        sleepyEye(re);
        break;
      case CatMood.sad:
        openEye(le);
        openEye(re);
        // alis sedih
        canvas.drawLine(p(0.29, 0.47), p(0.39, 0.44), outline);
        canvas.drawLine(p(0.71, 0.47), p(0.61, 0.44), outline);
        // air mata kecil
        final tear = Paint()..color = AppColors.blue;
        canvas.drawOval(
            Rect.fromCenter(
                center: p(0.31, 0.67), width: s * 0.045, height: s * 0.07),
            tear);
        break;
    }

    // -------------------------------------------------------------- hidung
    final nose = Path()
      ..moveTo(p(0.465, 0.645).dx, p(0.465, 0.645).dy)
      ..lineTo(p(0.535, 0.645).dx, p(0.535, 0.645).dy)
      ..lineTo(p(0.5, 0.685).dx, p(0.5, 0.685).dy)
      ..close();
    canvas.drawPath(nose, Paint()..color = AppColors.danger);

    // -------------------------------------------------------------- mulut
    final thin = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.028
      ..strokeCap = StrokeCap.round;
    if (mood == CatMood.sad) {
      final r = Rect.fromCenter(
          center: p(0.5, 0.76), width: s * 0.12, height: s * 0.07);
      canvas.drawArc(r, math.pi, math.pi, false, thin);
    } else {
      // bentuk "w"
      final l = Rect.fromCenter(
          center: p(0.462, 0.69), width: s * 0.076, height: s * 0.07);
      final r = Rect.fromCenter(
          center: p(0.538, 0.69), width: s * 0.076, height: s * 0.07);
      canvas.drawArc(l, 0, math.pi, false, thin);
      canvas.drawArc(r, 0, math.pi, false, thin);
    }

    // -------------------------------------------------------------- kumis
    final whisker = Paint()
      ..color = AppColors.ink.withValues(alpha: 0.55)
      ..strokeWidth = s * 0.02
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(0.20, 0.64), p(0.03, 0.60), whisker);
    canvas.drawLine(p(0.20, 0.69), p(0.03, 0.71), whisker);
    canvas.drawLine(p(0.80, 0.64), p(0.97, 0.60), whisker);
    canvas.drawLine(p(0.80, 0.69), p(0.97, 0.71), whisker);
  }

  @override
  bool shouldRepaint(covariant _CatPainter old) =>
      old.mood != mood || old.fur != fur || old.ear != ear;
}
