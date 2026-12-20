import 'package:flutter/material.dart';

import '../../domain/models/soal.dart';

/// Metadata satu kategori kuis beserta ikon yang dipakai lintas halaman.
///
/// [heroTag] dipakai bersama oleh [Hero] di halaman kategori, kuis, dan hasil
/// supaya ikon terasa "terbang" saat berpindah halaman.
class KategoriKuis {
  const KategoriKuis({
    required this.nama,
    required this.deskripsi,
    required this.ikon,
    required this.warna,
  });

  final String nama;
  final String deskripsi;
  final IconData ikon;
  final Color warna;

  String get heroTag => 'ikon-kategori-$nama';
}

/// Sumber data tunggal kuis NusaKuis.
///
/// Data dibuat statis agar aplikasi bisa berjalan tanpa jaringan.
class SoalRepository {
  const SoalRepository();

  static const List<KategoriKuis> kategori = <KategoriKuis>[
    KategoriKuis(
      nama: 'Fakultas',
      deskripsi: 'Kenali fakultas dan program studi di Nusa Putra.',
      ikon: Icons.account_balance_rounded,
      warna: Color(0xFF0E7C5A),
    ),
    KategoriKuis(
      nama: 'Fasilitas',
      deskripsi: 'Jelajahi sarana dan layanan yang tersedia di kampus.',
      ikon: Icons.local_library_rounded,
      warna: Color(0xFFB4690E),
    ),
    KategoriKuis(
      nama: 'Sejarah',
      deskripsi: 'Telusuri perjalanan Nusa Putra sejak tahun 2002.',
      ikon: Icons.history_edu_rounded,
      warna: Color(0xFF2A5CAA),
    ),
  ];

