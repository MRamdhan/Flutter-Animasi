import 'package:flutter/material.dart';

import '../../core/motion.dart';

/// Bar waktu yang menyusut selama 15 detik.
///
/// Widget ini hanya menampilkan nilai [animasi]; controller-nya dimiliki dan
/// dijalankan oleh `KuisScreen` (satu controller untuk satu soal).
class BarWaktu extends StatelessWidget {
  const BarWaktu({super.key, required this.animasi, required this.durasiTotal});

  /// Nilai 0.0 (waktu penuh) sampai 1.0 (waktu habis).
  final Animation<double> animasi;

  /// Lama total satu soal, dipakai untuk menghitung sisa detik.
  final Duration durasiTotal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warnaAwal = Motion.sesuaikan(context, Motion.cepat);

    return AnimatedBuilder(
      animation: animasi,
      builder: (context, _) {
        // Sisa waktu: 1.0 di awal, 0.0 saat controller selesai.
        final sisa = (1.0 - animasi.value).clamp(0.0, 1.0);
        final sisaDetik = (durasiTotal.inMilliseconds * sisa / 1000).ceil();
        final warnaTarget = sisa > 0.5
            ? const Color(0xFF1E9E6A)
            : sisa > 0.25
            ? const Color(0xFFE0A100)
            : const Color(0xFFD64545);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.timer_outlined,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Sisa waktu',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const Spacer(),
                Text(
                  '$sisaDetik detik',
                  key: const Key('sisa-detik'),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: warnaTarget,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: warnaTarget),
                duration: warnaAwal,
                curve: Motion.kurva,
                builder: (context, warna, _) {
                  return LinearProgressIndicator(
                    key: const Key('bar-waktu'),
                    value: sisa,
                    minHeight: 12,
                    backgroundColor: scheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      warna ?? warnaTarget,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
