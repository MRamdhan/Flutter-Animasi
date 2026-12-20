# NusaKuis

Aplikasi Flutter kuis pengetahuan kampus **Universitas Nusa Putra** dengan tiga
halaman (Kategori, Kuis, Hasil), umpan balik jawaban, dan animasi implisit
maupun eksplisit. Data soal disimpan lokal di repository sehingga aplikasi
berjalan tanpa jaringan.

Fitur utama:

- 3 kategori: **Fakultas**, **Fasilitas**, dan **Sejarah** (total 13 soal).
- Setiap soal memiliki 4 pilihan jawaban dan batas waktu **15 detik**.
- Umpan balik langsung: pilihan benar berwarna **hijau**, pilihan salah berwarna
  **merah**, dan jawaban benar tetap ditandai saat pengguna menjawab salah atau
  waktu habis.
- Skor bertambah untuk jawaban benar dan dihitung naik dari 0 di halaman hasil.
- Tombol **Ulangi Kuis** dan **Pilih Kategori Lain** di halaman hasil.
- Menghormati preferensi aksesibilitas `MediaQuery.disableAnimationsOf(context)`.

---

## Screenshot

### 1. Kategori Screen

Daftar kategori kuis; ikon tiap kategori dibungkus `Hero` dengan tag
`ikon-kategori-<nama>`.

![Kategori Screen](docs/screenshots/kategori.png)

### 2. Kuis Screen

Ikon kategori (tujuan `Hero`), pertanyaan, empat pilihan jawaban, skor di pojok
kanan atas, dan bar waktu 15 detik.

![Kuis Screen](docs/screenshots/kuis.png)

### 3. Kuis Screen — setelah menjawab

`AnimatedContainer` mengubah warna pilihan benar menjadi hijau, `AnimatedSwitcher`
mengganti angka skor, dan bar waktu berhenti di posisi terakhir.

![Kuis Screen setelah menjawab](docs/screenshots/kuis-jawaban.png)

### 4. Hasil Screen

Skor akhir menghitung naik dari 0 dengan `TweenAnimationBuilder`, lengkap dengan
tombol **Ulangi Kuis**.

![Hasil Screen](docs/screenshots/hasil.png)

---

## Rekaman Layar (GIF)

![Rekaman animasi NusaKuis](docs/media/nusakuis-animasi.gif)

Rekaman ±9 detik (49 frame, 450×975, 1,3 MB) yang memperlihatkan:

1. **Animasi Hero** — ikon kategori terbang dari kartu kategori ke app bar
   halaman kuis.
2. **Bar waktu** — bar menyusut dari penuh selama 15 detik, lalu berhenti saat
   pengguna menjawab.
3. **Animasi jawaban** — pilihan benar berubah hijau, pilihan salah berubah
   merah, dan jawaban benar tetap hijau ketika pengguna menjawab salah.
4. **Skor** — angka skor berganti di tengah transisi `AnimatedSwitcher`
   (terlihat dua angka bersamaan), lalu skor akhir menghitung naik dari 0
   (frame tengah memperlihatkan angka 66 sebelum tiba di 75).

Screenshot dan GIF di atas dirender dari aplikasi yang sama memakai font asli
(Roboto + MaterialIcons) melalui `tool/capture_media_test.dart`.

---

## Penerapan Animasi

