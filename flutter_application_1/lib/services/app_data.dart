import 'dart:convert';

/// Data the user creates in the app, shared between screens.
class AppData {
  static List<String> audioHistory =
      List.generate(10, (index) => 'Audio $index');
  static String backupSchedule = 'Only when I tap "Back up"';

  static void reset() {
    audioHistory = List.generate(10, (index) => 'Audio $index');
    backupSchedule = 'Only when I tap "Back up"';
  }
}

class Backup {
  final DateTime createdAt;
  final String json;

  Backup(this.createdAt, this.json);

  int get sizeBytes => utf8.encode(json).length;
}

/// Turns the app's data into JSON and back.
class BackupService {
  static const int formatVersion = 1;
  static Backup? lastBackup;

  /// Lets tests move the clock.
  static DateTime Function() now = DateTime.now;

  static Backup createBackup({Map<String, dynamic>? account}) {
    final createdAt = now();
    final data = {
      'app': 'bengali-accent-detector',
      'version': formatVersion,
      'createdAt': createdAt.toIso8601String(),
      if (account != null) 'account': account,
      'backupSchedule': AppData.backupSchedule,
      'audioHistory': AppData.audioHistory,
    };
    lastBackup = Backup(createdAt, const JsonEncoder.withIndent('  ').convert(data));
    return lastBackup!;
  }

  /// Restores from JSON. Returns an error message, or null on success.
  static String? restore(String json) {
    Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      return 'This is not a valid backup.';
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['app'] != 'bengali-accent-detector') {
      return 'This is not a backup from this app.';
    }
    final version = decoded['version'];
    if (version is! int || version > formatVersion) {
      return 'This backup was made by a newer version of the app.';
    }
    final history = decoded['audioHistory'];
    if (history is! List || history.any((e) => e is! String)) {
      return 'The backup is damaged: audio history is missing.';
    }
    AppData.audioHistory = history.cast<String>().toList();
    final schedule = decoded['backupSchedule'];
    if (schedule is String) AppData.backupSchedule = schedule;
    return null;
  }

  static void reset() {
    lastBackup = null;
    now = DateTime.now;
  }
}
