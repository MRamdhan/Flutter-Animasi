import 'package:flutter/material.dart';

import '../../data/repositories/soal_repository.dart';
import '../../domain/models/soal.dart';
import '../core/motion.dart';
import '../kuis/kuis_screen.dart';

/// Halaman hasil: skor akhir menghitung naik dari 0, lalu opsi mengulang.
class HasilScreen extends StatelessWidget {
  const HasilScreen({
    super.key,
    required this.kategori,
    required this.soal,
    required this.skor,
    required this.skorMaksimal,
    required this.jumlahBenar,
  });

  final KategoriKuis kategori;
  final List<Soal> soal;
  final int skor;
  final int skorMaksimal;
  final int jumlahBenar;

  double get _persen => skorMaksimal == 0 ? 0 : skor / skorMaksimal;

  String get _predikat {
    if (_persen >= 0.9) return 'Luar biasa! Kamu sangat mengenal kampus.';
    if (_persen >= 0.7) return 'Hebat! Pengetahuan kampusmu sudah kuat.';
    if (_persen >= 0.4) {
      return 'Cukup baik. Masih ada ruang untuk belajar lagi.';
    }
    return 'Ayo coba lagi dan jelajahi kampus lebih jauh!';
  }

  void _ulangi(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => KuisScreen(kategori: kategori, soal: soal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final ColorScheme scheme = tema.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: const Text('Hasil Kuis'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
            Center(
              child: Hero(
                tag: kategori.heroTag,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: kategori.warna,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: kategori.warna.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(kategori.ikon, color: Colors.white, size: 38),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                'Kuis ${kategori.nama} selesai',
                textAlign: TextAlign.center,
                style: tema.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                _predikat,
                textAlign: TextAlign.center,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: skor.toDouble()),
                duration: Motion.sesuaikan(context, Motion.hitungSkor),
                curve: Motion.kurva,
                builder: (BuildContext context, double nilai, Widget? _) {
                  return Column(
                    children: <Widget>[
                      Text(
                        'Skor akhir',
                        style: tema.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            '${nilai.round()}',
                            key: const Key('skor-akhir'),
                            style: tema.textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            ' / $skorMaksimal',
                            style: tema.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: skorMaksimal == 0
                              ? 0
                              : (nilai / skorMaksimal).clamp(0.0, 1.0),
                          minHeight: 12,
                          backgroundColor: scheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            scheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _Statistik(
                              ikon: Icons.check_circle_outline_rounded,
                              nilai: '$jumlahBenar',
                              label: 'Jawaban benar',
                              warna: const Color(0xFF1E9E6A),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _Statistik(
                              ikon: Icons.quiz_outlined,
                              nilai: '${soal.length}',
                              label: 'Total soal',
                              warna: kategori.warna,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _ulangi(context),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Ulangi Kuis'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                textStyle: tema.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () =>
                  Navigator.of(context).popUntil((Route<void> r) => r.isFirst),
              icon: const Icon(Icons.grid_view_rounded),
              label: const Text('Pilih Kategori Lain'),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Statistik extends StatelessWidget {
  const _Statistik({
    required this.ikon,
    required this.nilai,
    required this.label,
    required this.warna,
  });

  final IconData ikon;
  final String nilai;
  final String label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: <Widget>[
          Icon(ikon, color: warna, size: 22),
          const SizedBox(height: 6),
          Text(
            nilai,
            style: tema.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: warna,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: tema.textTheme.labelSmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
