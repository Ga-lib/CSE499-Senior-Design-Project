import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/app_data.dart';
import 'services/auth_service.dart';

const Color _blue = Color.fromRGBO(32, 121, 222, 1);

const List<String> backupScheduleOptions = [
  'Never',
  'Only when I tap "Back up"',
  'Daily',
  'Weekly',
  'Monthly',
];

/// Backs up the app's data (account details, audio history and backup
/// schedule) as JSON, and restores it from the last backup or pasted text.
class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({Key? key}) : super(key: key);

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _backupNow() {
    final backup =
        BackupService.createBackup(account: AuthService.currentUser?.toJson());
    setState(() {});
    _message('Backup saved (${_formatSize(backup.sizeBytes)}).');
  }

  Future<void> _restoreLast() async {
    final backup = BackupService.lastBackup;
    if (backup == null) {
      _message('There is no backup yet. Tap "Back up now" first.');
      return;
    }
    final ok = await _confirm(
      'Restore backup?',
      'Your audio history will be replaced with the backup from '
          '${_formatTime(backup.createdAt)}.',
    );
    if (ok != true) return;
    final error = BackupService.restore(backup.json);
    setState(() {});
    _message(error ?? 'Backup restored.');
  }

  Future<void> _copyBackup() async {
    final backup = BackupService.lastBackup ??
        BackupService.createBackup(account: AuthService.currentUser?.toJson());
    await Clipboard.setData(ClipboardData(text: backup.json));
    setState(() {});
    _message('Backup copied. Paste it somewhere safe.');
  }

  Future<void> _restoreFromText() async {
    final text = await showDialog<String>(
      context: context,
      builder: (context) => const _RestoreTextDialog(),
    );
    if (text == null || text.trim().isEmpty) return;
    final error = BackupService.restore(text);
    setState(() {});
    _message(error ?? 'Backup restored.');
  }

  Future<void> _chooseSchedule() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Backup schedule',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            for (final option in backupScheduleOptions)
              ListTile(
                title: Text(option),
                trailing: option == AppData.backupSchedule
                    ? const Icon(Icons.check, color: _blue)
                    : null,
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    setState(() => AppData.backupSchedule = choice);
    _message('Backup schedule: $choice');
  }

  Future<bool?> _confirm(String title, String body) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final date = MaterialLocalizations.of(context).formatMediumDate(time);
    final clock = TimeOfDay.fromDateTime(time).format(context);
    return '$date, $clock';
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes bytes';
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }

  Widget _button(String label, IconData icon, VoidCallback onPressed,
      {Color color = _blue}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontSize: 16)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = BackupService.lastBackup;
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('Backup and Restore'),
        backgroundColor: _blue,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Last backup',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    last == null ? 'No backup yet' : _formatTime(last.createdAt),
                    key: const Key('last-backup'),
                  ),
                  if (last != null) Text('Size: ${_formatSize(last.sizeBytes)}'),
                  const SizedBox(height: 4),
                  Text('Audio recordings now: ${AppData.audioHistory.length}'),
                  Text('Schedule: ${AppData.backupSchedule}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _button('Back up now', Icons.backup, _backupNow,
              color: Colors.green),
          const SizedBox(height: 12),
          _button('Restore last backup', Icons.restore, _restoreLast),
          const SizedBox(height: 12),
          _button('Backup schedule', Icons.schedule, _chooseSchedule),
          const SizedBox(height: 24),
          const Text('Move to another device',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _button('Copy backup as text', Icons.copy, _copyBackup,
              color: Colors.blueGrey),
          const SizedBox(height: 12),
          _button('Restore from text', Icons.paste, _restoreFromText,
              color: Colors.blueGrey),
        ],
      ),
    );
  }
}

/// Owns its text controller, so it is only disposed once the dialog has
/// fully closed.
class _RestoreTextDialog extends StatefulWidget {
  const _RestoreTextDialog();

  @override
  State<_RestoreTextDialog> createState() => _RestoreTextDialogState();
}

class _RestoreTextDialogState extends State<_RestoreTextDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Restore from text'),
      content: TextField(
        key: const Key('restore-text'),
        controller: _controller,
        maxLines: 8,
        decoration: const InputDecoration(
          hintText: 'Paste a backup here',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Restore'),
        ),
      ],
    );
  }
}
