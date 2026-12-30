import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design.dart';
import 'strings.dart';

const supportEmail = 'kambleganesh775@gmail.com';
const diaryNotice =
    'Enter the schedule given by your healthcare professional. Reminders may be delayed or missed.';

class SupportEmail extends StatelessWidget {
  const SupportEmail({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Row(children: [
      Expanded(
          child: SelectableText(supportEmail,
              style: TextStyle(
                  color: context.accent, fontWeight: FontWeight.w600))),
      IconButton(
        tooltip: t('Copy email'),
        icon: Icon(Icons.copy_rounded, color: context.accent),
        onPressed: () async {
          await Clipboard.setData(const ClipboardData(text: supportEmail));
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(t('Email copied'))));
          }
        },
      ),
    ]);
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static const sections = [
    (
      Icons.lock_outline_rounded,
      'Records on this device',
      'Profiles, medicines, notes, schedules, dose history and Qty changes stay in this app on your device. They power your diary and reminders. Preferences are saved locally. The local database has no separate password. Use a device lock to protect it.'
    ),
    (
      Icons.cloud_outlined,
      'Sharing and backups',
      'Your diary is not sent to the developer. There are no ads or analytics. When you save a backup, a password-encrypted file for all profiles is saved to the location you choose on your device. Only files you choose are opened. Keep the password safe. It cannot be recovered.'
    ),
    (
      Icons.notifications_outlined,
      'Reminder privacy',
      'The phone uses local time, notification access and optional alarm access to schedule alerts. Alerts can appear on the lock screen. They omit names and dose instructions. You can turn them off in Settings.'
    ),
    (
      Icons.document_scanner_outlined,
      'Camera & scanning',
      'When you tap Scan medicine, camera or photo access is used only on your device to read the label text. Photos are never uploaded and temporary scan files are deleted right after reading.'
    ),
    (
      Icons.delete_outline_rounded,
      'Keeping and deleting records',
      'Records stay until you replace them by restoring a backup, delete the diary in Settings or uninstall the app. Archiving keeps history. Delete any exported files separately in your file manager.'
    ),
    (
      Icons.info_outline_rounded,
      'Using this diary',
      'Aushadh Mitra is a personal diary and reminder, not a medical device. It cannot diagnose, treat, cure or prevent any condition. Consult a healthcare professional for medical advice, diagnosis or treatment.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Scaffold(
      appBar: AppBar(title: Text(t('Privacy policy'))),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const SectionTitle('Aushadh Mitra',
              icon: Icons.health_and_safety_rounded),
          for (final (icon, title, body) in sections)
            Panel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  SectionTitle(t(title), icon: icon),
                  Text(t(body)),
                ])),
          Panel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                SectionTitle(t('Contact support'),
                    icon: Icons.mail_outline_rounded),
                Text(t(
                    'Email is optional. Send only what is needed for support. Please leave out medicine details, passwords and backup files.')),
                const SupportEmail(),
              ])),
        ]),
      ))),
    );
  }
}

class DeleteDiaryDialog extends StatefulWidget {
  const DeleteDiaryDialog({super.key});
  @override
  State<DeleteDiaryDialog> createState() => _DeleteDiaryDialogState();
}

class _DeleteDiaryDialogState extends State<DeleteDiaryDialog> {
  bool acknowledged = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return AlertDialog(
      scrollable: true,
      title: Text(t('Delete all profiles and records?')),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t(
            'This permanently removes every profile, medicine, dose, restock and reminder from this device. Backup files saved separately on your phone are kept. Save a backup first if you need these records.')),
        const SizedBox(height: 12),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t('I understand this cannot be undone.')),
          value: acknowledged,
          onChanged: (v) => setState(() => acknowledged = v == true),
        ),
      ]),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t('Cancel'))),
        FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: acknowledged ? () => Navigator.pop(context, true) : null,
            child: Text(t('Delete diary'))),
      ],
    );
  }
}