| Kebutuhan | Implementasi | Lokasi |
| --- | --- | --- |
| Warna jawaban berubah hijau/merah | `AnimatedContainer` + `Motion.cepat` + `Motion.kurva` | `lib/ui/kuis/widgets/pilihan_jawaban.dart` |
| Angka skor berganti dengan animasi | `AnimatedSwitcher` dengan `key: ValueKey<int>(skor)` + `ScaleTransition`/`FadeTransition` | `lib/ui/kuis/kuis_screen.dart` |
| Bar waktu 15 detik | `AnimationController` eksplisit (durasi `Motion.durasiSoal`), `SingleTickerProviderStateMixin`, `forward()` saat soal tampil, `stop()` saat menjawab, `dispose()` di `dispose()` | `lib/ui/kuis/kuis_screen.dart`, `lib/ui/kuis/widgets/bar_waktu.dart` |
| Skor akhir menghitung naik dari 0 | `TweenAnimationBuilder<double>` (0 → skor, `Motion.hitungSkor`) | `lib/ui/hasil/hasil_screen.dart` |
| Ikon kategori terbang antarhalaman | `Hero(tag: kategori.heroTag)` di Kategori, Kuis, dan Hasil | `kategori_screen.dart`, `kuis_screen.dart`, `hasil_screen.dart` |
| Umpan balik jawaban masuk/keluar | `AnimatedSwitcher` + `FadeTransition`/`SlideTransition` | `lib/ui/kuis/kuis_screen.dart` |
| Pusat durasi & kurva | `Motion` (`cepat`, `sedang`, `jedaUmpanBalik`, `hitungSkor`, `durasiSoal`, `kurva`, `kurvaPegas`, `kurvaWaktu`) | `lib/ui/core/motion.dart` |

### Mengurangi gerakan (`disableAnimations`)

Semua durasi animasi diambil dari `Motion.sesuaikan(context, durasi)` dan
`Motion.durasiBarWaktu(context)` di `lib/ui/core/motion.dart`:

```dart
static bool animasiDimatikan(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

static Duration sesuaikan(BuildContext context, Duration durasi) =>
    animasiDimatikan(context) ? Duration.zero : durasi;
```

Jika `MediaQuery.disableAnimationsOf(context)` bernilai `true`:

- durasi `AnimatedContainer`, `AnimatedSwitcher`, `TweenAnimationBuilder`,
  `Hero`, dan controller bar waktu menjadi **nol** sehingga perubahan warna,
  skor, dan skor akhir terjadi seketika;
- `AnimationController` bar waktu memiliki durasi nol sehingga tidak
  dianimasikan (bar ditampilkan penuh dan statis), sementara batas waktu 15
  detik tetap ditegakkan memakai `Timer`;
- jeda membaca umpan balik (`Motion.jedaUmpanBalik`) tidak ikut menjadi nol
  karena merupakan waktu baca, bukan animasi.

---

## Struktur Folder

```text
lib/
├── main.dart                              # NusaKuisApp + tema
├── domain/
│   └── models/
│       └── soal.dart                      # model Soal (id, kategori, pertanyaan, pilihan, jawabanBenar)
├── data/
│   └── repositories/
│       └── soal_repository.dart           # data 3 kategori + 13 soal, kelas KategoriKuis (ikon, warna, heroTag)
└── ui/
    ├── core/
    │   └── motion.dart                    # pusat durasi & kurva + penyesuaian disableAnimations
    ├── kategori/
    │   └── kategori_screen.dart           # Kategori Screen (ikon dibungkus Hero)
    ├── kuis/
    │   ├── kuis_view_model.dart           # logika sesi: soal aktif, jawab(), lanjut(), skor
    │   ├── kuis_screen.dart               # Kuis Screen + AnimationController bar waktu
    │   └── widgets/
    │       ├── pilihan_jawaban.dart       # AnimatedContainer hijau/merah
    │       └── bar_waktu.dart             # bar waktu 15 detik
    └── hasil/
        └── hasil_screen.dart              # Hasil Screen (TweenAnimationBuilder + Ulangi Kuis)
test/
├── widget_test.dart                       # uji tampilan kategori + alur penuh kategori → kuis → hasil → ulangi
└── widget/
    └── animasi_test.dart                  # 8 widget test animasi (termasuk pemeriksaan keadaan di tengah animasi)
tool/
└── capture_media_test.dart                # pembuat screenshot & GIF (dijalankan manual)
docs/
├── screenshots/                           # kategori.png, kuis.png, kuis-jawaban.png, hasil.png
└── media/
    └── nusakuis-animasi.gif               # rekaman layar animasi
```

