import 'package:flutter_application_1/services/app_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppData.reset();
    BackupService.reset();
  });

  test('backup and restore bring the audio history back', () {
    AppData.audioHistory = ['Dhaka sample', 'Sylhet sample'];
    AppData.backupSchedule = 'Weekly';
    final backup = BackupService.createBackup(account: {'name': 'Rahim'});
    expect(backup.sizeBytes, greaterThan(0));
    expect(backup.json, contains('Sylhet sample'));

    AppData.audioHistory = [];
    AppData.backupSchedule = 'Never';
    expect(BackupService.restore(backup.json), isNull);
    expect(AppData.audioHistory, ['Dhaka sample', 'Sylhet sample']);
    expect(AppData.backupSchedule, 'Weekly');
  });

  test('bad backups are rejected without changing anything', () {
    AppData.audioHistory = ['keep me'];
    expect(BackupService.restore('not json'), 'This is not a valid backup.');
    expect(BackupService.restore('{"app": "other"}'), 'This is not a backup from this app.');
    expect(BackupService.restore('{"app": "bengali-accent-detector", "version": 99, "audioHistory": []}'),
        contains('newer version'));
    expect(BackupService.restore('{"app": "bengali-accent-detector", "version": 1}'), contains('damaged'));
    expect(AppData.audioHistory, ['keep me']);
  });
}
