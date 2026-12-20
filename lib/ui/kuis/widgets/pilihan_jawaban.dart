import 'package:flutter/material.dart';

import '../../core/motion.dart';

/// Satu tombol pilihan jawaban dengan animasi warna implisit.
///
/// Setelah pengguna menjawab, [AnimatedContainer] menganimasikan warna latar:
/// hijau untuk jawaban benar, merah untuk pilihan yang salah, dan abu-abu
/// redup untuk pilihan lain.
class PilihanJawaban extends StatelessWidget {
  const PilihanJawaban({
    super.key,
    required this.teks,
    required this.indeks,
    required this.sudahMenjawab,
    required this.dipilih,
    required this.benar,
    this.onTap,
  });

  /// Teks pilihan jawaban.
  final String teks;

  /// Urutan pilihan (0-3), dipakai untuk label A-D dan key animasi.
  final int indeks;

  /// True bila soal sudah dijawab atau waktu sudah habis.
  final bool sudahMenjawab;

  /// True bila pilihan ini yang dipilih pengguna.
  final bool dipilih;

  /// True bila pilihan ini jawaban benar.
  final bool benar;

  /// Dipanggil saat pilihan disentuh sebelum soal dijawab.
  final VoidCallback? onTap;

  static const Color _hijau = Color(0xFF1E9E6A);
  static const Color _merah = Color(0xFFD64545);

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final ColorScheme scheme = tema.colorScheme;
    final Duration durasi = Motion.sesuaikan(context, Motion.cepat);

    final Color latar;
    final Color teksWarna;
    final Color garis;
    if (!sudahMenjawab) {
      latar = scheme.surface;
      teksWarna = scheme.onSurface;
      garis = scheme.outlineVariant;
    } else if (benar) {
      latar = _hijau;
      teksWarna = Colors.white;
      garis = _hijau;
    } else if (dipilih) {
      latar = _merah;
      teksWarna = Colors.white;
      garis = _merah;
    } else {
      latar = scheme.surfaceContainerHighest.withValues(alpha: 0.45);
      teksWarna = scheme.onSurfaceVariant;
      garis = scheme.outlineVariant;
    }

    final IconData? ikon = !sudahMenjawab
        ? null
        : benar
        ? Icons.check_circle_rounded
        : dipilih
        ? Icons.cancel_rounded
        : null;

    return AnimatedContainer(
      key: ValueKey<String>('pilihan-$indeks'),
      duration: durasi,
      curve: Motion.kurva,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: garis, width: 1.5),
        boxShadow: sudahMenjawab && (benar || dipilih)
            ? <BoxShadow>[
                BoxShadow(
                  color: latar.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : const <BoxShadow>[],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: sudahMenjawab ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: durasi,
                  curve: Motion.kurva,
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: sudahMenjawab
                        ? Colors.white.withValues(alpha: 0.22)
                        : scheme.primaryContainer,
                  ),
                  child: Text(
                    String.fromCharCode(65 + indeks),
                    style: tema.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: sudahMenjawab
                          ? teksWarna
                          : scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: durasi,
                    curve: Motion.kurva,
                    style: tema.textTheme.bodyMedium!.copyWith(
                      color: teksWarna,
                      fontWeight: sudahMenjawab
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                    child: Text(teks),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedSwitcher(
                  duration: durasi,
                  transitionBuilder: (Widget child, Animation<double> animasi) {
                    return ScaleTransition(scale: animasi, child: child);
                  },
                  child: ikon == null
                      ? const SizedBox.shrink(
                          key: ValueKey<String>('tanpa-ikon'),
                        )
                      : Icon(
                          ikon,
                          key: ValueKey<IconData>(ikon),
                          color: teksWarna,
                          size: 22,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
