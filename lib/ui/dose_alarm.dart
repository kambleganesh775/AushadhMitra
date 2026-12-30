import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repository.dart';
import '../services/controller.dart';
import 'design.dart';
import 'strings.dart';

enum _Action { taken, snooze, stop, silence }

class DoseAlarm extends ConsumerStatefulWidget {
  const DoseAlarm({super.key, required this.dose});
  final Data dose;

  @override
  ConsumerState<DoseAlarm> createState() => _DoseAlarmState();
}

class _DoseAlarmState extends ConsumerState<DoseAlarm> {
  _Action? active;
  bool get saving => active != null;
  bool silenced = false;
  bool done = false;
  bool failed = false;

  Future<void> handle(_Action action) async {
    if (saving) return;
    setState(() {
      active = action;
      failed = false;
    });
    HapticFeedback.selectionClick();
    final key = widget.dose['dose_key'] as String;
    final reminders = ref.read(reminderProvider);
    final repo = ref.read(repoProvider);
    final diary = ref.read(diaryProvider.notifier);
    try {
      if (!silenced) await reminders.stop(key);
      if (!mounted) return;
      if (action == _Action.silence) {
        setState(() {
          silenced = true;
          active = null;
        });
        return;
      }
      if (action != _Action.stop) {
        if ((await repo.pendingAlarm(key)).isEmpty) {
          if (mounted) Navigator.pop(context);
          return;
        }
        if (action == _Action.taken) {
          await repo.mark(key, 'Taken');
        } else {
          await reminders.saveSnooze(key);
        }
        await diary.refresh();
        if (action == _Action.snooze &&
            !reminders.scheduledKeys.contains(key)) {
          throw StateError('Snooze unavailable');
        }
      }
      if (mounted) setState(() => done = true);
    } catch (_) {
      if (mounted) {
        setState(() {
          active = null;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final dose = widget.dose;
    final theme = Theme.of(context);
    final styles = theme.textTheme;
    final notes = dose['instructions'] as String;
    Widget button(_Action action, String label, IconData icon, Color color,
            Color ink) =>
        Padding(
            padding: const EdgeInsets.only(top: 12),
            child: FilledButton.icon(
                onPressed: saving ? null : () => handle(action),
                style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: ink,
                    minimumSize: const Size.fromHeight(62),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    textStyle: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w700)),
                icon: active == action
                    ? SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                            value: reduced ? 0.75 : null, strokeWidth: 3))
                    : Icon(icon, size: 26),
                label: Text(t(label), textAlign: TextAlign.center)));

    return PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) handle(_Action.stop);
        },
        child: Scaffold(
            body: done
                ? _confirmation(context, reduced)
                : SafeArea(
                    child: Center(
                        child: SingleChildScrollView(
                            padding: const EdgeInsets.all(22),
                            child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 460),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _alarmControl(context, reduced),
                                      const SizedBox(height: 12),
                                      Text(t('Medicine reminder'),
                                          style: styles.titleLarge,
                                          textAlign: TextAlign.center),
                                      Text(
                                          displayTime(
                                              context, dose['time'] as String),
                                          style: styles.displaySmall?.copyWith(
                                              fontWeight: FontWeight.bold)),
                                      Text(MaterialLocalizations.of(context)
                                          .formatMediumDate(DateTime.parse(
                                              dose['day'] as String))),
                                      const SizedBox(height: 24),
                                      Panel(
                                          child: SizedBox(
                                              width: double.infinity,
                                              child: Column(children: [
                                                Text(
                                                    dose['patient_name']
                                                        as String,
                                                    style: styles.titleMedium,
                                                    textAlign:
                                                        TextAlign.center),
                                                const Divider(height: 28),
                                                Text(dose['name'] as String,
                                                    style: styles.headlineSmall
                                                        ?.copyWith(
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                    textAlign:
                                                        TextAlign.center),
                                                Text(dose['label'] as String,
                                                    style: styles.titleLarge,
                                                    textAlign:
                                                        TextAlign.center),
                                                if (notes.isNotEmpty)
                                                  Text(notes,
                                                      style: styles.bodyLarge,
                                                      textAlign:
                                                          TextAlign.center),
                                              ]))),
                                      const SizedBox(height: 10),
                                      if (failed)
                                        Text(t('Action failed. Check the input or device settings.'),
                                            style: TextStyle(
                                                color:
                                                    theme.colorScheme.error)),
                                      button(
                                          _Action.taken,
                                          'Medicine taken',
                                          Icons.check_circle_outline,
                                          const Color(0xff087450),
                                          Colors.white),
                                      button(
                                          _Action.snooze,
                                          'Remind me in 10 minutes',
                                          Icons.snooze_rounded,
                                          const Color(0xffffdda1),
                                          const Color(0xff623400)),
                                      button(
                                          _Action.stop,
                                          'Stop alarm',
                                          Icons.alarm_off_rounded,
                                          const Color(0xffffe0de),
                                          const Color(0xff9a2525)),
                                    ])))))));
  }

  Widget _alarmControl(BuildContext context, bool reduced) {
    final color = context.accent;
    final label = context.tr(silenced ? 'Alarm silenced' : 'Tap to silence');
    return Column(children: [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 3),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 4200),
        builder: (_, value, child) {
          final phase = reduced || saving || silenced ? 0.0 : value % 1;
          final wave = math.sin(math.pi * phase);
          final tilt = phase < .5
              ? .19 *
                  math.sin(phase * math.pi * 12) *
                  math.sin(phase * math.pi * 2)
              : 0.0;
          return SizedBox.square(
              dimension: 104,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (wave > 0)
                    Container(
                        width: 76 + phase * 28,
                        height: 76 + phase * 28,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: color.withValues(alpha: .38 * wave),
                                width: 2))),
                  Transform.rotate(angle: tilt, child: child),
                ],
              ));
        },
        child: IconButton.filledTonal(
          tooltip: label,
          onPressed: saving || silenced ? null : () => handle(_Action.silence),
          style: IconButton.styleFrom(
              backgroundColor: context.accentBg,
              foregroundColor: color,
              minimumSize: const Size.square(76)),
          iconSize: 46,
          icon: Icon(silenced
              ? Icons.notifications_off_outlined
              : Icons.alarm_rounded),
        ),
      ),
      Semantics(
          liveRegion: true,
          child: Text(label, style: TextStyle(color: context.textMuted))),
    ]);
  }

  Widget _confirmation(BuildContext context, bool reduced) {
    final (icon, message) = switch (active!) {
      _Action.taken => (Icons.check_circle_rounded, 'Dose recorded'),
      _Action.snooze => (Icons.snooze_rounded, 'Reminder set for 10 minutes'),
      _Action.stop => (Icons.alarm_off_rounded, 'Alarm stopped'),
      _Action.silence =>
        throw StateError('Silencing keeps the alarm screen open'),
    };
    return SafeArea(
        child: Center(
            child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1350),
        onEnd: () {
          if (mounted) Navigator.pop(context);
        },
        builder: (_, value, child) {
          final progress = reduced ? 1.0 : (value * 4).clamp(0.0, 1.0);
          return Transform.scale(
              scale: .78 + .22 * Curves.easeOutBack.transform(progress),
              child: child);
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(
              radius: 52,
              backgroundColor: context.accentBg,
              child: Icon(icon, size: 62, color: context.accent)),
          const SizedBox(height: 20),
          Semantics(
              liveRegion: true,
              child: Text(context.tr(message),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall)),
        ]),
      ),
    )));
  }
}