  static const Map<String, List<Soal>> _dataSoal = <String, List<Soal>>{
    'Fakultas': <Soal>[
      Soal(
        id: 'fak-1',
        kategori: 'Fakultas',
        pertanyaan:
            'Program studi Teknik Informatika, Sistem Informasi, dan Desain '
            'Komunikasi Visual berada di bawah fakultas apa?',
        pilihan: <String>[
          'Fakultas Komputer dan Desain',
          'Fakultas Teknik dan Teknologi Hayati',
          'Fakultas Ekonomi dan Bisnis',
          'Fakultas Ilmu Sosial dan Ilmu Politik',
        ],
        jawabanBenar: 'Fakultas Komputer dan Desain',
      ),
      Soal(
        id: 'fak-2',
        kategori: 'Fakultas',
        pertanyaan:
            'Fakultas yang menaungi program studi Manajemen dan Akuntansi '
            'adalah ...',
        pilihan: <String>[
          'Fakultas Hukum',
          'Fakultas Ekonomi dan Bisnis',
          'Fakultas Kedokteran',
          'Fakultas Ilmu Kesehatan',
        ],
        jawabanBenar: 'Fakultas Ekonomi dan Bisnis',
      ),
      Soal(
        id: 'fak-3',
        kategori: 'Fakultas',
        pertanyaan:
            'Program studi Psikologi dan Ilmu Komunikasi berada di bawah '
            'fakultas apa?',
        pilihan: <String>[
          'Fakultas Keguruan dan Ilmu Pendidikan',
          'Fakultas Ilmu Sosial dan Ilmu Politik',
          'Fakultas Komputer dan Desain',
          'Fakultas Hukum',
        ],
        jawabanBenar: 'Fakultas Ilmu Sosial dan Ilmu Politik',
      ),
      Soal(
        id: 'fak-4',
        kategori: 'Fakultas',
        pertanyaan:
            'Program studi PGSD (Pendidikan Guru Sekolah Dasar) berada di '
            'bawah fakultas apa?',
        pilihan: <String>[
          'Fakultas Keguruan dan Ilmu Pendidikan',
          'Fakultas Ilmu Sosial dan Ilmu Politik',
          'Fakultas Ekonomi dan Bisnis',
          'Fakultas Ilmu Kesehatan',
        ],
        jawabanBenar: 'Fakultas Keguruan dan Ilmu Pendidikan',
      ),
    ],
    'Fasilitas': <Soal>[
      Soal(
        id: 'fas-1',
        kategori: 'Fasilitas',
        pertanyaan:
            'Fasilitas kampus yang menyimpan koleksi buku, jurnal, dan '
            'referensi untuk mahasiswa disebut ...',
        pilihan: <String>[
          'Auditorium',
          'Perpustakaan',
          'Ruang sidang',
          'Kantin',
        ],
        jawabanBenar: 'Perpustakaan',
      ),
      Soal(
        id: 'fas-2',
        kategori: 'Fasilitas',
        pertanyaan:
            'Layanan perpustakaan digital Nusa Putra dapat diakses melalui '
            'alamat ...',
        pilihan: <String>[
          'library.nusaputra.ac.id',
          'perpus.nusaputra.ac.id',
          'buku.nusaputra.ac.id',
          'kampus.nusaputra.ac.id',
        ],
        jawabanBenar: 'library.nusaputra.ac.id',
      ),
      Soal(
        id: 'fas-3',
        kategori: 'Fasilitas',
        pertanyaan:
            'Ruang khusus yang dipakai mahasiswa untuk praktikum dan '
            'penelitian disebut ...',
        pilihan: <String>['Ruang kelas', 'Laboratorium', 'Aula', 'Ruang rapat'],
        jawabanBenar: 'Laboratorium',
      ),
      Soal(
        id: 'fas-4',
        kategori: 'Fasilitas',
        pertanyaan:
            'Sarana yang disediakan kampus agar mahasiswa dapat beribadah '
            'dengan nyaman adalah ...',
        pilihan: <String>[
          'Masjid kampus',
          'Studio musik',
          'Co-working space',
          'Lapangan futsal',
        ],
        jawabanBenar: 'Masjid kampus',
      ),
    ],
    'Sejarah': <Soal>[
      Soal(
        id: 'sej-1',
        kategori: 'Sejarah',
        pertanyaan:
            'Nusa Putra memulai perjalanannya pada tahun 2002 melalui '
            'lembaga bernama ...',
        pilihan: <String>[
          'LP2NSP',
          'STT Nusa Putra',
          'Yayasan Nusa Putra',
          'Universitas Nusa Putra',
        ],
        jawabanBenar: 'LP2NSP',
      ),
      Soal(
        id: 'sej-2',
        kategori: 'Sejarah',
        pertanyaan:
            'Pada tahun 2007, Nusa Putra mulai menyelenggarakan pendidikan '
            'tinggi melalui ...',
        pilihan: <String>[
          'Sekolah Tinggi Teknologi Nusa Putra',
          'Akademi Komunitas Nusa Putra',
          'Politeknik Nusa Putra',
          'Universitas Nusa Putra',
        ],
        jawabanBenar: 'Sekolah Tinggi Teknologi Nusa Putra',
      ),
      Soal(
        id: 'sej-3',
        kategori: 'Sejarah',
        pertanyaan:
            'Nusa Putra resmi bertransformasi menjadi universitas pada '
            'tahun ...',
        pilihan: <String>['2007', '2014', '2018', '2022'],
        jawabanBenar: '2018',
      ),
      Soal(
        id: 'sej-4',
        kategori: 'Sejarah',
        pertanyaan:
            'Kampus utama Universitas Nusa Putra berada di Jl. Raya Cibolang '
            'No. 21, Kecamatan ...',
        pilihan: <String>['Cisaat', 'Cibadak', 'Cisolok', 'Cikembar'],
        jawabanBenar: 'Cisaat',
      ),
      Soal(
        id: 'sej-5',
        kategori: 'Sejarah',
        pertanyaan:
            'Trilogi Nusa Putra yang bermakna cinta kepada Tuhan adalah ...',
        pilihan: <String>[
          'Amor Deus',
          'Amor Parentium',
          'Amor Concervis',
          'Amor Patriae',
        ],
        jawabanBenar: 'Amor Deus',
      ),
    ],
  };

  /// Daftar soal untuk [namaKategori]; kosong bila kategori tidak dikenal.
  List<Soal> soalUntuk(String namaKategori) {
    return List<Soal>.unmodifiable(_dataSoal[namaKategori] ?? const <Soal>[]);
  }

  /// Jumlah soal pada [namaKategori].
  int jumlahSoal(String namaKategori) => soalUntuk(namaKategori).length;
}
