# ⚡ Panduan Cepat - Mulai Gunakan Aplikasi Ujian Online

## 📋 Kebutuhan Sistem

- **Flutter SDK**: 3.11.0 atau lebih tinggi
- **Dart SDK**: Termasuk dalam Flutter SDK
- **Android Studio** atau **VS Code** (untuk development)
- **Emulator** atau **Device fisik** (untuk testing)

## 🚀 Instalasi Cepat

### 1. Clone atau Download Aplikasi

```bash
# Jika sudah ada di folder
cd bedaca
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run Aplikasi

```bash
flutter run
```

## 📱 Cara Menggunakan Aplikasi

### Layar Pertama - Login

1. Masukkan **ID Peserta** (contoh: `20240001`)
2. Masukkan **Nama Lengkap** (contoh: `Budi Santoso`)
3. Klik tombol **Mulai Ujian**

### Layar Daftar Ujian

- Lihat semua ujian yang tersedia
- Setiap ujian menunjukkan:
    - 📚 Judul dan deskripsi
    - ⏱️ Durasi (dalam menit)
    - ❓ Jumlah soal
- Klik **Mulai Ujian** untuk memulai

### Layar Pengerjaan Ujian

1. **Timer**: Terletak di pojok kanan atas, menghitung mundur
    - Jika kurang dari 5 menit, warna akan berubah merah
2. **Progress Bar**: Menunjukkan soal mana yang sudah dikerjakan
3. **Soal**:
    - Baca pertanyaan dengan cermat
    - Pilih jawaban (tergantung tipe soal):
        - **Pilihan Ganda**: Klik salah satu opsi
        - **Benar/Salah**: Klik tombol Benar atau Salah
        - **Essay**: Ketik jawaban Anda di text box
4. **Navigasi**:
    - Klik **Sebelumnya** untuk soal sebelumnya
    - Klik **Selanjutnya** untuk soal berikutnya
    - Klik **Selesai** untuk submit ujian
5. **Konfirmasi Submit**:
    - Dialog akan muncul untuk konfirmasi
    - Klik **Ya, Selesaikan** untuk submit
    - Ujian akan otomatis submit jika waktu habis

### Layar Hasil Ujian

1. **Skor**:
    - Tampilan besar dengan persentase
    - Status "Selamat!" jika nilai ≥ 70%
    - Status "Perhatian" jika nilai < 70%

2. **Statistik** (Tab Ringkasan):
    - Nama Peserta
    - ID Peserta
    - Waktu Pengerjaan
    - Jumlah Soal Terjawab
    - Nilai Akhir
    - Tanggal Ujian

3. **Detail Jawaban** (Tab Detail Jawaban):
    - Review setiap soal
    - Melihat jawaban Anda
    - Melihat jawaban benar (untuk multiple choice dan true/false)
    - Status jawaban: ✓ Benar atau ✗ Salah

4. **Navigasi Lanjutan**:
    - Klik **Kembali ke Daftar Ujian** untuk mengerjakan ujian lain
    - Klik **Kembali ke Beranda** untuk kembali ke layar login

## ⚠️ Tips Penting

### Sebelum Ujian

- ✅ Pastikan koneksi internet stabil
- ✅ Pastikan device terisi penuh
- ✅ Siapkan waktu yang cukup
- ✅ Matikan notifikasi yang mengganggu

### Saat Ujian

- ✅ Baca soal dengan cermat
- ✅ Gunakan waktu dengan bijak
- ✅ Jangan lupa jawab semua soal
- ✅ Periksa jawaban sebelum submit
- ⚠️ Jangan langsung keluar/close app saat ujian berlangsung

### Perhatian

- 🚫 Ujian tidak bisa di-pause dan dilanjutkan kemudian
- 🚫 Jika keluar sebelum selesai, ujian akan dianggap selesai
- 🚫 Timer akan terus berjalan, tidak peduli Anda sedang jawab atau tidak
- ⏰ Jika waktu habis, ujian akan otomatis ter-submit

## 🆘 Troubleshooting

### Aplikasi Tidak Jalankan

**Problem**: `Error: Unable to locate android SDK`

```bash
# Solution
flutter doctor
flutter doctor --android-licenses
```

### Aplikasi Crash saat Run

**Problem**: `Exception: ... error`

```bash
# Solution
flutter clean
flutter pub get
flutter run -v
```

### Dependencies Error

**Problem**: `version conflict`

```bash
# Solution
flutter pub upgrade
flutter pub get
```

### Timer Tidak Berjalan

**Problem**: Timer berhenti atau melompat-lompat

```bash
# Solution
- Tutup aplikasi lain yang berat
- Restart device
- Hapus cache: flutter clean
```

## 📞 Bantuan Lebih Lanjut

Jika mengalami masalah yang tidak tercantum di atas:

1. Periksa console output (saat running dengan `flutter run -v`)
2. Lihat file logs di storage aplikasi
3. Hubungi tim support dengan screenshot error

## 📱 Platform yang Didukung

Aplikasi ini berjalan di:

- ✅ **Android**: 5.0 (API 21) ke atas
- ✅ **iOS**: 11.0 ke atas
- ✅ **Web**: Chrome, Firefox, Safari
- ✅ **Desktop**: Windows, macOS, Linux (dengan beberapa adaptasi)

## 🔄 Update Aplikasi

```bash
cd bedaca
git pull  # Untuk git repo
flutter pub get
flutter clean  # Optional, untuk clean install
flutter run
```

## 📊 Konfigurasi Exam (untuk Admin)

Untuk menambah/mengubah ujian, edit file `lib/services/exam_service.dart`:

```dart
static List<Exam> getSampleExams() {
  return [
    Exam(
      id: 'exam_unique_id',
      title: 'Nama Ujian',
      description: 'Deskripsi singkat',
      durationInMinutes: 60,  // Durasi dalam menit
      totalQuestions: 10,      // Total soal
      isPublished: true,       // true untuk menampilkan
      createdAt: DateTime.now(),
      questions: [
        // Tambahkan soal di sini
      ],
    ),
  ];
}
```

---

**Selamat menggunakan aplikasi ujian online kami!** 📚👨‍🎓

Terakhir diupdate: 4 Maret 2026
