# MyPortfolio Mobile

[![CI](https://github.com/AdrielRaynard/myportfolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/AdrielRaynard/myportfolio_mobile/actions/workflows/main.yaml)

Aplikasi Flutter untuk portofolio Adriel Raynard Davis Sihotang, PBP B. Pada Assignment 9, pengunjung dapat membaca riwayat **Education** dari Django. Pemilik dapat menambah pendidikan. Pemilik dan anggota grup `Editor` dapat mengoreksi entri dari ponsel.

[Menjalankan aplikasi](#menjalankan-assignment-9) · [Mencoba Education](#mencoba-education) · [Pengujian dan APK](#pengujian-dan-apk) · [Jawaban reflektif](#assignment-9) · [Penggunaan AI](#penggunaan-ai-pada-assignment-9) · [Arsip tugas sebelumnya](#arsip-tugas-7-dan-8)

## Cara menjalankan tugas 9

**Backend.** Kode DRF dan migrasi tersedia di [repositori Django](https://github.com/AdrielRaynard/myportofolio). Host PWS yang tercantum pada konfigurasi Django menyediakan alamat untuk dicoba melalui [endpoint daftar pendidikan](https://adriel-raynard-myportofolio.pws.cs.ui.ac.id/api/v1/educations/). Langkah berikut memakai backend lokal agar penilai juga dapat menguji operasi tulis dengan akun sendiri.

Di PowerShell, dari direktori tempat kedua repositori akan disimpan, jalankan perintah berikut untuk backend. Jika sudah memiliki clone, mulai dari direktori repositorinya. Gunakan Python 3.13 dan jalankan dengan konfigurasi pengembangan (`PRODUCTION=False`) untuk memakai SQLite lokal.

```powershell
git clone https://github.com/AdrielRaynard/myportofolio.git
cd myportofolio
py -3.13 -m venv .venv
.\.venv\Scripts\python -m pip install -r requirements.txt
$env:PRODUCTION = "False"
.\.venv\Scripts\python manage.py migrate
.\.venv\Scripts\python manage.py createsuperuser
.\.venv\Scripts\python manage.py runserver 0.0.0.0:8000
```

**Flutter.** Gunakan Flutter 3.47.9 dengan Dart 3.13.7, versi yang dipakai untuk pemeriksaan lokal dan kedua job CI. Di terminal kedua, dari root repositori mobile, jalankan perintah berikut.

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Pada versi `build_runner` yang terkunci di proyek ini, opsi `--delete-conflicting-outputs` dari instruksi tugas menghasilkan peringatan bahwa opsi tersebut diabaikan. Generator tetap menghasilkan `lib/models/education.g.dart`.

| Target | Perintah dari repositori mobile |
|---|---|
| Emulator Android dengan Django lokal | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000` |
| Chrome dengan Django lokal | `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000` |
| Ponsel dengan backend PWS | `flutter run --dart-define=API_BASE_URL=https://adriel-raynard-myportofolio.pws.cs.ui.ac.id` |

`API_BASE_URL` berisi skema, host, dan port bila diperlukan. Klien menambahkan `/api/v1/...` sendiri. Pada emulator Android, `10.0.2.2` mengarah ke komputer pengembang. Pada Chrome, backend pengembangan mengizinkan CORS. Untuk frontend web produksi, daftarkan origin frontend pada `CORS_ALLOWED_ORIGINS` di Django. APK release menggunakan HTTPS.

## Mencoba Education

| Aksi | Cara mencoba | Hasil yang dapat diperiksa |
|---|---|---|
| Daftar publik | Buka **Daftar Pendidikan** dari kartu atau drawer sebelum login. | GET daftar menampilkan kartu. Pilih jenjang atau urutkan tahun. Tarik ke bawah untuk mengambil ulang data. |
| Detail publik | Ketuk sebuah sekolah. | GET berdasarkan UUID menampilkan data terbaru, termasuk jenjang, tahun, jurusan, deskripsi, jumlah bintang, status bintang dari API, dan nama pemberi bintang. GET publik bersifat anonim sehingga `is_starred` bernilai `false` walaupun ada pengguna lain yang memberi bintang. |
| Tambah | Buka **Tambah Pendidikan**, login sebagai superuser lokal, lalu isi sekolah dan tahun masuk. | **Simpan** mengirim POST. Ringkasan memakai respons 201 dari Django. Pilih **Lihat daftar** dan cocokkan entri dengan hasil GET di browser. |
| **Fitur ekstra · Edit Pendidikan** | Dari detail, pilih **Edit Pendidikan**, login sebagai pemilik atau editor, lalu ubah satu nilai. | Formulir terisi data terakhir. Mengganti deskripsi mengirim `{"deskripsi":"…"}` ke URL UUID. Mengosongkan tahun lulus mengirim `{"tahun_lulus":null}`. Jika semua nilai sama, aplikasi memberi tahu pengguna tanpa mengirim PATCH. Detail memakai respons server dan daftar dimuat ulang. |
| Hak akses dan sesi | Coba simpan sebagai pengguna biasa, lalu cabut token akun uji lewat Django Admin dan coba simpan lagi. | 403 mempertahankan sesi dan isian. Pada 401 aplikasi menghapus token lokal yang ditolak, meminta login ulang, dan menunggu pengguna menekan **Simpan** kembali. **Logout** mengakhiri sesi lokal dan meminta Django mencabut token. |

Untuk mencoba peran editor, buat akun uji biasa melalui Django Admin dan masukkan ke grup bernama persis `Editor`. Aturan untuk POST dan PATCH ada di `main/permissions.py` pada backend. Kredensial untuk pengujian dibuat di lingkungan lokal masing-masing.

## Pengujian dan APK

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Pada salinan implementasi Assignment 9, **26 tes Flutter lulus**. Pengujian mencakup serialisasi berdasarkan kontrak DRF, GET publik, retry detail setelah 404, POST dan navigasi kembali, PATCH parsial, pengosongan tahun lulus, serta login ulang tanpa pengiriman ganda. Pengujian integrasi terpisah menjalankan `ApiClient` terhadap Django lokal dengan SQLite sementara. Pemilik berhasil membuat entri, editor memperbaruinya, dan GET berikutnya membaca perubahan itu. Akun pembaca menerima 403 untuk POST dan PATCH. Token yang sudah dicabut menerima 401.

Buka run untuk commit yang akan dinilai di [GitHub Actions](https://github.com/AdrielRaynard/myportfolio_mobile/actions/workflows/main.yaml). Setelah kedua job sukses, bagian **Artifacts → app-release-apk** memuat ZIP yang berisi APK. Workflow memakai host PWS dari konfigurasi Django sebagai nilai awal. Repository variable `API_BASE_URL` dapat diarahkan ke origin HTTPS backend lain sebelum memulai build baru. Badge di atas mengikuti status aktual cabang `main`.

### Pertanyaan refleksi tugas 9

1. **Mengapa memakai model JSON dan membatasi field keluar?** `Education.fromJson` memetakan data Django ke tipe yang dipakai layar. `FieldRename.snake` menangani pola seperti `starCount` → `star_count`. Untuk nama Indonesia yang berbeda makna, anotasi eksplisit tetap diperlukan, misalnya `schoolName` → `nama_sekolah`. Dengan map mentah dari widget, salah ketik `school_name` pada POST membuat DRF menganggap nama sekolah kosong. Generator yang sama dipakai saat membaca, membuat, dan membandingkan perubahan. `includeToJson: false` memastikan UUID dan statistik bintang yang diterima dari server tidak ikut masuk ke payload tulis. Tes JSON memeriksa keenam kunci yang memang boleh dikirim.

2. **Mengapa Future dibuat di `initState`, dan apa manfaat `ApiException`?** Mengubah filter atau urutan menjalankan `build` kembali. Jika GET dibuat di sana, satu tindakan lokal ikut memulai permintaan baru dan bisa mengembalikan layar ke indikator loading. Menyimpan Future di state membuat refresh eksplisit, misalnya ketika pengguna menarik daftar atau setelah hasil edit diterima. Respons sukses `[]` berarti daftar kosong. HTTP 503 berarti server gagal. `ApiException` mempertahankan kode status sehingga UI dapat menampilkan **Coba lagi**, mempertahankan isian pada 403, atau meminta login ulang pada 401.

3. **Mengapa Django mendukung sesi dan token?** Browser yang login di situs Django memakai cookie sesi. Untuk operasi tulis dengan `SessionAuthentication`, DRF memeriksa CSRF karena browser menyertakan cookie secara otomatis. Flutter memperoleh token lewat endpoint login dan mengirim header `Authorization: Token <key>` saat menulis. `AuthState` menyimpan token dalam memori sehingga memulai ulang aplikasi memerlukan login baru. GET publik tetap dapat dilakukan tanpa token. Kedua mekanisme mengenali identitas pengguna dan memakai aturan peran Django yang sama. Logout saat terhubung mencabut token DRF di server dan membersihkan sesi Flutter.

4. **Apa yang dikerjakan job `build` dan `build_apk`?** Job `build` memanggil reusable workflow Flutter Package. Workflow menyiapkan Flutter, memasang dependensi, menjalankan perintah setup untuk code generation, memeriksa format, menganalisis Dart, dan menjalankan tes beserta pengumpulan coverage. Proyek mengecualikan `*.g.dart` dari coverage dan mengatur `min_coverage: 0`. Tes tetap harus lulus, sedangkan persentase coverage belum menjadi syarat kelulusan. `build_apk` menunggu `build` berhasil. Runner baru melakukan checkout, memasang dependensi, membangkitkan kode lagi, membangun APK release dengan URL backend HTTPS, dan mengunggah `app-release-apk`. Berkas `*.g.dart` dapat dibentuk ulang dari model beserta versi generator di lockfile. Mengabaikannya di Git mencegah hasil generator yang kedaluwarsa atau konflik saat model berubah. Analyzer juga mengecualikan file tersebut. [Dokumentasi Flutter Package](https://workflows.vgv.dev/docs/workflows/flutter_package)

## AI disclosure tugas 9

Saya menggunakan ChatGPT/Codex untuk membaca rubrik, membandingkan kode mobile dengan serializer dan izin Django, menyusun patch per commit, merancang pengujian, dan membuat draf dokumentasi. Saya memilih Education, meminta file lengkap yang bisa ditinjau sebelum diterapkan, dan menyetujui Edit Pendidikan sebagai fitur ekstra. Patch disiapkan pada salinan terpisah.

Dua asumsi awal perlu dikoreksi melalui pemeriksaan kode dan tes. Aplikasi sudah memiliki integrasi GET dan POST sejak commit `d2e1746`, sehingga pekerjaan dilanjutkan dari implementasi itu. Saat tombol **Coba lagi** diuji pada detail, callback `setState` buatan AI secara tidak sengaja mengembalikan sebuah Future. Callback diperbaiki agar pembaruan state sinkron, lalu skenario 404 → retry → detail diuji ulang. Koreksi implementasi tersebut dibantu AI. Pemeriksaan model backend juga membedakan izin pemilik untuk POST dari izin editor untuk PATCH.

Mock HTTP dapat memeriksa isi permintaan dan navigasi tanpa membuktikan Django menerapkan izin yang sama. Karena itu, klien Dart juga diuji dengan server Django dan basis data uji terisolasi. Hasil lokal tidak membuktikan kondisi deployment PWS, status GitHub Actions pada commit pengumpulan, atau perilaku APK pada ponsel fisik. Hasil pemeriksaan manual oleh pemilik dapat dicatat setelah APK dari commit pengumpulan dicoba.

## Arsip Tugas 7 dan 8

Bagian berikut mempertahankan dokumentasi, refleksi, dan AI disclosure dari tugas sebelumnya. Penyimpanan selama sesi dan tiga entri awal di bawah menjelaskan implementasi Tugas 8. Versi Assignment 9 membaca dan menyimpan data Education melalui Django.

Aplikasi Flutter untuk Tugas 7 dan 8 Pemrograman Berbasis Platform (CSGE602022), Fakultas Ilmu Komputer Universitas Indonesia, Semester Gasal 2026/2027. Homepage menampilkan profil Adriel Raynard Davis Sihotang. User dapat membuka formulir proyek, menambahkan riwayat pendidikan, dan melihat daftar pendidikan berdasarkan jenjang atau tahun masuk.

## Daftar Isi

- [Fitur](#fitur)
- [Teknologi dan dependensi](#teknologi-dan-dependensi)
- [Struktur proyek](#struktur-proyek)
- [Persiapan dan menjalankan aplikasi](#persiapan-dan-menjalankan-aplikasi)
- [Pengujian dan analisis kode](#pengujian-dan-analisis-kode)
- [Catatan implementasi](#catatan-implementasi)
- [Progres pengerjaan](#progres-pengerjaan)
- [Tugas 8 — formulir, navigasi, dan refleksi](#tugas-8)
- [Tugas 7](#tugas-7)
- [AI Disclosure](#ai-disclosure)

## Fitur

### Menu beranda

| Kartu | Saat ditekan |
|---|---|
| Lihat Proyek dan Logout | Menampilkan umpan balik melalui `SnackBar`. |
| Tambah Proyek | Membuka formulir proyek. **Save** memvalidasi isian lalu menampilkan ringkasan. |
| Tentang Portofolio | Membuka ringkasan profil dalam *bottom sheet* yang dapat ditutup. |
| Tambah Pendidikan | Membuka formulir pendidikan. **Simpan** menampilkan ringkasan dan menambahkan entri yang valid ke daftar sesi. |
| Daftar Pendidikan | Menampilkan kartu riwayat dengan filter jenjang dan pilihan urutan. |

Kartu beranda tersusun dalam dua kolom pada ponsel dan empat kolom ketika lebar area menu mencapai 600 piksel logis. Drawer menyediakan **Home**, **Add Project**, **Tambah Pendidikan**, dan **Daftar Pendidikan**.

### Daftar Pendidikan

Buka **Daftar Pendidikan** dari kartu beranda atau drawer. Setiap kartu menampilkan sekolah, jenjang, periode, serta jurusan dan deskripsi bila diisi. Tahun lulus yang kosong ditampilkan sebagai **Sekarang**.

Saat pertama dibuka, daftar menampilkan **Semua** jenjang dengan urutan **Terbaru ke terlama** berdasarkan tahun masuk. Tiga entri awal berasal dari migrasi pendidikan aplikasi web, yaitu Fakultas Ilmu Komputer, Universitas Indonesia (2025), SMAK PENABUR Bintaro Jaya (2022), dan SMPK PENABUR Bintaro Jaya (2019).

Untuk mencoba kedua kontrol, buka **Tambah Pendidikan** dan simpan satu sekolah berjenjang **SMA/SMK** dengan tahun masuk **2020**. Setelah menutup ringkasan, buka **Daftar Pendidikan** dari drawer, pilih **SMA/SMK**, lalu pilih **Terlama ke terbaru**. Sekolah tahun 2020 muncul sebelum SMAK PENABUR Bintaro Jaya (2022). Balik urutannya untuk melihat sekolah tahun 2022 di atas. Memilih jenjang yang masih kosong, misalnya **S2**, menampilkan pesan “Belum ada riwayat pendidikan S2.”

Jika dua sekolah memiliki tahun masuk yang sama, nama sekolah menentukan urutan alfabetisnya. Entri tambahan tersedia selama sesi aplikasi. Saat aplikasi dimulai ulang, daftar kembali ke tiga entri awal.

Jalankan `flutter test test/education_list_test.dart` untuk menguji daftar awal, filter kosong, kombinasi filter dan urutan, serta masa simpan entri baru.

## Teknologi dan dependensi

- **Flutter** untuk membangun antarmuka aplikasi multiplatform.
- **Dart** sebagai bahasa pemrograman.
- **Material Design 3** untuk sistem tema dan komponen UI.
- `material_ui: ^1.11.1` untuk komponen Material yang diimpor oleh layar aplikasi.
- `cupertino_icons: ^1.0.8` sebagai dependensi ikon.
- `flutter_test` untuk widget testing.
- `flutter_lints: ^6.0.0` untuk aturan analisis/lint Dart.

Versi SDK Dart yang dideklarasikan proyek pada `pubspec.yaml` adalah `^3.13.7`. Gunakan Flutter SDK yang menyertakan versi Dart yang memenuhi constraintnya.

## Struktur proyek

| Lokasi | Tanggung jawab |
|---|---|
| [lib/main.dart](lib/main.dart) | Menyiapkan tema dan beranda. `_MyAppState` menyimpan entri pendidikan selama sesi aplikasi. |
| [lib/screens/menu.dart](lib/screens/menu.dart) dan [lib/widgets/project_card.dart](lib/widgets/project_card.dart) | Menampilkan profil, kartu menu, dan ringkasan portofolio. |
| [lib/widgets/left_drawer.dart](lib/widgets/left_drawer.dart) | Menampilkan tujuan yang sama di setiap layar dan mengatur riwayat navigasi. |
| [lib/screens/project_form.dart](lib/screens/project_form.dart) | Menangani formulir proyek dari Tutorial 09. |
| [lib/screens/education_form.dart](lib/screens/education_form.dart) dan [lib/validation/education_validators.dart](lib/validation/education_validators.dart) | Memisahkan isian dan dialog dari aturan teks dan tahun. |
| [lib/models/education.dart](lib/models/education.dart) dan [lib/models/education_history.dart](lib/models/education_history.dart) | Mendefinisikan model, lima jenjang, data awal, dan akses ke riwayat dari tiap layar. |
| [lib/screens/education_list.dart](lib/screens/education_list.dart) | Menyaring riwayat lalu mengurutkan salinannya untuk ditampilkan sebagai kartu. |
| [test/](test/) | Berisi tes widget, tes validator, dan fungsi bantu navigasi. |

## Persiapan dan menjalankan aplikasi

### Prasyarat

1. Pasang Flutter SDK dan pastikan perintah `flutter` tersedia di terminal.
2. Pasang editor seperti Visual Studio Code atau Android Studio.
3. Siapkan emulator Android/iOS atau perangkat fisik yang telah terhubung. Untuk menjalankan target lain, siapkan toolchain platform yang sesuai.

Periksa instalasi Flutter dengan:

```bash
flutter --version
flutter doctor
```

### Instalasi dependensi

Buka terminal di root folder `myportofolio_mobile`, lalu jalankan:

```bash
flutter pub get
```

### Menjalankan aplikasi

```bash
flutter run
```

Untuk menjalankan versi web di Chrome, gunakan `flutter run -d chrome`. Perintah `flutter devices` menampilkan target yang terdeteksi.

## Pengujian dan analisis kode

Dari folder proyek, jalankan:

```sh
flutter analyze
flutter test
```

Pada **23 November 2026**, analisis kode selesai dengan `No issues found!` dan **17 dari 17 tes lulus** pada implementasi `315af74`. Pemeriksaan menggunakan dependensi lokal dengan opsi `--no-pub`.

| Berkas | Tes | Perilaku yang diperiksa |
|---|---:|---|
| [widget_test.dart](test/widget_test.dart) | 5 | Profil dan kartu aksi, umpan balik, formulir proyek, serta ringkasan portofolio. |
| [education_validators_test.dart](test/education_validators_test.dart) | 4 | Nama sekolah setelah markup dibersihkan, batas 255 karakter Unicode, batas tahun, serta hubungan tahun masuk dan lulus. |
| [education_form_test.dart](test/education_form_test.dart) | 6 | Dua jalur masuk dan kembali ke beranda, pesan kesalahan, enam nilai ringkasan, serta tombol Simpan pada simulasi layar 320 × 568 dengan papan ketik terbuka. |
| [education_list_test.dart](test/education_list_test.dart) | 2 | Urutan awal, jenjang kosong, kombinasi filter dan urutan untuk dua SMA, serta masa simpan entri. |

**Langkah uji manual di Chrome atau ponsel**

1. Buka **Tambah Pendidikan** dari kartu beranda. Tekan **Simpan** saat isian kosong. Nama sekolah dan tahun masuk menampilkan pesan pada kolom masing-masing.
2. Isi sekolah **SMA Melati**, jenjang **SMA/SMK**, tahun masuk **2020**, dan tahun lulus **2019**. Tekan **Simpan**. Perbaiki tahun lulus menjadi **2023**, simpan lagi, lalu cocokkan nilai di dialog. **Tutup** mengembalikan pengguna ke formulir dengan isian yang masih terlihat.
3. Buka **Daftar Pendidikan** lewat drawer. Pilih **SMA/SMK**, lalu ubah urutan. Bandingkan posisi **SMA Melati (2020)** dan **SMAK PENABUR Bintaro Jaya (2022)**. Pilih **S2** pada sesi yang hanya berisi data awal dan contoh tadi untuk melihat pesan daftar kosong.
4. Di Chrome, buka formulir lewat drawer, lalu pilih **Home** dari drawer formulir untuk kembali ke beranda. Di ponsel, buka formulir dari kartu dan coba tombol kembali perangkat. Buka lagi formulir, fokuskan kolom tahun, lalu gulir dan tekan **Simpan** saat papan ketik terbuka.

Hasil 17 tes di atas berasal dari pengujian otomatis. Langkah manual ini dapat dipakai untuk demonstrasi. Hasil uji langsung oleh pemilik pada browser atau perangkat fisik belum tercatat.

## Catatan implementasi

Isian yang sedang diketik berada di `_EducationFormPageState`. Setelah validasi berhasil, `EducationHistory.of(context).add(education)` meneruskan satu objek `Education` ke `_MyAppState`. Karena pemilik daftar berada di atas `MaterialApp`, berpindah rute tidak menghapus entri. Filter dan urutan berada di `_EducationListPageState`, sehingga mengubah urutan tampilan tidak mengubah data sesi.

### Model dan isian pendidikan

Saya memilih riwayat pendidikan karena tiap entri portofolio mempunyai jenjang dan periode yang bisa dibandingkan. Formulir Flutter mengikuti enam atribut `Education` di aplikasi Django. `EducationFormPage` menggunakan `StatefulWidget` untuk menyimpan lima pengendali teks dan satu pilihan jenjang. Semua isian berada di dalam satu `Form`. Setelah validasi berhasil, aplikasi menyimpan objek `Education` dalam riwayat sesi dan menampilkan keenam nilainya di `AlertDialog`.

| Atribut web | Isian Flutter | Aturan |
|---|---|---|
| `nama_sekolah` | Nama Sekolah / Universitas | Wajib, maksimal 255 karakter. Spasi atau tag HTML saja ditolak. |
| `tingkat` | Tingkat Pendidikan | Dropdown SMP, SMA/SMK, S1, S2, atau S3. Pilihan awal S1. |
| `jurusan` | Jurusan | Opsional, maksimal 255 karakter. |
| `tahun_masuk` | Tahun Masuk | Wajib, bilangan bulat dari 1900 hingga 2100. |
| `tahun_lulus` | Tahun Lulus | Opsional, dalam rentang yang sama. Boleh sama dengan tahun masuk. Jika lebih awal, pesan kesalahan muncul pada kolom ini. |
| `deskripsi` | Deskripsi Pendidikan | Teks beberapa baris, opsional. |

## Progres pengerjaan

| Pekan | Tanggal | Commit | Hasil |
|---|---|---|---|
| 16–22 November | 18 Nov | `3f6aeca` | Tutorial 09 menjadi dasar formulir proyek dan drawer. |
| 16–22 November | 21 Nov | `dd71e2f` | Model, validator, dan formulir pendidikan dengan dialog ringkasan. |
| 16–22 November | 21 Nov | `614627d` | Kartu beranda dan drawer terhubung ke formulir. |
| 16–22 November | 22 Nov | `429388d` | Tes navigasi, validasi, dialog, dan layar sempit. |
| 16–22 November | 22 Nov | `315af74` | Daftar pendidikan tersaring dan terurut dengan penyimpanan selama sesi. |
| 23–29 November | 23 Nov | Dokumentasi | Refleksi, log penggunaan AI, dan pemeriksaan ulang seluruh suite tes. |


## Refleksi tugas individu

### Tugas 8

1. **Apa perbedaan `Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`? Bagaimana kartu membuka formulir dan bagaimana Home membawa pengguna kembali?**

   Kartu **Tambah Pendidikan** memakai `Navigator.push()` untuk menaruh `EducationFormPage` di atas beranda. Beranda tetap berada di bawahnya, sehingga tombol kembali perangkat membuka beranda semula. `pushReplacement()` mengganti rute teratas. Saya memakainya ketika pengguna berpindah lewat drawer dari satu halaman sekunder ke halaman lain, misalnya dari formulir ke daftar. `pop()` menutup rute atau lapisan teratas. Contohnya, **Tutup** pada dialog memanggil `Navigator.pop(context)` sehingga pengguna melihat kembali formulir beserta isinya.

   Untuk **Home**, `LeftDrawer` terlebih dahulu memanggil `navigator.pop()` untuk menutup drawer. Jika pengguna berada di halaman lain, `popUntil((route) => route.isFirst)` melepas rute sampai beranda yang sudah ada terlihat kembali. [Kartu beranda](lib/screens/menu.dart) · [Navigasi drawer](lib/widgets/left_drawer.dart)

2. **Bagaimana `Scaffold`, `AppBar`, dan `Drawer` menjaga konsistensi halaman? Di mana warna tema yang sama digunakan?**

   Setiap layar memakai `Scaffold` sebagai kerangka. Properti `appBar` menempatkan judul di atas, `drawer` menampilkan `LeftDrawer` dengan tujuan yang sama, dan `body` berisi konten khusus layar tersebut. Pengguna yang berpindah dari beranda ke formulir tetap menemukan **Home** di tempat yang sama. Latar app bar beranda, formulir pendidikan, dan daftar pendidikan mengambil warna `primary` dari tema yang dibentuk dengan `ColorScheme.fromSeed(seedColor: Colors.indigo, ...)`. Pada kedua layar pendidikan, warna teks dan ikon berasal dari `onPrimary`. [Tema](lib/main.dart) · [Beranda](lib/screens/menu.dart) · [Formulir](lib/screens/education_form.dart) · [Daftar](lib/screens/education_list.dart)

3. **Mengapa formulir memakai susunan ini? Bagaimana jarak dan pengguliran membantu saat ruang layar terbatas?**

   Keenam isian dan tombol **Simpan** disusun dalam satu `Column` agar pengguna bisa membaca dari atas ke bawah. Padding 16 piksel logis di tepi dan `Column.spacing` sebesar 16 memberi jarak antara kontrol, termasuk ketika pesan kesalahan menambah tinggi isian. `ConstrainedBox` membatasi lebar formulir hingga 560 piksel logis di layar lebar. Saat papan ketik memperkecil area yang terlihat, `SingleChildScrollView` memungkinkan pengguna menggulir sampai **Simpan**. Tes pada layar 320 × 568 memeriksa posisi tombol di atas papan ketik dan menekannya sampai ringkasan terbuka. [Tata letak](lib/screens/education_form.dart) · [Tes layar sempit](test/education_form_test.dart)

4. **Apa peran `GlobalKey<FormState>`, `validator`, dan `validate()` saat Simpan ditekan? Mengapa pemilihan jenis input belum cukup?**

   `_formKey` menghubungkan tombol **Simpan** ke `FormState` milik formulir. Di `_submit()`, `_formKey.currentState!.validate()` menjalankan validator yang terpasang pada setiap kolom. Validator mengembalikan pesan untuk nilai yang salah dan `null` untuk nilai yang diterima. Jika ada kesalahan, Flutter menampilkan pesan pada kolom terkait dan `_submit()` berhenti. Setelah semua kolom lolos, aplikasi membuat objek `Education`, menyimpannya untuk sesi berjalan, lalu membuka dialog ringkasan.

   Contohnya, jika tahun masuk **2020** dan tahun lulus **2019**, kedua nilai berupa bilangan bulat dalam rentang yang diizinkan. Namun, validator **Tahun Lulus** membaca kedua tahun dan menolak **2019** karena pendidikan belum dimulai saat itu. `TextInputType.number` hanya memilih tata letak papan ketik. Angka tetap dapat ditempel, dan papan ketik tidak memeriksa rentang maupun hubungan antarkolom. [Alur Simpan](lib/screens/education_form.dart) · [Aturan validasi](lib/validation/education_validators.dart) · [Tes validator](test/education_validators_test.dart)

## Tugas 7

### 1. Jelaskan apa yang dimaksud dengan widget tree pada Flutter dan bagaimana hubungan induk-anak (parent-child) bekerja antar-widget!

Widget tree adalah struktur hierarkis yang menggambarkan bagaimana widget-widget disusun untuk membentuk antarmuka Flutter. Setiap widget dapat memiliki satu atau beberapa child, sedangkan widget yang menaunginya disebut parent. Parent menentukan bagaimana child ditempatkan, diukur, diberi batasan, atau menerima konfigurasi. Flutter menyusun antarmuka dengan menggabungkan widget-widget kecil menjadi struktur yang lebih besar.

Pada aplikasi ini, `MyApp` mengembalikan `MaterialApp`, lalu `MaterialApp` menampilkan `MyHomePage` melalui properti `home`. Di dalam `MyHomePage`, `Scaffold` menjadi kerangka halaman yang memiliki `AppBar` dan body. Body berisi `SafeArea`, `SingleChildScrollView`, `Padding`, dan `Column`. `Column` kemudian memiliki beberapa child seperti `Row` untuk tiga `InfoCard`, teks sambutan, dan `LayoutBuilder` yang membangun grid `ItemCard`. Dengan susunan tersebut, perubahan pada parent dapat memengaruhi tata letak child tanpa setiap child harus mengatur keseluruhan halaman sendiri.

### 2. Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!

Widget pada aplikasi dikelompokkan berdasarkan perannya sebagai berikut.

**Widget aplikasi dan struktur halaman:**

- `MyApp`: widget khusus yang menjadi pembungkus konfigurasi aplikasi.
- `MaterialApp`: menyediakan kerangka aplikasi bergaya Material, tema, dan halaman awal.
- `MyHomePage`: widget khusus untuk menyusun halaman utama portofolio.
- `Scaffold`: menyediakan struktur dasar halaman, termasuk area app bar dan body.
- `AppBar`: menampilkan judul `MyPortfolio` di bagian atas halaman.
- `SafeArea`: menjaga konten agar tidak tertutup area sistem seperti notch atau status bar.
- `SingleChildScrollView`: memungkinkan konten halaman digulir secara vertikal.
- `Padding`: memberi jarak di sekeliling child.
- `Column`: menyusun komponen halaman secara vertikal.
- `Row`: menyusun tiga kartu informasi secara horizontal.
- `Expanded`: membagi ruang yang tersedia secara fleksibel di dalam `Row`.
- `SizedBox`: memberi jarak atau ukuran kosong di antara komponen.
- `LayoutBuilder`: membaca constraint lebar yang tersedia untuk menentukan tata letak grid responsif.
- `GridView.builder`: membangun kartu aksi dalam bentuk grid berdasarkan daftar item.
- `Center`: menempatkan ikon dan teks kartu aksi di tengah area kartu.

**Widget informasi, teks, dan tampilan:**

- `InfoCard`: widget khusus yang menampilkan judul dan isi informasi profil.
- `Card`: memberi tampilan kartu pada setiap informasi profil.
- `Text`: menampilkan judul, deskripsi, label, dan konten teks lainnya.
- `Icon`: menampilkan ikon untuk masing-masing aksi dan informasi.
- `Container`: menyediakan area dengan ukuran dan dekorasi, termasuk handle visual di bagian atas bottom sheet.
- `CircleAvatar`: menampilkan ikon avatar pada ringkasan portofolio.
- `ListTile`: menyusun ikon, label, dan nilai informasi dalam satu baris.
- `Wrap`: menyusun chip dan memungkinkan susunannya berpindah baris jika ruang tidak cukup.
- `Chip`: menampilkan label teknologi/topik seperti Flutter, Material 3, dan PBP.

**Widget interaksi dan aksesibilitas:**

- `ItemCard`: widget khusus untuk menampilkan satu kartu aksi portofolio.
- `Semantics`: memberi informasi semantik bahwa kartu merupakan tombol serta menetapkan labelnya.
- `Material`: menyediakan permukaan Material dan warna latar kartu.
- `InkWell`: menangani interaksi tap sekaligus memberikan efek sentuhan Material.
- `SnackBar`: menampilkan umpan balik singkat setelah tiga aksi utama ditekan.
- `FilledButton`: tombol Material terisi yang digunakan untuk menutup bottom sheet melalui konstruktor `FilledButton.icon`.

**Widget bottom sheet:**

- `PortfolioOverviewSheet`: widget khusus yang berisi tampilan ringkasan portofolio.
- `PortfolioDetail`: widget khusus untuk satu baris detail, seperti nama pemilik dan identitas.

Selain widget di atas, kode juga menggunakan beberapa API/kelas pendukung yang bukan widget, misalnya `ThemeData`, `ColorScheme`, `TextStyle`, `BoxDecoration`, `BorderRadius`, `SliverGridDelegateWithFixedCrossAxisCount`, `NeverScrollableScrollPhysics`, model data `ItemHomepage`, dan enum `PortfolioAction`.

### 3. Apa fungsi dari widget MaterialApp? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!

`MaterialApp` merupakan widget tingkat atas yang menyiapkan konfigurasi dasar aplikasi dengan pola desain Material. Widget ini menjadi tempat untuk mengatur hal-hal seperti tema, skema warna, judul aplikasi, routing/navigasi, dan halaman awal. `MaterialApp` juga menyiapkan infrastruktur yang diperlukan oleh banyak komponen Material, sehingga widget di bawahnya dapat menggunakan fitur seperti tema dan navigasi melalui konteks widget.

Pada proyek ini, `MyApp` mengembalikan `MaterialApp` dengan judul `MyPortfolio`, tema yang dibuat dari `ColorScheme.fromSeed`, opsi `useMaterial3: true`, dan `MyHomePage` sebagai `home`. `MaterialApp` sesuai digunakan sebagai root karena seluruh halaman dan komponen Material berada di bawah satu konfigurasi aplikasi yang konsisten.

### 4. Jelaskan perbedaan antara StatelessWidget dan StatefulWidget! Kapan kita sebaiknya memilih StatelessWidget dan kapan harus menggunakan StatefulWidget?

`StatelessWidget` digunakan untuk komponen yang tidak menyimpan state lokal yang berubah selama masa hidup widget. Tampilan dibangun dari konfigurasi/properti yang diterima. Jika input atau konfigurasi dari parent berubah, Flutter dapat membangun ulang widget dengan nilai baru.

`StatefulWidget` digunakan ketika sebuah komponen perlu memiliki state yang dapat berubah, misalnya nilai counter, status pilihan, input form, tab aktif, atau hasil proses yang diperbarui selama widget ditampilkan. Nilai state disimpan dalam objek `State`, dan perubahan state yang memengaruhi UI biasanya diberitahukan menggunakan `setState` atau mekanisme state management lain.

Pada aplikasi ini, `MyHomePage`, `InfoCard`, `ItemCard`, `PortfolioOverviewSheet`, dan `PortfolioDetail` menggunakan `StatelessWidget` karena tidak menyimpan data lokal yang berubah. Daftar kartu serta identitas profil bersifat tetap selama aplikasi berjalan. Tap pada kartu hanya memicu callback yang menampilkan `SnackBar` atau meminta Flutter membuka bottom sheet; pengelolaan tampilan sementara tersebut ditangani oleh mekanisme Flutter, bukan state lokal `MyHomePage`. `StatefulWidget` baru diperlukan jika fitur berikutnya menambahkan, misalnya, form tambah proyek dengan input yang berubah, filter proyek, atau data yang dapat diedit langsung pada halaman.

### 5. Apa itu BuildContext dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode build?

`BuildContext` adalah referensi ke lokasi sebuah widget di dalam widget tree. Melalui context, sebuah widget dapat menemukan informasi atau layanan yang disediakan oleh ancestor (widget induk di atasnya), misalnya tema, navigator, atau scaffold messenger. Karena itu, context penting untuk mengakses konfigurasi dan mekanisme yang mengikuti posisi widget di dalam tree.

Pada proyek ini, `build(BuildContext context)` menggunakan context untuk mengambil warna dan tema melalui `Theme.of(context)`, contohnya saat mengatur warna `AppBar`, gaya teks, dan warna pada `PortfolioOverviewSheet`. Context juga digunakan oleh `ScaffoldMessenger.of(context)` untuk menampilkan `SnackBar`, oleh `showModalBottomSheet` untuk membuka bottom sheet pada navigator yang sesuai, serta oleh `Navigator.of(context).pop()` untuk menutup bottom sheet. Context yang digunakan harus berasal dari bagian tree yang tepat agar ancestor yang dicari memang tersedia.

### 6. Jelaskan konsep hot reload di Flutter dan apa perbedaannya dengan hot restart! Kapan kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart?

**Hot reload** menerapkan perubahan kode Dart ke aplikasi yang sedang berjalan dan membangun ulang bagian UI yang terdampak tanpa menghapus state aplikasi yang sedang aktif. Proses ini mempercepat iterasi tampilan karena developer dapat melihat perubahan tanpa mengulang seluruh alur aplikasi. Secara umum, hot reload tidak menjalankan ulang `main()` dan tidak mengulang `initState()` pada state yang sudah ada.

**Hot restart** memulai ulang bagian aplikasi Dart sehingga state dalam memori direset dan `main()` dijalankan kembali. Berbeda dari hot reload, nilai state sementara yang sedang digunakan tidak dipertahankan. Namun, hot restart tidak sama dengan membangun ulang aplikasi native dari awal.

**Full restart** menghentikan dan menjalankan ulang aplikasi beserta proses build/launch platform yang diperlukan. Full restart diperlukan ketika perubahan menyentuh sisi native atau konfigurasi platform, misalnya kode Kotlin/Swift, konfigurasi Android/iOS, pengaturan Gradle atau CocoaPods, atau integrasi plugin native yang tidak dapat diterapkan hanya dengan hot reload. Setelah menambahkan atau mengubah dependensi, jalankan `flutter pub get`; perubahan plugin/native juga dapat memerlukan full restart.

Dalam praktiknya, gunakan hot reload untuk perubahan UI dan logika Dart biasa. Gunakan hot restart ketika perubahan memerlukan inisialisasi ulang aplikasi atau ketika hot reload tidak menerapkan perubahan yang diharapkan. Gunakan full restart ketika perubahan berada pada lapisan native atau konfigurasi build platform.

## Fitur tambahan/kreativitas

Selain memenuhi persyaratan utama Individual Assignment 7, saya mengembangkan beberapa fitur tambahan untuk meningkatkan interaktivitas, responsivitas, dan struktur kode aplikasi MyPortfolio Mobile.

Kartu Tambahan "Tentang Portofolio"

Saya menambahkan kartu aksi keempat bernama "Tentang Portofolio" dengan warna latar blue-grey. Kartu ini merupakan fitur tambahan di luar tiga tombol utama yang diwajibkan dalam tugas. Penambahan kartu ini memberikan akses kepada pengguna untuk mengenal aplikasi dan informasi pemilik portofolio lebih lanjut.

Bottom Sheet Interaktif

Ketika pengguna menekan kartu "Tentang Portofolio", aplikasi menampilkan Bottom Sheet yang berisi ringkasan aplikasi, identitas pemilik portofolio, serta informasi teknologi yang berkaitan dengan pengembangan aplikasi. Saya juga menambahkan tombol "Tutup" agar pengguna dapat menutup Bottom Sheet dan kembali ke halaman utama tanpa harus berpindah halaman.

Struktur Aksi yang Modular

Saya menerapkan struktur kode yang lebih modular dengan menggunakan enum PortfolioAction untuk menentukan jenis aksi setiap kartu. Selain itu, widget ItemCard menerima callback melalui parameter onTap, sehingga logika interaksi dapat dipisahkan dari tampilan kartu. Saya juga memisahkan tampilan Bottom Sheet ke dalam widget khusus agar kode lebih mudah dibaca, dikelola, dan dikembangkan.

Grid Responsif

Saya mengimplementasikan tampilan menu menggunakan LayoutBuilder agar susunan kartu dapat menyesuaikan ukuran layar perangkat. Pada layar mobile, kartu ditampilkan dalam dua kolom, sedangkan pada layar yang lebih lebar, kartu ditampilkan dalam empat kolom. Dengan demikian, tampilan aplikasi tetap terorganisasi pada berbagai ukuran layar.

Pengujian Widget untuk Bottom Sheet

Saya menambahkan pengujian widget pada widget_test.dart untuk memeriksa interaksi kartu "Tentang Portofolio". Pengujian ini mencakup proses membuka Bottom Sheet, memverifikasi informasi yang ditampilkan, menekan tombol "Tutup", serta memastikan Bottom Sheet berhasil ditutup.

Melalui pengembangan fitur-fitur tambahan tersebut, saya berusaha membuat MyPortfolio Mobile tidak hanya memenuhi kebutuhan dasar tugas, tetapi juga memiliki pengalaman pengguna yang lebih interaktif, tampilan yang responsif, serta struktur kode yang modular dan mudah dikembangkan.

## AI Disclosure

### Tugas 8 — log prompting dan evaluasi

Saya menggunakan ChatGPT (OpenAI) untuk membaca kebutuhan tugas, membandingkan model Django dengan Flutter, menyusun dan menerapkan patch, menulis tes, serta membantu menyusun refleksi dan dokumentasi. Berikut ringkasan percakapan yang menghasilkan keputusan proyek.

| Tahap | Permintaan atau keputusan saya | Hasil yang dapat diperiksa |
|---|---|---|
| Formulir | Saya meminta Patch 1 untuk riwayat pendidikan mengikuti model web. | Enam isian dan aturan tahun ada di model, formulir, dan validator. Ketika AI sempat menilai Patch 1 belum selesai karena menu belum terhubung, saya menunjukkan kembali pembagian patch. Navigasi kemudian diperiksa sebagai Patch 2. |
| Navigasi dan tes | Saya mengizinkan perubahan langsung untuk Patch 2 dan 3, serta mempertahankan commit dan push sebagai pekerjaan saya. | Kartu dan drawer membuka formulir. Tes memeriksa jalur kembali, kesalahan isian, dialog, dan tombol Simpan ketika papan ketik terbuka. |
| Fitur ekstra | Saya memilih daftar kartu dengan filter jenjang dan urutan tahun masuk sebagai pengganti usulan linimasa. | Pengujian memakai dua sekolah SMA/SMK dengan tahun masuk berbeda. Hasilnya menunjukkan bahwa filter tetap berlaku saat urutan dibalik. |
| Dokumentasi | Saya meminta Patch 5 diterapkan pada repositori yang sudah memuat empat patch sebelumnya. | README merujuk ke kode dan commit yang ada. Hasil 17 tes dan analisis dicatat setelah dijalankan ulang. |

Dua koreksi implementasi berasal dari pengujian. Header drawer sempat melampaui ruangnya, sehingga tinggi header dibuat mengikuti isi. Saat alur beranda diuji pada lebar 320 pixel, label kartu juga melampaui ruang vertikal. Grid kemudian memakai sel persegi agar label memiliki ruang. Perbaikan kode dan pemeriksaan otomatis tersebut dibantu AI. Keputusan mengganti fitur ekstra serta pembagian tanggung jawab commit dan push berasal dari saya sendiri.

### Catatan penggunaan AI pada Tugas 7

AI digunakan sebagai alat bantu selama pengerjaan, bukan sebagai pengganti pemahaman, keputusan, atau tanggung jawab pengembang. Informasi berikut menjelaskan penggunaan AI pada tugas ini secara spesifik.

#### Tools yang digunakan

- **ChatGPT (OpenAI):** membantu membaca instruksi dan rubrik dari PDF, meninjau struktur serta kode proyek Flutter, menyarankan pembagian pengerjaan, membantu menyiapkan patch kode dan widget test pada tahap sebelumnya, serta membantu menyusun dokumentasi dan jawaban reflektif pada README ini.

#### Strategi prompting

Proses bantuan AI dilakukan secara bertahap dan berbasis konteks proyek:

1. Memberikan dokumen tugas beserta rubrik penilaian agar AI memahami kriteria wajib dan kriteria nilai tertinggi.
2. Memberikan arsip proyek agar saran dan dokumentasi mengacu pada file, nama widget, identitas, dan alur kode yang benar-benar digunakan.
3. Meminta analisis struktur terlebih dahulu sebelum meminta perubahan, serta menetapkan batasan agar file proyek tidak diubah tanpa persetujuan.
4. Memecah pekerjaan menjadi patch terpisah untuk fitur utama, pengujian, fitur ekstra, dan dokumentasi agar perubahan dapat ditinjau dan di-commit secara bertahap.

#### Bagian yang dibantu AI

- Menguraikan persyaratan tugas dan menghubungkannya dengan struktur proyek.
- Membantu merancang dan menyiapkan perubahan kartu aksi, model data item, warna kartu, serta umpan balik `SnackBar`.
- Membantu menyiapkan widget test untuk tampilan profil, warna kartu, interaksi, dan bottom sheet.
- Membantu menyiapkan fitur ekstra bottom sheet `Tentang Portofolio`.
- Membantu menyusun uraian struktur aplikasi, enam jawaban reflektif, instruksi setup, catatan progres, dan bagian AI disclosure ini.

#### Evaluasi kritis atas keterbatasan AI dan tanggung jawab pengembang

AI dapat menghasilkan kode atau penjelasan yang tampak masuk akal tetapi belum tentu cocok dengan versi SDK, struktur proyek, atau perilaku aplikasi pada perangkat sebenarnya. AI juga dapat salah menafsirkan requirement, mengasumsikan fitur telah berjalan padahal baru berupa contoh interaksi, atau menyatakan pengujian berhasil tanpa benar-benar menjalankannya. Karena itu, hasil AI tidak langsung dianggap benar dan tetap perlu dibandingkan dengan kode serta rubrik tugas.

Beberapa keputusan dan pemeriksaan yang menjadi tanggung jawab pengembang:

- Mengintegrasikan hasil patch ke repositori secara bertahap dalam commit yang terpisah, bukan menyerahkan akses commit/push kepada AI.
- Menggunakan identitas pemilik portofolio sendiri (`2506587150`, `Adriel Raynard Davis Sihotang`, dan `PBP B`), bukannya malah membiarkan data contoh tutorial tetap digunakan. Keakuratan data ini tetap harus dipastikan oleh pemilik sebelum pengumpulan.
- Memilih fitur tambahan yang masih relevan dengan konteks portofolio, yaitu ringkasan profil dalam bottom sheet, tanpa mengubah fokus tugas menjadi aplikasi CRUD atau autentikasi.
- Menjaga dokumentasi agar tidak melebih-lebihkan kemampuan aplikasi: tiga aksi utama saat ini menampilkan `SnackBar`, bukan benar-benar mengelola data proyek atau melakukan logout.
- Menjalankan `flutter analyze`, `flutter test`, serta uji manual pada emulator/perangkat sebelum pengumpulan. Hasil validasi harus berasal dari eksekusi lokal pengembang; dokumentasi ini tidak mengarang hasil pengujian yang belum dikonfirmasi.

AI membantu mempercepat eksplorasi dan penyusunan solusi, tetapi keputusan akhir, pemahaman kode, pemeriksaan hasil, dan tanggung jawab atas isi repositori tetap berada pada pengembang.

## Referensi

- [Flutter documentation](https://docs.flutter.dev/)
- [Flutter API — Navigator.push](https://api.flutter.dev/flutter/widgets/Navigator/push.html)
- [Flutter API — Navigator.pushReplacement](https://api.flutter.dev/flutter/widgets/Navigator/pushReplacement.html)
- [Flutter Cookbook — Build a form with validation](https://docs.flutter.dev/cookbook/forms/validation)
- [Flutter: Hot reload](https://docs.flutter.dev/tools/hot-reload)
- [Dart documentation](https://dart.dev/guides)
