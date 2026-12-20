import 'package:flutter/material.dart';

import '../../data/repositories/soal_repository.dart';
import '../kuis/kuis_screen.dart';

/// Halaman awal: daftar kategori kuis dengan ikon yang dibungkus [Hero].
class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key});

  static const SoalRepository _repository = SoalRepository();

  void _bukaKuis(BuildContext context, KategoriKuis kategori) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KuisScreen(
          kategori: kategori,
          soal: _repository.soalUntuk(kategori.nama),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final ColorScheme scheme = tema.colorScheme;
    final int totalSoal = SoalRepository.kategori.fold<int>(
      0,
      (int jumlah, KategoriKuis k) => jumlah + _repository.jumlahSoal(k.nama),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'NusaKuis',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Kuis Pengetahuan Kampus Nusa Putra',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[scheme.primary, const Color(0xFF14A37A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    right: -10,
                    bottom: -18,
                    child: Icon(
                      Icons.emoji_events_rounded,
                      size: 110,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${SoalRepository.kategori.length} kategori • '
                          '$totalSoal soal',
                          style: tema.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Seberapa kenal kamu\ndengan Nusa Putra?',
                        style: tema.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Jawab dalam 15 detik tiap soal dan kumpulkan skor '
                        'sebanyak mungkin.',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Pilih kategori',
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Setiap kategori punya soal dan ikonnya sendiri.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            ...SoalRepository.kategori.map((KategoriKuis kategori) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _KartuKategori(
                  key: ValueKey<String>('kategori-${kategori.nama}'),
                  kategori: kategori,
                  jumlahSoal: _repository.jumlahSoal(kategori.nama),
                  onTap: () => _bukaKuis(context, kategori),
                ),
              );
            }),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  Icons.touch_app_outlined,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Ketuk kartu untuk mulai bermain',
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuKategori extends StatelessWidget {
  const _KartuKategori({
    super.key,
    required this.kategori,
    required this.jumlahSoal,
    required this.onTap,
  });

  final KategoriKuis kategori;
  final int jumlahSoal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final ColorScheme scheme = tema.colorScheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: <Widget>[
              Hero(
                tag: kategori.heroTag,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: kategori.warna,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: kategori.warna.withValues(alpha: 0.3),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(kategori.ikon, color: Colors.white, size: 28),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      kategori.nama,
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      kategori.deskripsi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.quiz_outlined,
                          size: 14,
                          color: kategori.warna,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$jumlahSoal soal',
                          style: tema.textTheme.labelSmall?.copyWith(
                            color: kategori.warna,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