Catatan: `KategoriKuis` (nama, deskripsi, ikon, warna, `heroTag`) diletakkan di
`soal_repository.dart` agar pohon folder tetap sesuai struktur yang diminta dan
metadata ikon tidak perlu diduplikasi di tiap layar.

Data kuis disusun dari informasi publik Universitas Nusa Putra
(`nusaputra.ac.id`: halaman Sejarah, Fakultas, dan Program Studi), antara lain:
berdiri 2002 sebagai LP2NSP, STT Nusa Putra pada 2007, menjadi Universitas Nusa
Putra pada 2018, kampus di Jl. Raya Cibolang No. 21 Cisaat Sukabumi, Trilogi
Nusa Putra, delapan fakultas, serta layanan perpustakaan `library.nusaputra.ac.id`.

---

## Menjalankan

Prasyarat: Flutter 3.47.x / Dart 3.13.x (stable).

```bash
flutter pub get

# Jalankan di emulator/HP yang terhubung:
flutter run

# Atau di Chrome:
flutter run -d chrome
```

### Pengujian

```bash
flutter analyze   # tidak ada issue
flutter test      # 10 test lulus
```

Ringkasan test di `test/widget/animasi_test.dart` (semuanya memakai
`tester.pump(Duration(...))` untuk memeriksa keadaan **di tengah** animasi):

| Test | Yang diperiksa di tengah animasi |
| --- | --- |
| Warna jawaban benar | Setelah `pump(120 ms)` dari total 240 ms, warna `AnimatedContainer` sudah berubah dari warna awal tetapi belum mencapai hijau; setelah 240 ms tepat hijau `#1E9E6A`. |
| Warna jawaban salah | Di tengah animasi pilihan salah belum merah; setelah selesai merah `#D64545` dan pilihan benar hijau. Skor tidak bertambah. |
| Skor `AnimatedSwitcher` | Setelah `pump(100 ms)`, angka lama `0` dan angka baru `50` sama-sama ada di tree; setelah `pump(Motion.sedang)` hanya `50`. |
| Bar waktu 15 detik | `pump(3 s)` → bar 0,8; `pump(4,5 s)` → bar 0,5 dan teks "8 detik"; setelah menjawab, `pump(900 ms)` tidak mengubah nilai bar (controller berhenti). |
| Waktu habis | Setelah 15 detik + 16 ms, umpan balik "Waktu habis!" muncul dan jawaban benar berubah hijau tanpa menambah skor. |
| Skor akhir `TweenAnimationBuilder` | `pump(300 ms)` dari 1200 ms menghasilkan angka antara 0 dan 75; setelah sisa durasi angka berhenti di 75. |
| `Motion` saat animasi dimatikan | `Motion.sesuaikan` dan `Motion.durasiBarWaktu` mengembalikan `Duration.zero`. |
| Kuis tanpa animasi | Warna langsung hijau dan skor langsung `50` pada frame pertama setelah menjawab, tanpa menunggu durasi. |

### Membuat ulang screenshot & GIF

```bash
flutter test tool/capture_media_test.dart
```

Skrip ini merender aplikasi di dalam widget test (360×780 logis, font Roboto &
MaterialIcons dari SDK Flutter), menyimpan empat PNG ke `docs/screenshots/`,
dan menyusun 49 frame menjadi `docs/media/nusakuis-animasi.gif`.

### Verifikasi

- `flutter analyze`: **No issues found**.
- `flutter test`: **10/10 test lulus**.
- Aplikasi dijalankan dengan `flutter run -d chrome` (Flutter 3.47.5) dan
  berhasil masuk ke `main` tanpa error di log. Di lingkungan pengerjaan tidak
  tersedia emulator/HP Android terhubung dan toolchain Android/Visual Studio
  belum lengkap, sehingga verifikasi visual dilakukan lewat Chrome serta
  screenshot/GIF hasil render Flutter di atas. Pada HP/emulator, jalankan
  `flutter run` seperti biasa.
