import 'dart:io';
import 'package:flutter/material.dart';
import '../services/reminders.dart';
import 'design.dart';
import 'diary_cards.dart';
import 'privacy.dart';
import 'strings.dart';

class DiarySettings extends StatefulWidget {
  const DiarySettings({
    super.key,
    required this.language,
    required this.onLanguage,
    required this.reminders,
    required this.onToggle,
    required this.onExact,
    required this.onFullScreen,
    required this.onDeviceSettings,
    required this.onTest,
    required this.onExport,
    required this.onRestore,
    required this.onDelete,
    this.onReplayTour,
    required this.backupStatus,
    required this.showReminders,
  });

  final String language;
  final ValueChanged<String>? onLanguage;
  final ReminderService reminders;
  final VoidCallback? onToggle;
  final VoidCallback? onExact;
  final VoidCallback? onFullScreen;
  final VoidCallback? onDeviceSettings;
  final VoidCallback? onTest;
  final VoidCallback? onExport;
  final VoidCallback? onRestore;
  final VoidCallback? onDelete;
  final VoidCallback? onReplayTour;
  final String? backupStatus;
  final bool showReminders;
  @override
  State<DiarySettings> createState() => _DiarySettingsState();
}

class _DiarySettingsState extends State<DiarySettings> {
  final reminderSection = GlobalKey();
  String version =
      const String.fromEnvironment('APP_VERSION', defaultValue: '1.6.5');

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) loadVersion();
    if (widget.showReminders) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = reminderSection.currentContext;
        if (target != null) Scrollable.ensureVisible(target);
      });
    }
  }

  Future<void> loadVersion() async {
    try {
      final value = await deviceChannel.invokeMethod<String>('version');
      if (mounted && value != null) setState(() => version = value);
    } catch (_) {
      // The app version is also available at compile time.
    }
  }

  void privacy() =>
      Navigator.of(context).push(diaryPageRoute<void>(const PrivacyPage()));

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final reminders = widget.reminders;
    final error = Theme.of(context).colorScheme.error;
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(t('Settings'),
              action: TextButton.icon(
                onPressed: privacy,
                icon: const Icon(Icons.privacy_tip_outlined),
                label: Text(t('Privacy')),
              )),
          Panel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                SectionTitle(t('Language'), icon: Icons.translate_rounded),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final e in const {
                    'en': 'English',
                    'mr': 'मराठी',
                    'hi': 'हिंदी'
                  }.entries)
                    ChoiceChip(
                      label: Text(e.value),
                      selected: widget.language == e.key,
                      selectedColor: context.accentBg,
                      checkmarkColor: context.accent,
                      side: BorderSide(
                          color: widget.language == e.key
                              ? context.accent
                              : context.cardBorder),
                      onSelected: widget.onLanguage == null
                          ? null
                          : (_) => widget.onLanguage!(e.key),
                    ),
                ]),
              ])),
          Panel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                SectionTitle(t('Backup'), icon: Icons.cloud_outlined),
                FilledButton.icon(
                    onPressed: widget.onExport,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(t('Save backup'))),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                    onPressed: widget.onRestore,
                    icon: const Icon(Icons.cloud_download_outlined),
                    label: Text(t('Restore backup'))),
                if (widget.backupStatus != null) ...[
                  const SizedBox(height: 14),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 6),
                  Text(t(widget.backupStatus!), textAlign: TextAlign.center),
                ],
              ])),
          Panel(
              key: reminderSection,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(t('Notifications'),
                        icon: Icons.notifications_outlined),
                    ReminderBanner(
                        until: reminders.until,
                        warning: reminders.warning,
                        paused: reminders.paused),
                    const SizedBox(height: 10),
                    Text(
                        t(reminders.enabled && !reminders.exact
                            ? 'Your phone can delay alerts. For better timing, allow alarms. Names and dose instructions stay out of notifications.'
                            : 'Alerts hide names and dose instructions. Check your schedule even if an alert is missed.'),
                        style: TextStyle(color: context.textMuted)),
                    const SizedBox(height: 14),
                    if (reminders.enabled) ...[
                      FilledButton.icon(
                          onPressed: widget.onTest,
                          icon: const Icon(Icons.notifications_active_outlined),
                          label: Text(t('Test notification'),
                              textAlign: TextAlign.center)),
                      if (Platform.isAndroid &&
                          !reminders.fullScreenAllowed) ...[
                        const SizedBox(height: 12),
                        Text(t('Full-screen alarms are off.'),
                            style: TextStyle(color: context.warnColor)),
                        OutlinedButton(
                          onPressed: widget.onFullScreen,
                          child: Text(t('Allow full-screen alarms'),
                              textAlign: TextAlign.center),
                        ),
                      ],
                      if (!reminders.exact && Platform.isAndroid) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                            onPressed: widget.onExact,
                            child: Text(t('Allow precise alarms'),
                                textAlign: TextAlign.center)),
                      ],
                      TextButton(
                          onPressed: widget.onToggle,
                          child: Text(t('Turn off reminders'),
                              textAlign: TextAlign.center)),
                    ] else ...[
                      if (!reminders.channelBlocked)
                        FilledButton(
                            onPressed: widget.onToggle,
                            child: Text(t('Enable reminders'),
                                textAlign: TextAlign.center)),
                    ],
                    if (Platform.isAndroid || Platform.isIOS)
                      TextButton(
                          onPressed: widget.onDeviceSettings,
                          child: Text(t('Open phone settings'))),
                  ])),
          Panel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                SectionTitle(t('About & support'),
                    icon: Icons.info_outline_rounded),
                Text('Aushadh Mitra · v$version',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                    t('Aushadh Mitra is a personal diary and reminder, not a medical device. It cannot diagnose, treat, cure or prevent any condition. Consult a healthcare professional for medical advice, diagnosis or treatment.'),
                    style: TextStyle(color: context.textMuted)),
                const SizedBox(height: 14),
                Text(t('Contact support'),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SupportEmail(),
                const Divider(),
                if (widget.onReplayTour != null)
                  ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(t('App guide')),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: widget.onReplayTour),
                ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t('Privacy policy')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: privacy),
                ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t('Open source licenses')),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showLicensePage(
                        context: context,
                        applicationName: 'Aushadh Mitra',
                        applicationVersion: version)),
              ])),
          TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: error),
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(t('Delete diary'))),
        ]));
  }
}
