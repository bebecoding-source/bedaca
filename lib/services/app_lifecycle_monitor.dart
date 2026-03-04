import 'package:flutter/material.dart';

class AppLifecycleMonitor with WidgetsBindingObserver {
  final VoidCallback? onAppResumed;
  final VoidCallback? onAppPaused;
  final VoidCallback? onAppDetached;

  bool _isAppInForeground = true;
  DateTime? _pausedTime;

  AppLifecycleMonitor({
    this.onAppResumed,
    this.onAppPaused,
    this.onAppDetached,
  });

  void start() {
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    WidgetsBinding.instance.removeObserver(this);
  }

  bool get isAppInForeground => _isAppInForeground;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _isAppInForeground = true;
        _pausedTime = null;
        onAppResumed?.call();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _isAppInForeground = false;
        _pausedTime = DateTime.now();
        onAppPaused?.call();
        break;
      case AppLifecycleState.detached:
        _isAppInForeground = false;
        onAppDetached?.call();
        break;
    }
  }

  Duration? get pausedDuration {
    if (_pausedTime == null) return null;
    return DateTime.now().difference(_pausedTime!);
  }
}
