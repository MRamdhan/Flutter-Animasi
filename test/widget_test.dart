import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kuis/data/repositories/soal_repository.dart';
import 'package:nusa_kuis/domain/models/soal.dart';
import 'package:nusa_kuis/main.dart';
import 'package:nusa_kuis/ui/core/motion.dart';
import 'package:nusa_kuis/ui/hasil/hasil_screen.dart';
import 'package:nusa_kuis/ui/kuis/kuis_screen.dart';

Future<void> _aturLayarPonsel(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('NusaKuisApp menampilkan tiga kategori berikon Hero', (
    WidgetTester tester,
  ) async {
    await _aturLayarPonsel(tester);
    await tester.pumpWidget(const NusaKuisApp());
    await tester.pump();

    expect(find.text('NusaKuis'), findsOneWidget);

    for (final KategoriKuis kategori in SoalRepository.kategori) {
      expect(
        find.byKey(ValueKey<String>('kategori-${kategori.nama}')),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is Hero && w.tag == kategori.heroTag,
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('alur kategori → kuis → hasil → ulangi berjalan tanpa error', (
    WidgetTester tester,
  ) async {
    await _aturLayarPonsel(tester);
    await tester.pumpWidget(const NusaKuisApp());
    await tester.pump();

    // Buka kategori Fakultas dan tunggu transisi Hero selesai.
    await tester.tap(find.byKey(const ValueKey<String>('kategori-Fakultas')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(KuisScreen), findsOneWidget);

    // Jawab seluruh soal Fakultas dengan benar.
    const SoalRepository repositori = SoalRepository();
    final List<Soal> soal = repositori.soalUntuk('Fakultas');
    for (int i = 0; i < soal.length; i++) {
      final Finder jawaban = find.text(soal[i].jawabanBenar);
      await tester.ensureVisible(jawaban);
      await tester.pump();
      await tester.tap(jawaban);
      await tester.pump();
      await tester.pump(Motion.jedaUmpanBalik);
      await tester.pump();
      if (i < soal.length - 1) {
        expect(find.text('Soal ${i + 2} dari ${soal.length}'), findsOneWidget);
      }
    }

    // Halaman hasil tampil dan skor sempurna menghitung naik sampai 100.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HasilScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('100'), findsOneWidget);
    expect(find.text('Ulangi Kuis'), findsOneWidget);

    // Tombol ulangi membawa kembali ke soal pertama.
    await tester.tap(find.text('Ulangi Kuis'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(KuisScreen), findsOneWidget);
    expect(find.text('Soal 1 dari ${soal.length}'), findsOneWidget);
  });
}
