class CheatingAttempt {
  final DateTime timestamp;
  final String type; // 'app_switch', 'screenshot_attempt', etc
  final String description;

  CheatingAttempt({
    required this.timestamp,
    required this.type,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'type': type,
      'description': description,
    };
  }

  @override
  String toString() {
    final time =
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
    return '[$time] $type: $description';
  }
}

class CheatingLogService {
  static final CheatingLogService _instance = CheatingLogService._internal();
  final List<CheatingAttempt> _logs = [];

  factory CheatingLogService() {
    return _instance;
  }

  CheatingLogService._internal();

  void logAppSwitch(int attemptNumber) {
    _logs.add(
      CheatingAttempt(
        timestamp: DateTime.now(),
        type: 'app_switch',
        description: 'Siswa keluar dari aplikasi (Usaha ke-$attemptNumber)',
      ),
    );
    print('📝 Logged: App switch attempt #$attemptNumber');
  }

  void logScreenshot() {
    _logs.add(
      CheatingAttempt(
        timestamp: DateTime.now(),
        type: 'screenshot_attempt',
        description: 'Usaha mengambil screenshot terdeteksi',
      ),
    );
    print('📝 Logged: Screenshot attempt');
  }

  void logDeviceSettings(String description) {
    _logs.add(
      CheatingAttempt(
        timestamp: DateTime.now(),
        type: 'device_settings',
        description: description,
      ),
    );
  }

  List<CheatingAttempt> getAllLogs() => List.from(_logs);

  int getTotalAttempts() => _logs.length;

  int getAppSwitchCount() =>
      _logs.where((log) => log.type == 'app_switch').length;

  String generateReport() {
    if (_logs.isEmpty) {
      return 'Tidak ada usaha kecurangan terdeteksi.';
    }

    final buffer = StringBuffer();
    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln('LAPORAN ANTI-KECURANGAN');
    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln('Total Usaha Kecurangan: ${getTotalAttempts()}');
    buffer.writeln('Keluar Aplikasi: ${getAppSwitchCount()} kali');
    buffer.writeln('');
    buffer.writeln('DETAIL:');
    for (var i = 0; i < _logs.length; i++) {
      buffer.writeln('${i + 1}. ${_logs[i]}');
    }
    buffer.writeln('═══════════════════════════════════════');

    return buffer.toString();
  }

  void clearLogs() {
    _logs.clear();
    print('🗑️  All logs cleared');
  }
}
