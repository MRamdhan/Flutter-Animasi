import '../../../domain/models/soal.dart';

/// Status permainan satu sesi kuis: soal aktif, jawaban terpilih, dan skor.
///
/// Kelas ini murni logika (tidak menyentuh widget) sehingga mudah diuji.
class KuisViewModel {
  KuisViewModel({required List<Soal> soal})
    : soal = List<Soal>.unmodifiable(soal),
      poinPerSoal = soal.isEmpty ? 0 : 100 ~/ soal.length;

  /// Seluruh soal pada sesi ini.
  final List<Soal> soal;

  /// Poin yang didapat untuk setiap jawaban benar.
  final int poinPerSoal;

  int _indeks = 0;
  int _skor = 0;
  int _jumlahBenar = 0;
  String? _pilihanTerpilih;
  bool _sudahMenjawab = false;
  bool _selesai = false;

  /// Soal yang sedang dikerjakan.
  Soal get soalAktif => soal[_indeks];

  /// Nomor soal aktif (mulai dari 1).
  int get nomor => _indeks + 1;

  /// Banyaknya soal pada sesi ini.
  int get jumlahSoal => soal.length;

  /// Skor yang sudah dikumpulkan.
  int get skor => _skor;

  /// Skor maksimal yang mungkin dicapai.
  int get skorMaksimal => poinPerSoal * soal.length;

  /// Jumlah jawaban benar pada sesi ini.
  int get jumlahBenar => _jumlahBenar;

  /// True bila pengguna sudah memilih (atau waktu sudah habis) pada soal aktif.
  bool get sudahMenjawab => _sudahMenjawab;

  /// Pilihan yang dipilih pengguna; null bila waktu habis.
  String? get pilihanTerpilih => _pilihanTerpilih;

  /// True bila jawaban terakhir benar.
  bool get jawabanTerakhirBenar =>
      _sudahMenjawab && soalAktif.apakahBenar(_pilihanTerpilih);

  /// True bila seluruh soal sudah selesai dijawab.
  bool get selesai => _selesai;

  /// Mencatat jawaban [pilihan] untuk soal aktif.
  ///
  /// [pilihan] bernilai null ketika waktu habis. Mengembalikan true bila benar.
  /// Pemanggilan kedua pada soal yang sama diabaikan.
  bool jawab(String? pilihan) {
    if (_sudahMenjawab || _selesai) return false;

    _sudahMenjawab = true;
    _pilihanTerpilih = pilihan;

    final benar = soalAktif.apakahBenar(pilihan);
    if (benar) {
      _skor += poinPerSoal;
      _jumlahBenar++;
    }
    return benar;
  }

  /// Berpindah ke soal berikutnya.
  ///
  /// Mengembalikan false bila soal tadi adalah soal terakhir (sesi selesai).
  bool lanjut() {
    if (_indeks >= soal.length - 1) {
      _selesai = true;
      return false;
    }

    _indeks++;
    _sudahMenjawab = false;
    _pilihanTerpilih = null;
    return true;
  }
}
