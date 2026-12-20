import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/repositories/soal_repository.dart';
import '../../domain/models/soal.dart';
import '../core/motion.dart';
import '../hasil/hasil_screen.dart';
import 'kuis_view_model.dart';
import 'widgets/bar_waktu.dart';
import 'widgets/pilihan_jawaban.dart';

/// Halaman utama kuis: satu soal, empat pilihan, skor, dan bar waktu 15 detik.
class KuisScreen extends StatefulWidget {
  const KuisScreen({super.key, required this.kategori, required this.soal});

  final KategoriKuis kategori;
  final List<Soal> soal;

  @override
  State<KuisScreen> createState() => _KuisScreenState();
}

class _KuisScreenState extends State<KuisScreen>
    with SingleTickerProviderStateMixin {
  late final KuisViewModel _viewModel;

  /// Satu controller eksplisit untuk bar waktu 15 detik.
  late final AnimationController _waktu;

  Timer? _timerHabis;
  Timer? _timerLanjut;
  bool _sudahMulai = false;

  bool _dinilai = false;
  bool _benar = false;
  bool _waktuHabis = false;

  @override
  void initState() {
    super.initState();
    _viewModel = KuisViewModel(soal: widget.soal);
    _waktu = AnimationController(vsync: this, duration: Motion.durasiSoal)
      ..addStatusListener(_saatWaktuBerubah);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sudahMulai) return;
    _sudahMulai = true;
    // Durasi baru bisa dibaca setelah context tersedia (MediaQuery).
    _mulaiSoal();
  }

  @override
  void dispose() {
    _timerHabis?.cancel();
    _timerLanjut?.cancel();
    _waktu.removeStatusListener(_saatWaktuBerubah);
    _waktu.dispose();
    super.dispose();
  }

  void _saatWaktuBerubah(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    // Saat animasi dimatikan, durasi controller nol dan waktu dikelola Timer.
    if (_waktu.duration == Duration.zero) return;
    if (_dinilai) return;
    _jawab(null, waktuHabis: true);
  }

  /// Menyalakan bar waktu untuk soal yang baru tampil.
  void _mulaiSoal() {
    _timerHabis?.cancel();
    _timerLanjut?.cancel();

    _waktu.duration = Motion.durasiBarWaktu(context);
    _waktu.value = 0;

    if (_waktu.duration == Duration.zero) {
      // Preferensi "kurangi animasi": bar statis penuh, waktu tetap berjalan.
      _timerHabis = Timer(Motion.durasiSoal, () {
        if (!mounted || _dinilai) return;
        _jawab(null, waktuHabis: true);
      });
    } else {
      _waktu.forward();
    }
  }

  /// Menghentikan bar waktu (dipanggil tepat saat pengguna menjawab).
  void _hentikanWaktu() {
    _timerHabis?.cancel();
    if (_waktu.isAnimating) {
      _waktu.stop();
    }
  }

  void _jawab(String? pilihan, {bool waktuHabis = false}) {
    if (_dinilai) return;

    _hentikanWaktu();
    final bool benar = _viewModel.jawab(pilihan);

    setState(() {
      _dinilai = true;
      _benar = benar;
      _waktuHabis = waktuHabis;
    });

    // Jeda membaca umpan balik, lalu lanjut otomatis.
    _timerLanjut = Timer(Motion.jedaUmpanBalik, () {
      if (mounted) _lanjut();
    });
  }

  void _lanjut() {
    if (!mounted || !_dinilai) return;

    final bool adaSoalBerikutnya = _viewModel.lanjut();
    if (!adaSoalBerikutnya) {
      _bukaHasil();
      return;
    }

    setState(() {
      _dinilai = false;
      _benar = false;
      _waktuHabis = false;
    });
    _mulaiSoal();
  }

  void _bukaHasil() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HasilScreen(
          kategori: widget.kategori,
          soal: widget.soal,
          skor: _viewModel.skor,
          skorMaksimal: _viewModel.skorMaksimal,
          jumlahBenar: _viewModel.jumlahBenar,
        ),
      ),
    );
  }

  String get _pesanUmpanBalik {
    if (_waktuHabis) {
      return 'Waktu habis! Jawaban: ${_viewModel.soalAktif.jawabanBenar}';
    }
    if (_benar) {
      return 'Tepat sekali!';
    }
    return 'Belum tepat. Jawaban: ${_viewModel.soalAktif.jawabanBenar}';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final ColorScheme scheme = tema.colorScheme;
    final Soal soal = _viewModel.soalAktif;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Row(
          children: <Widget>[
            Hero(
              tag: widget.kategori.heroTag,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: widget.kategori.warna,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.kategori.ikon,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  widget.kategori.nama,
                  style: tema.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'NusaKuis',
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.stars_rounded,
                    size: 16,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  AnimatedSwitcher(
                    duration: Motion.sesuaikan(context, Motion.sedang),
                    transitionBuilder:
                        (Widget child, Animation<double> animasi) {
                          return FadeTransition(
                            opacity: animasi,
                            child: ScaleTransition(
                              scale: CurvedAnimation(
                                parent: animasi,
                                curve: Motion.kurvaPegas,
                              ),
                              child: child,
                            ),
                          );
                        },
                    child: Text(
                      '${_viewModel.skor}',
                      key: ValueKey<int>(_viewModel.skor),
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Column(
            children: <Widget>[
              BarWaktu(animasi: _waktu, durasiTotal: Motion.durasiSoal),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Soal ${_viewModel.nomor} dari ${_viewModel.jumlahSoal}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_viewModel.poinPerSoal} poin / soal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: tema.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 4),
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: widget.kategori.warna.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              widget.kategori.nama,
                              style: tema.textTheme.labelMedium?.copyWith(
                                color: widget.kategori.warna,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            soal.pertanyaan,
                            style: tema.textTheme.titleMedium?.copyWith(
                              height: 1.45,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...List<Widget>.generate(soal.pilihan.length, (int i) {
                      final String pilihan = soal.pilihan[i];
                      return PilihanJawaban(
                        teks: pilihan,
                        indeks: i,
                        sudahMenjawab: _dinilai,
                        dipilih: _viewModel.pilihanTerpilih == pilihan,
                        benar: _dinilai && soal.apakahBenar(pilihan),
                        onTap: () => _jawab(pilihan),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 68,
                child: AnimatedSwitcher(
                  duration: Motion.sesuaikan(context, Motion.sedang),
                  transitionBuilder: (Widget child, Animation<double> animasi) {
                    return FadeTransition(
                      opacity: animasi,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.15),
                          end: Offset.zero,
                        ).animate(animasi),
                        child: child,
                      ),
                    );
                  },
                  child: _dinilai
                      ? Container(
                          key: ValueKey<String>('umpan-${_viewModel.nomor}'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (_benar
                                        ? const Color(0xFF1E9E6A)
                                        : const Color(0xFFD64545))
                                    .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  (_benar
                                          ? const Color(0xFF1E9E6A)
                                          : const Color(0xFFD64545))
                                      .withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                _benar
                                    ? Icons.check_circle_rounded
                                    : Icons.info_rounded,
                                color: _benar
                                    ? const Color(0xFF1E9E6A)
                                    : const Color(0xFFD64545),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _pesanUmpanBalik,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: tema.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: _benar
                                        ? const Color(0xFF116B48)
                                        : const Color(0xFF8E2A2A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(
                          key: ValueKey<String>('umpan-kosong'),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
