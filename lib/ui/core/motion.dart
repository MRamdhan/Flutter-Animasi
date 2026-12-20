import 'package:flutter/material.dart';

/// Sumber tunggal durasi dan kurva animasi NusaKuis.
///
/// Semua widget mengambil durasi dari sini agar ritme animasi konsisten dan
/// mudah disetel. Bila pengguna mematikan animasi pada sistem
/// (`MediaQuery.disableAnimationsOf`), durasi otomatis menjadi nol sehingga
/// perubahan tampilan terjadi seketika tanpa gerakan.
abstract final class Motion {
  // ---------------------------------------------------------------------------
  // Durasi
  // ---------------------------------------------------------------------------

  /// Perubahan kecil, misalnya warna pilihan jawaban.
  static const Duration cepat = Duration(milliseconds: 240);

  /// Perpindahan angka skor dan umpan balik jawaban.
  static const Duration sedang = Duration(milliseconds: 360);

  /// Jeda membaca umpan balik sebelum soal berikutnya tampil.
  static const Duration jedaUmpanBalik = Duration(milliseconds: 1500);

  /// Hitung naik skor akhir di halaman hasil.
  static const Duration hitungSkor = Duration(milliseconds: 1200);

  /// Lama satu soal beserta bar waktu 15 detik.
  static const Duration durasiSoal = Duration(seconds: 15);

  // ---------------------------------------------------------------------------
  // Kurva
  // ---------------------------------------------------------------------------

  /// Kurva utama untuk perubahan warna, ukuran, dan posisi.
  static const Curve kurva = Curves.easeOutCubic;

  /// Kurva kenyal untuk angka skor yang berganti.
  static const Curve kurvaPegas = Curves.easeOutBack;

  /// Bar waktu harus menyusut dengan kecepatan konstan.
  static const Curve kurvaWaktu = Curves.linear;

  // ---------------------------------------------------------------------------
  // Pembantu aksesibilitas
  // ---------------------------------------------------------------------------

  /// True bila pengguna meminta animasi dimatikan pada pengaturan sistem.
  static bool animasiDimatikan(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }

  /// Mengembalikan [durasi], atau [Duration.zero] saat animasi dimatikan.
  static Duration sesuaikan(BuildContext context, Duration durasi) {
    return animasiDimatikan(context) ? Duration.zero : durasi;
  }

  /// Durasi bar waktu 15 detik yang sudah menyesuaikan preferensi pengguna.
  static Duration durasiBarWaktu(BuildContext context) {
    return sesuaikan(context, durasiSoal);
  }
}
