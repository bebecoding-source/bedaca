import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../services/app_lifecycle_monitor.dart';
import '../services/cheating_log_service.dart';
import '../services/screenshot_prevention_service.dart';
import '../services/kiosk_mode_service.dart';
import '../services/anti_translate_service.dart';
import '../services/audio_notification_service.dart';

class ExamScreen extends StatefulWidget {
  final String examUrl;
  final String examTitle;

  const ExamScreen({super.key, required this.examUrl, required this.examTitle});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> with WidgetsBindingObserver {
  late WebViewController _webViewController;
  late AppLifecycleMonitor _lifecycleMonitor;
  late CheatingLogService _logService;
  late TextEditingController _passwordController;

  int _appSwitchCount = 0;
  bool _isLoadingUrl = true;
  bool _showPassword = false;
  String? _errorMessage;

  // Teacher/Admin password to exit exam
  static const String ADMIN_PASSWORD = 'selesai';

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _logService = CheatingLogService();
    _initializeAppLifecycleMonitor();
    _enableScreenshotPrevention();
    _enableKioskMode();
    _enableAntiTranslate();
    _initializeWebViewController();
  }

  void _initializeWebViewController() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoadingUrl = true;
              _errorMessage = null;
            });
            print('📄 Loading exam page: $url');
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoadingUrl = false;
            });
            print('✅ Exam page loaded successfully');

            // Inject anti-translate JavaScript
            _disableTextSelectionAndCopy();
            _blockTranslateFeatures();

            print('✅ Anti-translate protections activated');
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isLoadingUrl = false;
              _errorMessage = 'Error: ${error.description}';
            });
            print('❌ Web resource error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            // Block translate service URLs
            if (_isTranslateUrl(request.url)) {
              print('⚠️  Blocked translate service: ${request.url}');
              _logService.logDeviceSettings(
                'Usaha mengakses layanan translate: ${request.url}',
              );
              return NavigationDecision.prevent;
            }

            // Allow navigation within the exam domain
            if (request.url.startsWith(widget.examUrl) ||
                request.url.startsWith('https://') ||
                request.url.startsWith('http://')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.examUrl));
  }

  bool _isTranslateUrl(String url) {
    // Block common translate services
    final translateDomains = [
      'translate.google.com',
      'translate.google.',
      'translate.microsoft.com',
      'translation.googleapis.com',
      'bing.com/translator',
      'deepl.com/translator',
      'yandex.com/translate',
      'lingvanex.com',
      'baidu.com/translate',
    ];

    return translateDomains.any((domain) => url.toLowerCase().contains(domain));
  }

  void _disableTextSelectionAndCopy() {
    const String disableTextSelection = '''
      // Disable text selection
      document.body.style.webkitUserSelect = 'none';
      document.body.style.userSelect = 'none';
      document.body.style.msUserSelect = 'none';
      document.body.style.mozUserSelect = 'none';
      
      // Disable copy
      document.oncopy = function(e) {
        e.preventDefault();
        console.log('Copy is disabled');
        return false;
      };
      
      // Disable cut
      document.oncut = function(e) {
        e.preventDefault();
        console.log('Cut is disabled');
        return false;
      };
      
      // Disable right-click context menu
      document.oncontextmenu = function(e) {
        e.preventDefault();
        console.log('Context menu is disabled');
        return false;
      };
      
      // Disable long-press (for mobile)
      document.body.addEventListener('touchstart', function(e) {
        if (e.touches.length > 1) {
          e.preventDefault();
        }
      }, false);
      
      // Disable selection
      document.body.addEventListener('selectstart', function(e) {
        e.preventDefault();
        return false;
      }, false);
      
      console.log('✅ Anti-translate protections injected');
    ''';

    _webViewController.runJavaScript(disableTextSelection);
  }

  void _blockTranslateFeatures() {
    const String blockTranslate = '''
      // Block Google Translate integration
      if (typeof google !== 'undefined' && google.translate) {
        google.translate = undefined;
        console.log('🔒 Google Translate blocked');
      }
      
      // Block selection of elements
      const allElements = document.querySelectorAll('*');
      allElements.forEach(element => {
        element.addEventListener('mousedown', function(e) {
          if (e.detail >= 2) {
            e.preventDefault();
          }
        });
      });
      
      console.log('✅ Translate features blocked');
    ''';

    _webViewController.runJavaScript(blockTranslate);
  }

  void _enableAntiTranslate() {
    if (!kIsWeb && Platform.isAndroid) {
      AntiTranslateService.enableAntiTranslate().then((success) {
        if (success) {
          print('🔒 Anti-Translate Activated - Translate apps are blocked');
        } else {
          print('⚠️  Anti-Translate activation has limited support');
        }
      });
    }
  }

  void _enableScreenshotPrevention() {
    if (!kIsWeb) {
      ScreenshotPreventionService.enableScreenshotPrevention();
    }
  }

  void _enableKioskMode() {
    if (!kIsWeb && Platform.isAndroid) {
      KioskModeService.enableKioskMode().then((success) {
        if (success) {
          print('🔒 Kiosk Mode Activated - Student Cannot Switch Apps');
        } else {
          print('⚠️  Kiosk Mode activation failed');
        }
      });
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
    if (mounted) {
      _appSwitchCount++;
      _logService.logAppSwitch(_appSwitchCount);
      print('⚠️  App switched to background (Count: $_appSwitchCount)');
    }
  }

  void _onAppResumed() {
    if (mounted) {
      print('✅ App resumed to foreground');
      _showAppSwitchWarning();
    }
  }

  void _onAppDetached() {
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
              : 'Siswa telah keluar dari aplikasi $_appSwitchCount kali. Tindakan ini sudah direkam sebagai bukti kecurangan.',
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

  void _exitExam() {
    // Reset password field
    _passwordController.clear();
    _showPassword = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Colors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Keluar Ujian?'),
              Icon(Icons.exit_to_app_rounded, color: Colors.red),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masukkan password untuk keluar dari ujian.',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: !_showPassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Masukkan password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.lock_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showPassword
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '⚠️ Semua usaha kecurangan telah direkam.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                _validatePasswordAndExit(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }

  void _validatePasswordAndExit(BuildContext context) {
    final enteredPassword = _passwordController.text;

    if (enteredPassword == ADMIN_PASSWORD) {
      // Password correct - exit exam
      print('✅ Correct password - Exiting exam');
      print(_logService.generateReport());

      // Play audio notification at full volume
      AudioNotificationService.playExitNotification();

      _passwordController.clear();
      Navigator.of(context).pop();
      Navigator.of(context).pop(); // Go back to home
    } else {
      // Password wrong - show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('❌ Password salah! Coba lagi.'),
          backgroundColor: Colors.red.shade600,
          duration: const Duration(seconds: 2),
        ),
      );
      print('⚠️  Wrong password attempt - Access denied');
      _logService.logDeviceSettings('Usaha keluar ujian dengan password salah');
      _passwordController.clear();
    }
  }

  @override
  void dispose() {
    _lifecycleMonitor.stop();
    _passwordController.dispose();
    AudioNotificationService.dispose();
    if (!kIsWeb) {
      ScreenshotPreventionService.disableScreenshotPrevention();
      KioskModeService.disableKioskMode();
      AntiTranslateService.disableAntiTranslate();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back button from exiting without warning
        _exitExam();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.examTitle),
          backgroundColor: Colors.blue.shade600,
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Tooltip(
                  message:
                      'Total usaha curang: ${_logService.getTotalAttempts()}',
                  child: Text(
                    '⚠️ Detected: ${_logService.getTotalAttempts()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: _buildBody(),
        floatingActionButton: FloatingActionButton(
          onPressed: _exitExam,
          backgroundColor: Colors.red,
          child: const Icon(Icons.exit_to_app_rounded),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: Colors.red.shade600,
            ),
            const SizedBox(height: 16),
            Text(
              'Gagal membuka ujian',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: Colors.red.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _initializeWebViewController();
                });
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        WebViewWidget(controller: _webViewController),
        if (_isLoadingUrl)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          ),
      ],
    );
  }
}
