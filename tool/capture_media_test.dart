// Alat bantu pengumpulan media (bukan bagian dari `flutter test` biasa).
//
// Jalankan dengan:
//   flutter test tool/capture_media_test.dart
//
// Skrip ini merender aplikasi NusaKuis di dalam widget test memakai font asli
// (Roboto + MaterialIcons dari SDK Flutter), lalu menyimpan:
//   - docs/screenshots/kategori.png
//   - docs/screenshots/kuis.png
//   - docs/screenshots/kuis-jawaban.png
//   - docs/screenshots/hasil.png
//   - docs/media/nusakuis-animasi.gif
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nusa_kuis/main.dart';

final GlobalKey _batas = GlobalKey();

String _cariSdkFlutter() {
  final String? env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;

  // Telusuri ke atas dari executable flutter_tester.
  Directory dir = File(Platform.resolvedExecutable).parent;
  for (int i = 0; i < 8; i++) {
    final Directory kandidat = Directory(
      '${dir.path}/bin/cache/artifacts/material_fonts',
    );
    if (kandidat.existsSync()) return dir.path;
    dir = dir.parent;
  }

  final ProcessResult hasil = Process.runSync('where', <String>['flutter']);
  final String baris = (hasil.stdout as String)
      .split(RegExp(r'\r?\n'))
      .firstWhere((String s) => s.trim().isNotEmpty);
  return File(baris.trim()).parent.parent.path;
}

Future<ByteData> _bacaFont(String path) async {
  final Uint8List bytes = File(path).readAsBytesSync();
  return ByteData.sublistView(bytes);
}

Future<void> _muatFont() async {
  final String folder =
      '${_cariSdkFlutter()}/bin/cache/artifacts/material_fonts';

  final FontLoader roboto = FontLoader('Roboto');
  for (final String nama in <String>[
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]) {
    roboto.addFont(_bacaFont('$folder/$nama'));
  }
  await roboto.load();

  final FontLoader ikon = FontLoader('MaterialIcons');
  ikon.addFont(_bacaFont('$folder/materialicons-regular.otf'));
  await ikon.load();
}

