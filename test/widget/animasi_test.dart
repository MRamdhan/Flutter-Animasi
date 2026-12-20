import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kuis/data/repositories/soal_repository.dart';
import 'package:nusa_kuis/domain/models/soal.dart';
import 'package:nusa_kuis/ui/core/motion.dart';
import 'package:nusa_kuis/ui/hasil/hasil_screen.dart';
import 'package:nusa_kuis/ui/kuis/kuis_screen.dart';

const KategoriKuis _kategoriUji = KategoriKuis(
  nama: 'Uji',
  deskripsi: 'Kategori untuk pengujian.',
  ikon: Icons.school_rounded,
  warna: Color(0xFF0E7C5A),
);

const List<Soal> _soalUji = <Soal>[
  Soal(
    id: 'uji-1',
    kategori: 'Uji',
    pertanyaan: 'Ibu kota Provinsi Jawa Barat adalah ...',
    pilihan: <String>['Bandung', 'Sukabumi', 'Bogor', 'Bekasi'],
    jawabanBenar: 'Bandung',
  ),
  Soal(
    id: 'uji-2',
    kategori: 'Uji',
    pertanyaan: 'Kota tempat kampus Nusa Putra berada adalah ...',
    pilihan: <String>['Sukabumi', 'Bandung', 'Bogor', 'Cirebon'],
    jawabanBenar: 'Sukabumi',
  ),
];

const Color _hijau = Color(0xFF1E9E6A);
const Color _merah = Color(0xFFD64545);

Widget _bungkus(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0E7C5A)),
    ),
    home: child,
  );
}

