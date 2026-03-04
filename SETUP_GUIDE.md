# 🔧 Panduan Setup Lingkungan Pengembangan

## Prasyarat

### System Requirements

- **OS**: Windows 10+, macOS 10.14+, Linux (Ubuntu 20.04+)
- **RAM**: Minimal 4GB (8GB recommended)
- **Disk**: Minimal 5GB free space
- **Java**: JDK 11 atau lebih tinggi (untuk Android)

## 1️⃣ Instalasi Flutter SDK

### Windows

1. **Download Flutter SDK**
    - Kunjungi https://flutter.dev/docs/get-started/install/windows
    - Download file `flutter_windows_3.x.x-stable.zip` (gunakan versi terbaru)

2. **Extract File**

    ```bash
    # Misalnya extract ke C:\flutter
    # Sesuaikan path sesuai preferensi
    ```

3. **Set Environment Variables**
    - Buka `System Properties` → `Environment Variables`
    - Tambahkan `C:\flutter\bin` ke `PATH`
    - Restart terminal/VS Code

4. **Verify Installation**
    ```bash
    flutter --version
    flutter doctor
    ```

### macOS

1. **Download Flutter SDK**

    ```bash
    # Download dan extract
    cd ~/development
    git clone https://github.com/flutter/flutter.git -b stable
    export PATH="$PATH:$HOME/development/flutter/bin"
    ```

2. **Add to PATH (permanent)**

    ```bash
    # Edit ~/.zshrc atau ~/.bash_profile
    export PATH="$PATH:/Users/YOUR_USERNAME/development/flutter/bin"
    source ~/.zshrc
    ```

3. **Verify Installation**
    ```bash
    flutter --version
    flutter doctor
    ```

### Linux (Ubuntu)

```bash
# Install dependencies
sudo apt-get update
sudo apt-get install -y curl git unzip xz-utils zip libglu1-mesa

# Download dan extract Flutter
cd ~/development
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.x.x-stable.tar.xz
tar xf flutter_linux_3.x.x-stable.tar.xz

# Add to PATH
echo 'export PATH="$PATH:$HOME/development/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# Verify
flutter --version
```

## 2️⃣ Setup Android Development

### Windows/macOS/Linux

1. **Install Android Studio**
    - Download dari https://developer.android.com/studio
    - Jalankan installer
    - Pilih Standard installation

2. **Setup Android SDK**

    ```bash
    flutter doctor
    # Ikuti instruksi yang muncul
    flutter doctor --android-licenses
    ```

3. **Create Virtual Device (Optional)**
    - Buka Android Studio
    - Tools → Device Manager
    - Create Virtual Device
    - Pilih device dan API level (minimum API 21)

### Verify Android Setup

```bash
flutter doctor
# Pastikan Android toolchain tidak ada error
```

## 3️⃣ Setup iOS Development (macOS Only)

```bash
# Install CocoaPods
sudo gem install cocoapods

# Download iOS components
flutter precache --ios

# Check setup
flutter doctor
```

## 4️⃣ Setup IDE

### VS Code (Recommended)

1. **Install VS Code**
    - https://code.visualstudio.com/

2. **Install Extensions**
    - Buka Extensions (Ctrl+Shift+X / Cmd+Shift+X)
    - Cari dan install:
        - **Flutter** (Dart Code)
        - **Dart** (Dart Code)
        - **Material Icon Theme** (optional)

3. **Create New Project**
    ```bash
    flutter create bedaca
    ```

### Android Studio

1. **Install Android Studio**
    - https://developer.android.com/studio

2. **Install Flutter Plugin**
    - File → Settings → Plugins
    - Cari "Flutter"
    - Install Flutter plugin (akan auto-install Dart)

3. **Create New Project**
    - File → New → New Flutter Project
    - Configure nama project: `bedaca`

## 5️⃣ Clone/Setup Project

### Option A: Clone dari Git

```bash
# Misalnya project sudah ada di git
git clone https://github.com/your-repo/bedaca.git
cd bedaca
```

### Option B: Copy/Paste File yang Sudah Ada

```bash
# Jika sudah memiliki folder bedaca
cd bedaca
```

### Install Dependencies

```bash
flutter pub get
```

## 6️⃣ Verify Setup

