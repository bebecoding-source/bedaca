# Aplikasi Browser Ujian Online

Aplikasi Flutter yang lengkap untuk menyelenggarakan ujian online dengan fitur-fitur modern dan user-friendly.

## 🎯 Fitur Utama

### 1. **Autentikasi Peserta**

- Login dengan ID Peserta dan Nama Lengkap
- Validasi input peserta

### 2. **Daftar Ujian**

- Menampilkan semua ujian yang tersedia
- Informasi durasi dan jumlah soal untuk setiap ujian
- Status publikasi ujian

### 3. **Interface Pengerjaan Ujian**

- **Timer Otomatis**: Menghitung mundur waktu pengerjaan ujian
- **Indikator Waktu Kritis**: Alert visual saat tersisa 5 menit
- **Progress Bar**: Menampilkan progres jawaban soal
- **Statistik Real-time**: Jumlah soal terjawab vs belum terjawab

### 4. **Tipe-Tipe Soal**

- **Pilihan Ganda**: Multiple choice dengan 4 pilihan
- **Benar/Salah**: True or False questions
- **Essay**: Soal uraian untuk jawaban panjang

### 5. **Navigasi Soal**

- Tombol Sebelumnya/Selanjutnya untuk navigasi
- Navigasi cepat ke soal spesifik melalui sidebar
- Penanda jawaban belum terjawab

### 6. **Fitur Keamanan**

- Konfirmasi saat keluar ujian
- Dialog konfirmasi sebelum submit
- Pencegahan keluar dari ujian secara tidak sengaja

### 7. **Hasil Ujian**

- Skor persentase otomatis
- Status Lulus/Belum Lulus (passing score: 70%)
- Statistik lengkap:
    - Nama peserta
    - ID peserta
    - Waktu pengerjaan
    - Jumlah soal terjawab
    - Tanggal ujian
- Ulasan detail untuk setiap soal
- Jawaban benar dan jawaban peserta ditampilkan

## 📁 Struktur Project

```
lib/
├── main.dart                 # Entry point aplikasi
├── models/                   # Data models
│   ├── question.dart        # Model pertanyaan
│   ├── exam.dart            # Model ujian
│   ├── exam_session.dart    # Model sesi ujian
│   └── index.dart           # Exports
├── services/                # Business logic
│   └── exam_service.dart    # Service untuk mengambil data ujian
├── providers/               # State management
│   ├── exam_session_provider.dart  # Provider untuk sesi ujian
│   └── index.dart          # Exports
├── screens/                 # UI Screens
│   ├── home_screen.dart            # Layar login/depan
│   ├── exam_list_screen.dart       # Daftar ujian
│   ├── exam_taking_screen.dart     # Interface pengerjaan ujian
│   ├── results_screen.dart         # Hasil ujian
│   └── index.dart          # Exports
└── widgets/                 # Reusable widgets
    ├── timer_widget.dart           # Widget timer
    ├── question_options_widget.dart # Widget pilihan ganda
    ├── true_or_false_widget.dart   # Widget benar/salah
    ├── essay_question_widget.dart  # Widget essay
    └── index.dart          # Exports
```

## 🚀 Cara Menjalankan

### Prasyarat

- Flutter SDK 3.11.0 atau lebih tinggi
- Dart SDK

### Instalasi Dependencies

```bash
cd bedaca
flutter pub get
```

### Menjalankan Aplikasi

```bash
flutter run
```

### Build Release

```bash
# Android
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

## 📱 Screenshots Fitur

### 1. Layar Login/Beranda

- Form input ID Peserta dan Nama
- Design gradient yang menarik
- Validasi input real-time

### 2. Daftar Ujian

- Card yang informatif untuk setiap ujian
- Menampilkan durasi dan jumlah soal
- Tombol "Mulai Ujian" untuk memulai

### 3. Layar Pengerjaan Ujian

- Timer countdown dengan alert visual
- Progress bar pengerjaan
- Tombol navigasi soal (Sebelumnya/Selanjutnya)
- Tombol Selesai untuk submit ujian

### 4. Hasil Ujian

- Skor besar dan status Lulus/Belum Lulus
- Tab Ringkasan dan Detail Jawaban
- Statistik lengkap
- Navigasi kembali ke daftar ujian atau beranda

## 🔧 Customization

### Menambah Data Ujian

Edit file `lib/services/exam_service.dart` dan modifikasi metode `getSampleExams()`.

### Mengubah Tema

Edit bagian `theme` di `lib/main.dart`:

```dart
theme: ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue, // Ubah warna di sini
  ),
)
```

### Mengubah Passing Score

Di `lib/screens/results_screen.dart`, ubah nilai di:

```dart
score >= 70  // Ubah 70 dengan nilai yang diinginkan
```

## 📊 Alur Aplikasi

```
Home Screen
    ↓
    Input ID & Nama
    ↓
Exam List Screen
    ↓
    Pilih Ujian
    ↓
Exam Taking Screen
    ↓
    Jawab Soal (dengan timer)
    ↓
    Selesaikan ujian
    ↓
Results Screen
    ↓
    Lihat Hasil & Detail Jawaban
    ↓
    Kembali ke Ujian Berikutnya atau Beranda
```

## 🎨 Design Pattern

- **Provider Pattern**: Untuk state management ujian
- **ChangeNotifier**: Untuk reactive updates
- **Separation of Concerns**: Models, Services, Providers, dan UI terpisah
- **Reusable Widgets**: Widgets yang dapat digunakan kembali

## 📝 Catatan

### Data Demo

Aplikasi ini menggunakan dummy data untuk demonstrasi. Untuk production, ubah `ExamService` untuk mengambil data dari backend API:

```dart
static Future<List<Exam>> getAllExamsAsync() async {
  final response = await http.get(Uri.parse('https://api.example.com/exams'));
  // Process response...
}
```

### Sinkronisasi Jawaban

Jawaban peserta disimpan secara real-time di memory. Untuk persistence, implementasikan local storage menggunakan `shared_preferences` atau `hive`.

## 🔐 Keamanan

Fitur keamanan saat ini:

- Validasi input peserta
- Pencegahan keluar ujian secara tidak sengaja
- Konfirmasi submit ujian

Untuk production, tambahkan:

- Authentication dengan backend
- Enkripsi data sensif
- API authentication tokens
- Refresh token mechanism

## 📞 Support

Untuk pertanyaan atau laporan bug, silakan hubungi tim development.

---

**Versi**: 1.0.0  
**Terakhir diupdate**: 4 Maret 2026