Future<void> _aturLayarPonsel(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Membaca warna yang SEDANG ditampilkan [AnimatedContainer] pilihan ke-[indeks].
///
/// `tester.widget<AnimatedContainer>()` hanya memberi nilai target, jadi warna
/// diambil dari [RenderDecoratedBox] hasil animasi di bawahnya.
Color _warnaSaatIni(WidgetTester tester, int indeks) {
  final Finder kotak = find.descendant(
    of: find.byKey(ValueKey<String>('pilihan-$indeks')),
    matching: find.byType(DecoratedBox),
  );
  final RenderDecoratedBox render = tester.renderObject<RenderDecoratedBox>(
    kotak.first,
  );
  return (render.decoration as BoxDecoration).color!;
}

double _nilaiBarWaktu(WidgetTester tester) {
  final LinearProgressIndicator bar = tester.widget<LinearProgressIndicator>(
    find.byKey(const Key('bar-waktu')),
  );
  return bar.value!;
}

void main() {
  testWidgets(
    'warna pilihan berubah hijau bertahap di tengah animasi saat jawaban benar',
    (WidgetTester tester) async {
      await _aturLayarPonsel(tester);
      await tester.pumpWidget(
        _bungkus(KuisScreen(kategori: _kategoriUji, soal: _soalUji)),
      );
      await tester.pump();

      final Color warnaAwal = _warnaSaatIni(tester, 0);

      await tester.tap(find.text('Bandung'));
      await tester.pump();

      // Baru berjalan setengah durasi: warna sudah berubah, tetapi belum hijau penuh.
      await tester.pump(const Duration(milliseconds: 120));
      final Color warnaTengah = _warnaSaatIni(tester, 0);
      expect(warnaTengah, isNot(warnaAwal));
      expect(warnaTengah, isNot(_hijau));

      // Setelah sisa durasi, warna tiba di hijau.
      await tester.pump(const Duration(milliseconds: 120));
      expect(_warnaSaatIni(tester, 0), _hijau);

      // Selesaikan jeda umpan balik agar tidak ada timer yang menggantung.
      await tester.pump(Motion.jedaUmpanBalik);
      await tester.pump();
    },
  );

  testWidgets(
    'pilihan salah menjadi merah dan jawaban benar tetap ditandai hijau',
    (WidgetTester tester) async {
      await _aturLayarPonsel(tester);
      await tester.pumpWidget(
        _bungkus(KuisScreen(kategori: _kategoriUji, soal: _soalUji)),
      );
      await tester.pump();

      final Color warnaAwal = _warnaSaatIni(tester, 1);

      await tester.tap(find.text('Sukabumi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      // Di tengah animasi: pilihan salah belum mencapai merah.
      final Color salahTengah = _warnaSaatIni(tester, 1);
      expect(salahTengah, isNot(warnaAwal));
      expect(salahTengah, isNot(_merah));

      await tester.pump(const Duration(milliseconds: 120));
      expect(_warnaSaatIni(tester, 1), _merah);
      // Jawaban benar tetap diperlihatkan dengan warna hijau.
      expect(_warnaSaatIni(tester, 0), _hijau);
      // Skor tidak bertambah karena jawaban salah.
      expect(find.text('50'), findsNothing);

      await tester.pump(Motion.jedaUmpanBalik);
      await tester.pump();
    },
  );

  testWidgets(
    'skor berganti lewat AnimatedSwitcher dan kedua angka terlihat di tengah transisi',
    (WidgetTester tester) async {
      await _aturLayarPonsel(tester);
      await tester.pumpWidget(
        _bungkus(KuisScreen(kategori: _kategoriUji, soal: _soalUji)),
      );
      await tester.pump();

      expect(find.text('0'), findsOneWidget);

      await tester.tap(find.text('Bandung'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Di tengah animasi: angka lama (0) dan angka baru (50) sama-sama ada.
      expect(find.text('0'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);

      await tester.pump(Motion.sedang);
      // Setelah transisi selesai hanya angka baru yang tersisa.
      expect(find.text('0'), findsNothing);
      expect(find.text('50'), findsOneWidget);

      await tester.pump(Motion.jedaUmpanBalik);
      await tester.pump();
    },
  );

  testWidgets(
    'bar waktu 15 detik menyusut di tengah animasi lalu berhenti saat menjawab',
    (WidgetTester tester) async {
      await _aturLayarPonsel(tester);
      await tester.pumpWidget(
        _bungkus(KuisScreen(kategori: _kategoriUji, soal: _soalUji)),
      );
      await tester.pump();

      expect(_nilaiBarWaktu(tester), 1.0);

      // 3 detik berlalu dari 15 detik: sisa waktu 80%.
      await tester.pump(const Duration(seconds: 3));
      expect(_nilaiBarWaktu(tester), closeTo(0.8, 0.01));

      // Tepat di tengah durasi (7,5 detik): sisa waktu 50%.
      await tester.pump(const Duration(milliseconds: 4500));
      expect(_nilaiBarWaktu(tester), closeTo(0.5, 0.01));
      expect(find.text('8 detik'), findsOneWidget);

      // Pengguna menjawab: controller.stop() membekukan bar.
      await tester.tap(find.text('Sukabumi'));
      await tester.pump();
      final double nilaiBeku = _nilaiBarWaktu(tester);
      expect(nilaiBeku, closeTo(0.5, 0.01));

      await tester.pump(const Duration(milliseconds: 900));
      expect(_nilaiBarWaktu(tester), nilaiBeku);

      // Lewati jeda umpan balik agar soal berikutnya tampil dan bar mulai lagi.
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      expect(_nilaiBarWaktu(tester), 1.0);
      expect(find.text('Soal 2 dari 2'), findsOneWidget);
    },
  );

  testWidgets('waktu habis memunculkan jawaban benar tanpa menambah skor', (
    WidgetTester tester,
  ) async {
    await _aturLayarPonsel(tester);
    await tester.pumpWidget(
      _bungkus(KuisScreen(kategori: _kategoriUji, soal: _soalUji)),
    );
    await tester.pump();

    // Ticker butuh sedikit lebih dari 15 detik untuk menandai animasi selesai.
    await tester.pump(const Duration(seconds: 15, milliseconds: 16));
    await tester.pump();

    expect(find.textContaining('Waktu habis!'), findsOneWidget);

    // Warna pilihan benar dianimasikan ke hijau setelah waktu habis.
    await tester.pump(Motion.cepat);
    expect(_warnaSaatIni(tester, 0), _hijau);

    await tester.pump(Motion.jedaUmpanBalik);
    await tester.pump();
    expect(find.text('Soal 2 dari 2'), findsOneWidget);
  });

  testWidgets('skor akhir menghitung naik dari 0 lewat TweenAnimationBuilder', (
    WidgetTester tester,
  ) async {
    await _aturLayarPonsel(tester);
    await tester.pumpWidget(
      _bungkus(
        HasilScreen(
          kategori: _kategoriUji,
          soal: _soalUji,
          skor: 75,
          skorMaksimal: 100,
          jumlahBenar: 3,
        ),
      ),
    );
    await tester.pump();

    int skorTampil() {
      final Text teks = tester.widget<Text>(
        find.byKey(const Key('skor-akhir')),
      );
      return int.parse(teks.data!);
    }

    expect(skorTampil(), 0);

    // Di tengah animasi (300 ms dari 1200 ms) angka sudah naik, belum final.
    await tester.pump(const Duration(milliseconds: 300));
    final int skorTengah = skorTampil();
    expect(skorTengah, greaterThan(0));
    expect(skorTengah, lessThan(75));

    // Sisa durasi: angka berhenti di skor akhir.
    await tester.pump(const Duration(milliseconds: 900));
    expect(skorTampil(), 75);
  });

  testWidgets(
    'durasi menjadi nol saat MediaQuery.disableAnimationsOf bernilai true',
    (WidgetTester tester) async {
      await _aturLayarPonsel(tester);

      late Duration durasiCepat;
      late Duration durasiSedang;
      late Duration durasiBar;

      await tester.pumpWidget(
        _bungkus(
          Builder(
            builder: (BuildContext context) {
              final MediaQueryData data = MediaQuery.of(context)
                  .copyWith(disableAnimations: true);
              return MediaQuery(
                data: data,
                child: Builder(
                  builder: (BuildContext context) {
                    durasiCepat = Motion.sesuaikan(context, Motion.cepat);
                    durasiSedang = Motion.sesuaikan(context, Motion.sedang);
                    durasiBar = Motion.durasiBarWaktu(context);
                    return const SizedBox.shrink();
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(durasiCepat, Duration.zero);
      expect(durasiSedang, Duration.zero);
      expect(durasiBar, Duration.zero);
    },
  );

  testWidgets(
    'dengan animasi dimatikan, warna dan skor berubah seketika tanpa menunggu',
    (WidgetTester tester) async {
      await _aturLayarPonsel(tester);
      await tester.pumpWidget(
        _bungkus(
          Builder(
            builder: (BuildContext context) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: KuisScreen(kategori: _kategoriUji, soal: _soalUji),
              );
            },
          ),
        ),
      );
      await tester.pump();

      // Bar langsung penuh (statis) karena controller tidak dianimasikan.
      expect(_nilaiBarWaktu(tester), 1.0);

      await tester.tap(find.text('Bandung'));
      await tester.pump();
      await tester.pump();

      expect(_warnaSaatIni(tester, 0), _hijau);
      expect(find.text('50'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    },
  );
}
