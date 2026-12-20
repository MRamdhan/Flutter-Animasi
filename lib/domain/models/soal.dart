/// Model data satu butir soal kuis NusaKuis.
class Soal {
  const Soal({
    required this.id,
    required this.kategori,
    required this.pertanyaan,
    required this.pilihan,
    required this.jawabanBenar,
  });

  /// Identitas unik soal, dipakai sebagai key animasi daftar.
  final String id;

  /// Nama kategori tempat soal ini ditampilkan.
  final String kategori;

  /// Teks pertanyaan yang dibaca pengguna.
  final String pertanyaan;

  /// Empat pilihan jawaban.
  final List<String> pilihan;

  /// Teks pilihan yang dianggap benar.
  final String jawabanBenar;

  /// Mengecek apakah [pilihan] adalah jawaban benar.
  bool apakahBenar(String? pilihan) =>
      pilihan != null && pilihan == jawabanBenar;
}