```bash
# Check semua requirement
flutter doctor

# Output yang ideal:
# ✓ Flutter (Channel stable, 3.x.x, on Windows 10)
# ✓ Android toolchain
# ✓ VS Code
# ✓ Dart SDK
```

## 7️⃣ Run Project

### Di Android Emulator

```bash
# Pastikan emulator sudah running, atau jalankan:
flutter emulators --launch Pixel_4_API_30

# Kemudian run:
flutter run
```

### Di Device Physical

```bash
# 1. Enable USB Debugging di device
# 2. Koneksi device ke komputer via USB
# 3. Run:
flutter run
```

### Di Web Browser

```bash
flutter run -d chrome
```

### Di Windows

```bash
flutter run -d windows
```

## 🔨 Build Project

### APK (Android)

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release
# Hasil: build/app/outputs/flutter-apk/app-release.apk
```

### AAB (Android App Bundle)

```bash
flutter build appbundle --release
# Hasil: build/app/outputs/bundle/release/app-release.aab
```

### iOS

```bash
# Debug
flutter build ios --debug

# Release
flutter build ios --release
```

### Web

```bash
flutter build web --release
# Hasil: build/web/
```

## 🛠️ Useful Commands

```bash
# Get project info
flutter doctor
flutter doctor -v

# Update packages
flutter pub upgrade
flutter pub upgrade --major-versions

# Clean build
flutter clean

# Run with verbose output
flutter run -v

# Check code analysis
flutter analyze

# Format code
flutter format lib/

# Run tests
flutter test

# Get dart analyzer
dart analyze

# Create app icon (if you install flutter_launcher_icons)
flutter pub get
dart run flutter_launcher_icons
```

## 📂 Project Structure Setelah Setup

```
bedaca/
├── android/              # Android native code
├── ios/                  # iOS native code
├── lib/
│   ├── main.dart        # Entry point
│   ├── models/          # Data models
│   ├── services/        # Business logic
│   ├── providers/       # State management
│   ├── screens/         # UI screens
│   └── widgets/         # Reusable widgets
├── test/                # Test files
├── pubspec.yaml         # Dependencies
├── pubspec.lock         # Lock file
└── README.md            # Documentation
```

## 🆘 Troubleshooting Common Issues

### Error: Android SDK is located at...

**Solution**:

```bash
flutter config --android-sdk /path/to/android/sdk
```

### Error: Java is not installed

**Solution**:

- Download JDK 11 dari https://www.oracle.com/java/technologies/javase-downloads.html
- Set JAVA_HOME environment variable

### Error: Gradle version...

**Solution**:

```bash
flutter clean
rm -rf pubspec.lock
flutter pub get
```

### Port 5037 already in use

**Solution**:

```bash
# Kill existing adb
adb kill-server
flutter run
```

### Emulator won't start

**Solution**:

```bash
# List available emulators
flutter emulators

# Start specific emulator
flutter emulators --launch <emulator_id>

# Or start from Android Studio
# Tools → Device Manager → Launch
```

## 🔐 Security Setup

### Generate Keys untuk Release

```bash
# Windows
keytool -genkey -v -keystore release.keystore -keyalg RSA -keysize 2048 -validity 10000 -alias key

# macOS/Linux
keytool -genkey -v -keystore ~/release.keystore -keyalg RSA -keysize 2048 -validity 10000 -alias key
```

### Configure Signing

Buat file `android/key.properties`:

```properties
storePassword=<password dari keytool>
keyPassword=<password dari keytool>
keyAlias=key
storeFile=/path/to/release.keystore
```

## 📝 Next Steps

1. ✅ Pastikan `flutter doctor` menunjukkan semua green checkmarks
2. ✅ Clone/copy project ke local
3. ✅ Run `flutter pub get`
4. ✅ Run `flutter run` untuk test
5. 👉 Lihat QUICK_START.md untuk menjalankan aplikasi

## 📚 Resources

- **Official Flutter Docs**: https://flutter.dev/docs
- **Dart Docs**: https://dart.dev/guides
- **Flutter Community**: https://flutter.dev/community
- **Stack Overflow**: Tag `flutter` untuk Q&A

---

**Happy Developing!** 🚀

Terakhir diupdate: 4 Maret 2026
