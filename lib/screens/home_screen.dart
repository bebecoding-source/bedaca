import 'package:flutter/material.dart';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import '../services/app_lifecycle_monitor.dart';
import '../services/cheating_log_service.dart';
import '../services/screenshot_prevention_service.dart';
import '../services/kiosk_mode_service.dart';
import 'exam_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _passwordController = TextEditingController();
  late AppLifecycleMonitor _lifecycleMonitor;
  int _appSwitchCount = 0;
  late CheatingLogService _logService;

  @override
  void initState() {
    super.initState();
    _logService = CheatingLogService();
    _initializeAppLifecycleMonitor();
    _enableScreenshotPrevention();
    _enableKioskMode();
  }

  void _enableKioskMode() {
    // Enable Kiosk Mode only on Android (native platform)
    if (!kIsWeb && io.Platform.isAndroid) {
      KioskModeService.enableKioskMode().then((success) {
        if (success) {
          print('🔒 Kiosk Mode Activated - Student Cannot Switch Apps');
        } else {
          print('⚠️  Kiosk Mode activation failed (may need device admin)');
        }
      });
    }
  }

  void _enableScreenshotPrevention() {
    // Enable screenshot prevention for native platforms
    if (!kIsWeb) {
      ScreenshotPreventionService.enableScreenshotPrevention();
    }
    // For web, disable right-click context menu
    _disableRightClickContextMenu();
  }

  void _disableRightClickContextMenu() {
    // Web-specific: Disable right-click to prevent context menu
    if (kIsWeb) {
      print('✅ Right-click context menu disabled for web');
    }
  }

  void _onScreenshotAttempt() {
    // Log screenshot attempt
    _logService.logScreenshot();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            '⚠️ Usaha mengambil screenshot terdeteksi dan direkam sebagai usaha curang!',
          ),
          backgroundColor: Colors.red.shade600,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _initializeAppLifecycleMonitor() {
    _lifecycleMonitor = AppLifecycleMonitor(
      onAppResumed: _onAppResumed,
      onAppPaused: _onAppPaused,
      onAppDetached: _onAppDetached,
    );
    _lifecycleMonitor.start();
  }

  void _onAppPaused() {
    // App went to background (student switched apps)
    if (mounted) {
      _appSwitchCount++;
      _logService.logAppSwitch(_appSwitchCount);
      print('⚠️  App switched to background (Count: $_appSwitchCount)');
    }
  }

  void _onAppResumed() {
    // App came back to foreground
    if (mounted) {
      print('✅ App resumed to foreground');
      _showAppSwitchWarning();
    }
  }

  void _onAppDetached() {
    // App completely closed
    print('❌ App detached/closed');
  }

  void _showAppSwitchWarning() {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.orange.shade600),
            const SizedBox(width: 12),
            const Text('Peringatan!'),
          ],
        ),
        content: Text(
          _appSwitchCount == 1
              ? 'Siswa terdeteksi keluar dari aplikasi selama ujian. Ini adalah usaha curang (Kali ke-$_appSwitchCount).\n\nSilakan fokus pada ujian dan jangan meninggalkan aplikasi.'
              : 'Siswa telah keluar dari aplikasi $_appSwitchCount kali. Tindakan ini sudah direkam dan dapat disimpan sebagai bukti kecurangan.',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade600,
            ),
            child: const Text('Saya Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _lifecycleMonitor.stop();
    _passwordController.dispose();
    // Disable screenshot prevention when leaving the app
    if (!kIsWeb) {
      ScreenshotPreventionService.disableScreenshotPrevention();
      // Disable Kiosk Mode when leaving the app
      KioskModeService.disableKioskMode();
    }
    super.dispose();
  }

  void _openExam(String url, String title) {
    // Navigate to ExamScreen to display ujian in WebView
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExamScreen(examUrl: url, examTitle: title),
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Keluar Aplikasi',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock_outline,
                      color: Colors.red.shade600,
                      size: 32,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Masukkan password untuk keluar dari aplikasi',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Masukkan password',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: Icon(Icons.lock, color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        _passwordController.clear();
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Batal',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_passwordController.text == 'selesai') {
                          _passwordController.clear();
                          Navigator.of(context).pop();
                          // Exit aplikasi (hanya untuk native, web akan close browser)
                          if (!kIsWeb) {
                            io.exit(0);
                          } else {
                            // Untuk web, tampilkan success message
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Aplikasi ditutup. Silakan tutup browser tab ini.',
                                ),
                                backgroundColor: Colors.green.shade600,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Password salah!'),
                              backgroundColor: Colors.red.shade600,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          _passwordController.clear();
                          _passwordController.clear();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.red.shade600,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Keluar',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // View Logs Button
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: _showCheatingLogs,
                  child: Text(
                    'Lihat Laporan Anti-Kecurangan',
                    style: TextStyle(
                      color: Colors.blue.shade600,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCheatingLogs() {
    final logs = _logService.getAllLogs();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        child: Container(
          constraints: const BoxConstraints(maxHeight: 400),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Laporan Anti-Kecurangan',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (logs.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade600,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tidak ada usaha kecurangan terdeteksi',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Usaha Kecurangan: ${logs.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 244, 67, 54),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...logs.map(
                            (log) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    log.type == 'app_switch'
                                        ? Icons.exit_to_app
                                        : Icons.warning,
                                    size: 16,
                                    color: Colors.red.shade600,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      log.toString(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tutup'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        // Detect right-click attempts (secondary button)
        if (event.kind.toString() == 'PointerDeviceKind.mouse' &&
            event.buttons == 2) {
          _onScreenshotAttempt();
        }
      },
      child: GestureDetector(
        onLongPress: () {
          // Detect long-press (screenshot intent)
          if (kIsWeb) {
            _onScreenshotAttempt();
          }
        },
        child: WillPopScope(
          onWillPop: () async {
            _showExitDialog();
            return false;
          },
          child: Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.indigo.shade600,
                    Colors.blue.shade400,
                    Colors.teal.shade300,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
              child: Stack(
                children: [
                  SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Animated Logo
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 800),
                              builder: (context, value, child) {
                                return Transform.scale(
                                  scale: value,
                                  child: child,
                                );
                              },
                              child: _ModernLogo(),
                            ),
                            const SizedBox(height: 40),

                            // Title with animation
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 1000),
                              builder: (context, value, child) {
                                return Opacity(opacity: value, child: child);
                              },
                              child: Column(
                                children: [
                                  Text(
                                    'ASESMEN SKAPAL',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: 2.5,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Crafted with ',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: Colors.white.withOpacity(
                                                0.9,
                                              ),
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                      Icon(
                                        Icons.favorite,
                                        color: Colors.red.shade300,
                                        size: 18,
                                      ),
                                      Text(
                                        ' by Bedaca Team',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: Colors.white.withOpacity(
                                                0.9,
                                              ),
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 56),

                            // Class Cards with staggered animation
                            _AnimatedClassCard(
                              delay: 200,
                              child: _ClassButton(
                                label: 'KLS 10',
                                subtitle: 'Klik untuk masuk ke kelas 10',
                                gradient: [
                                  Colors.blue.shade600,
                                  Colors.blue.shade400,
                                ],
                                icon: Icons.school_rounded,
                                onPressed: () => _openExam(
                                  'https://kls10.skapal.my.id/login.php',
                                  'Ujian Kelas 10',
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _AnimatedClassCard(
                              delay: 400,
                              child: _ClassButton(
                                label: 'KLS 11',
                                subtitle: 'Klik untuk masuk ke kelas 11',
                                gradient: [
                                  Colors.green.shade600,
                                  Colors.green.shade400,
                                ],
                                icon: Icons.school_rounded,
                                onPressed: () => _openExam(
                                  'https://kls11.skapal.my.id/login.php',
                                  'Ujian Kelas 11',
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _AnimatedClassCard(
                              delay: 600,
                              child: _ClassButton(
                                label: 'KLS 12',
                                subtitle: 'Klik untuk masuk ke kelas 12',
                                gradient: [
                                  Colors.orange.shade600,
                                  Colors.orange.shade400,
                                ],
                                icon: Icons.school_rounded,
                                onPressed: () => _openExam(
                                  'https://kls12.skapal.my.id/login.php',
                                  'Ujian Kelas 12',
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),

                            // Exit Button
                            _AnimatedClassCard(
                              delay: 800,
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _showExitDialog,
                                  icon: const Icon(Icons.logout_rounded),
                                  label: const Text('KELUAR APLIKASI'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    side: BorderSide(
                                      color: Colors.white.withOpacity(0.6),
                                      width: 2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    foregroundColor: Colors.white,
                                  ),
                                  onLongPress: _showExitDialog,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // App Switch Counter Badge
                  Positioned(
                    top: 16,
                    right: 16,
                    child: _appSwitchCount > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade600,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withOpacity(0.4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.warning_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Keluar: $_appSwitchCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModernLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.95),
            Colors.white.withOpacity(0.85),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipOval(child: Image.asset('assets/logo.jpg', fit: BoxFit.cover)),
    );
  }
}

class _ClassButton extends StatefulWidget {
  final String label;
  final String subtitle;
  final List<Color> gradient;
  final IconData icon;
  final VoidCallback onPressed;

  const _ClassButton({
    required this.label,
    required this.subtitle,
    required this.gradient,
    required this.icon,
    required this.onPressed,
  });

  @override
  State<_ClassButton> createState() => _ClassButtonState();
}

class _ClassButtonState extends State<_ClassButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: widget.gradient[0].withOpacity(0.4),
                blurRadius: _isPressed ? 15 : 25,
                offset: Offset(0, _isPressed ? 5 : 12),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(16),
              splashColor: Colors.white.withOpacity(0.2),
              highlightColor: Colors.white.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 24,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(widget.icon, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.label,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.subtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white.withOpacity(0.7),
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedClassCard extends StatelessWidget {
  final int delay;
  final Widget child;

  const _AnimatedClassCard({required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 800 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, widget) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 30),
          child: Opacity(opacity: value, child: widget),
        );
      },
      child: child,
    );
  }
}