Future<Uint8List> _tangkapPng(WidgetTester tester, double rasio) async {
  final RenderRepaintBoundary boundary =
      _batas.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final Uint8List? png = await tester.runAsync<Uint8List?>(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: rasio);
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    return data?.buffer.asUint8List();
  });
  return png!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _muatFont();
  });

  testWidgets('merekam screenshot dan GIF animasi NusaKuis', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RepaintBoundary(key: _batas, child: const NusaKuisApp()),
    );
    await tester.pumpAndSettle();

    final List<img.Image> frames = <img.Image>[];
    final List<int> durasiFrame = <int>[];

    Future<void> potret({
      String? simpan,
      double rasio = 1.25,
      int tahanMs = 100,
      bool rekam = true,
    }) async {
      final Uint8List png = await _tangkapPng(tester, rasio);
      if (simpan != null) {
        File('docs/screenshots/$simpan')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png);
      }
      if (rekam) {
        frames.add(img.decodePng(png)!);
        durasiFrame.add((tahanMs / 10).round().clamp(1, 60000));
      }
    }

    Future<void> ketukTeks(String teks) async {
      final Finder pencari = find.text(teks);
      await tester.ensureVisible(pencari);
      await tester.pump();
      await tester.tap(pencari);
    }

    // ------------------------------------------------------------------
    // 1. Halaman kategori
    // ------------------------------------------------------------------
    await potret(simpan: 'kategori.png', rasio: 2.0, rekam: false);
    await potret(tahanMs: 600);

    // ------------------------------------------------------------------
    // 2. Transisi Hero kategori -> kuis
    // ------------------------------------------------------------------
    await tester.tap(find.byKey(const ValueKey<String>('kategori-Fakultas')));
    await tester.pump();
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await potret(tahanMs: 100);
    }

    // Soal pertama tampil; bar waktu berjalan.
    await potret(simpan: 'kuis.png', rasio: 2.0, rekam: false);
    for (int i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 400));
      await potret(tahanMs: 400);
    }

    // ------------------------------------------------------------------
    // 3. Soal 1 dijawab benar: hijau, skor naik, umpan balik
    // ------------------------------------------------------------------
    await ketukTeks('Fakultas Komputer dan Desain');
    await tester.pump();
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      await potret(tahanMs: 60);
    }
    await tester.pump(const Duration(milliseconds: 120));
    await potret(simpan: 'kuis-jawaban.png', rasio: 2.0, rekam: false);
    for (int i = 0; i < 2; i++) {
      await tester.pump(const Duration(milliseconds: 350));
      await potret(tahanMs: 350);
    }
    // Jeda umpan balik 1500 ms berakhir -> soal 2 tampil.
    await tester.pump(const Duration(milliseconds: 450));
    await potret(tahanMs: 100);
    await tester.pump(const Duration(milliseconds: 250));
    await potret(tahanMs: 250);

    // ------------------------------------------------------------------
    // 4. Soal 2 dijawab salah: merah, jawaban benar tetap hijau
    // ------------------------------------------------------------------
    await ketukTeks('Fakultas Hukum');
    await tester.pump();
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      await potret(tahanMs: 60);
    }
    await tester.pump(const Duration(milliseconds: 120));
    for (int i = 0; i < 2; i++) {
      await tester.pump(const Duration(milliseconds: 300));
      await potret(tahanMs: 300);
    }
    await tester.pump(const Duration(milliseconds: 540));
    await potret(tahanMs: 100);
    await tester.pump(const Duration(milliseconds: 250));
    await potret(tahanMs: 250);

    // ------------------------------------------------------------------
    // 5. Soal 3 dijawab benar
    // ------------------------------------------------------------------
    await ketukTeks('Fakultas Ilmu Sosial dan Ilmu Politik');
    await tester.pump();
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      await potret(tahanMs: 60);
    }
    await tester.pump(const Duration(milliseconds: 120));
    for (int i = 0; i < 2; i++) {
      await tester.pump(const Duration(milliseconds: 350));
      await potret(tahanMs: 350);
    }
    await tester.pump(const Duration(milliseconds: 450));
    await potret(tahanMs: 100);
    await tester.pump(const Duration(milliseconds: 250));
    await potret(tahanMs: 250);

    // ------------------------------------------------------------------
    // 6. Soal 4 dijawab benar -> halaman hasil
    // ------------------------------------------------------------------
    await ketukTeks('Fakultas Keguruan dan Ilmu Pendidikan');
    await tester.pump();
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      await potret(tahanMs: 60);
    }
    await tester.pump(const Duration(milliseconds: 120));
    for (int i = 0; i < 2; i++) {
      await tester.pump(const Duration(milliseconds: 350));
      await potret(tahanMs: 350);
    }

    // Timer umpan balik habis -> pushReplacement ke halaman hasil.
    await tester.pump(const Duration(milliseconds: 450));
    await potret(tahanMs: 80);
    for (int i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await potret(tahanMs: 100);
    }

    // Skor akhir menghitung naik dari 0 ke 75.
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
      await potret(tahanMs: 150);
    }
    await potret(simpan: 'hasil.png', rasio: 2.0, rekam: false);
    await tester.pump(const Duration(milliseconds: 800));
    await potret(tahanMs: 800);

    // ------------------------------------------------------------------
    // 7. Encode GIF
    // ------------------------------------------------------------------
    final img.GifEncoder encoder = img.GifEncoder(
      delay: 10,
      repeat: 0,
      numColors: 256,
      quantizerType: img.QuantizerType.octree,
      dither: img.DitherKernel.none,
    );
    for (int i = 0; i < frames.length; i++) {
      encoder.addFrame(frames[i], duration: durasiFrame[i]);
    }
    final Uint8List? gif = encoder.finish();
    File('docs/media/nusakuis-animasi.gif')
      ..createSync(recursive: true)
      ..writeAsBytesSync(gif!);

    // ignore: avoid_print
    print(
      'Selesai: ${frames.length} frame GIF, '
      '${gif.lengthInBytes} byte, total '
      '${durasiFrame.fold<int>(0, (int a, int b) => a + b) * 10} ms',
    );
  });
}
