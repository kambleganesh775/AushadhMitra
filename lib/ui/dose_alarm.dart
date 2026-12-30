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
    final reduced = MediaQuery.disableAnimationsOf(context);
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) handle(_Action.stop);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: done && !context.isDark
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: context.softBg,
          body: done
              ? _confirmation(context, reduced)
              : _reminder(context, reduced),
        ),
      ),
    );
  }

  Widget _reminder(BuildContext context, bool reduced) {
    final dark = context.isDark;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(builder: (context, bounds) {
      final compact = bounds.maxHeight - top - bottom < 735;
      final gap = compact ? 12.0 : 20.0;
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: bounds.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Stack(children: [
                Positioned.fill(
                  child: Column(children: [
                    Expanded(
                        child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: dark
                              ? const [Color(0xff0b3938), Color(0xff092827)]
                              : const [Color(0xff00796a), Color(0xff004941)],
                        ),
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(40)),
                      ),
                      child: const SizedBox.expand(),
                    )),
                    const SizedBox(height: 98),
                  ]),
                ),
                SafeArea(
                    bottom: false,
                    child: Center(
                        child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 510),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, gap, 20, 0),
                        child: Column(children: [
                          _alarmControl(context, reduced, compact),
                          SizedBox(height: gap),
                          _medicine(context, compact),
                        ]),
                      ),
                    ))),
              ]),
              SafeArea(
                  top: false,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 510),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, gap, 20, gap),
                      child: _actions(context, reduced, compact),
                    ),
                  )),
            ],
          ),
        ),
      );
    });
  }

  Widget _alarmControl(BuildContext context, bool reduced, bool compact) {
    final dose = widget.dose;
    final label = context.tr(silenced ? 'Alarm silenced' : 'Silence alarm');
    final mute = saving || silenced ? null : () => handle(_Action.silence);
    final size = compact ? 78.0 : 116.0;
    return Column(children: [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 3),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 4200),
        builder: (_, value, child) {
          final phase = reduced || saving || silenced ? 0.0 : value % 1;
          final tilt = phase < .5
              ? .18 *
                  math.sin(phase * math.pi * 12) *
                  math.sin(phase * math.pi * 2)
              : 0.0;
          return SizedBox(
            height: size,
            width: size * 2.3,
            child: CustomPaint(
              painter: _AlarmWaves(phase, silenced),
              child: Center(child: Transform.rotate(angle: tilt, child: child)),
            ),
          );
        },
        child: IconButton(
          tooltip: label,
          onPressed: mute,
          iconSize: size * .5,
          color: const Color(0xffffd581),
          disabledColor: const Color(0xffc3ede2),
          icon: Icon(silenced
              ? Icons.notifications_off_outlined
              : Icons.alarm_rounded),
        ),
      ),
      SizedBox(height: compact ? 3 : 10),
      Text(context.tr('Medicine reminder'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Color(0xffd3f7ed),
              fontWeight: FontWeight.w600,
              fontSize: 20)),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              displayTime(context, dose['time'] as String),
              style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 44 : 56,
                  height: 1.16,
                  fontWeight: FontWeight.w700),
            )),
      ),
      Text(
          MaterialLocalizations.of(context)
              .formatMediumDate(DateTime.parse(dose['day'] as String)),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xffd3f7ed), fontSize: 17)),
      SizedBox(height: compact ? 8 : 16),
      Semantics(
          liveRegion: true,
          child: TextButton.icon(
            onPressed: mute,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: const Color(0xffd3f7ed),
              backgroundColor: const Color(0x19ffffff),
              side: const BorderSide(color: Color(0x55ffffff)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              minimumSize: const Size(48, 46),
            ),
            icon: Icon(
                silenced ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                size: 22),
            label: Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          )),
    ]);
  }

  Widget _medicine(BuildContext context, bool compact) {
    final dose = widget.dose;
    final patient = dose['patient_name'] as String;
    final notes = (dose['instructions'] as String).trim();
    final gap = compact ? 12.0 : 18.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: gap),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.cardBorder),
        boxShadow: const [
          BoxShadow(
              color: Color(0x10002f29), blurRadius: 18, offset: Offset(0, 6))
        ],
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.person_outline_rounded, color: context.accent, size: 22),
          const SizedBox(width: 6),
          Flexible(
              child: Text(
                  dose['patient'] == 1 && patient == 'My profile'
                      ? context.tr(patient)
                      : patient,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: context.textMuted,
                      fontSize: 17,
                      fontWeight: FontWeight.w600))),
        ]),
        Divider(height: gap * 1.7, color: context.cardBorder),
        Semantics(
            header: true,
            child: Text(dose['name'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: context.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: compact ? 25 : 30))),
        const SizedBox(height: 8),
        DecoratedBox(
            decoration: BoxDecoration(
                color: context.accentBg,
                borderRadius: BorderRadius.circular(14)),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: Text(dose['label'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: context.accent,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)))),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(notes,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.textPrimary, fontSize: 18)),
        ],
      ]),
    );
  }

  Widget _actions(BuildContext context, bool reduced, bool compact) {
    final dark = context.isDark;
    Widget button(_Action action, String label, IconData icon, Color background,
            Color foreground) =>
        FilledButton.icon(
          onPressed: saving ? null : () => handle(action),
          style: FilledButton.styleFrom(
            backgroundColor: background,
            foregroundColor: foreground,
            minimumSize: Size.fromHeight(compact ? 54 : 64),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            textStyle: TextStyle(
                fontSize: action == _Action.taken ? 21 : 18,
                fontWeight: FontWeight.w700),
          ),
          icon: active == action
              ? SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                      value: reduced ? .75 : null, strokeWidth: 3))
              : Icon(icon, size: 26),
          label: Text(context.tr(label), textAlign: TextAlign.center),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (failed)
        Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                  context
                      .tr('Action failed. Check the input or device settings.'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            )),
      button(_Action.taken, 'Medicine taken', Icons.check_circle_rounded,
          context.accent, dark ? darkBg : Colors.white),
      SizedBox(height: compact ? 8 : 12),
      button(
          _Action.snooze,
          'Remind me in 10 minutes',
          Icons.snooze_rounded,
          dark ? darkCream : const Color(0xffffe5ad),
          dark ? darkAmber : const Color(0xff704000)),
      const SizedBox(height: 6),
      button(
          _Action.stop,
          'Stop alarm',
          Icons.alarm_off_rounded,
          Colors.transparent,
          dark ? const Color(0xffffaca4) : const Color(0xffa32d2d)),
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

class _AlarmWaves extends CustomPainter {
  const _AlarmWaves(this.phase, this.silent);
  final double phase;
  final bool silent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.height / 2;
    final paint = Paint()..color = const Color(0x1effffff);
    canvas.drawCircle(center, r * .77, paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0x45ffffff);
    canvas.drawCircle(center, r * .77, paint);
    if (silent) return;
    canvas.drawCircle(center, r * .98, paint..color = const Color(0x1fffffff));
    final pulse = math.sin(phase * math.pi);
    if (phase > 0) {
      paint.color = Colors.white.withValues(alpha: .4 * pulse);
      canvas.drawCircle(center, r * (.77 + phase * .23), paint);
    }
    paint
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    for (final side in [-1, 1]) {
      for (var i = 0; i < 5; i++) {
        final offset = (i - 2).abs();
        final length = (3 - offset) * r * (.105 + .065 * pulse);
        final x = side * r * (1.23 + i * .19);
        paint.color =
            const Color(0xff92e8ce).withValues(alpha: .88 - offset * .24);
        canvas.drawLine(
            center + Offset(x, -length), center + Offset(x, length), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_AlarmWaves oldDelegate) =>
      phase != oldDelegate.phase || silent != oldDelegate.silent;
}
