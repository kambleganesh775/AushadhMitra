import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'design.dart';
import 'strings.dart';

const seenGuideTourKey = 'seenGuideTour';

class TourStep {
  const TourStep({
    required this.tab,
    required this.tabName,
    required this.icon,
    required this.title,
    required this.hint,
  });

  final int tab;
  final String tabName;
  final IconData icon;
  final String title;
  final String hint;
}

const guideTourSteps = <TourStep>[
  TourStep(
    tab: 0,
    tabName: 'Today',
    icon: Icons.person_outline_rounded,
    title: 'Patient Profile',
    hint: 'Use this menu to add a family member or switch profiles.',
  ),
  TourStep(
    tab: 0,
    tabName: 'Today',
    icon: Icons.today_rounded,
    title: "Today's doses",
    hint: 'Review the doses for today and mark each one as taken or skipped.',
  ),
  TourStep(
    tab: 1,
    tabName: 'Medicines',
    icon: Icons.medication_rounded,
    title: 'Medicines & Stock',
    hint: 'Add medicines, set dose times and update your stock after a refill.',
  ),
  TourStep(
    tab: 2,
    tabName: 'Health',
    icon: Icons.monitor_heart_rounded,
    title: 'Health Tracking & PDF',
    hint: 'Log BP & Blood Sugar (mg/dL), view charts & export PDF.',
  ),
  TourStep(
    tab: 3,
    tabName: 'History',
    icon: Icons.history_rounded,
    title: 'Dose History',
    hint: 'Tap here to check or undo past days.',
  ),
  TourStep(
    tab: 4,
    tabName: 'Settings',
    icon: Icons.settings_rounded,
    title: 'Settings & Backup',
    hint: 'Language, alarm reminders, encrypted backup & App guide.',
  ),
];

class GuideTourOverlay extends StatelessWidget {
  const GuideTourOverlay({
    super.key,
    required this.stepIndex,
    required this.targetRect,
    required this.onNext,
    required this.onSkip,
  });

  final int stepIndex;
  final Rect? targetRect;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final step = guideTourSteps[stepIndex];
    final total = guideTourSteps.length;
    final isLast = stepIndex == total - 1;
    final screen = MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context);
    final bounds = Rect.fromLTRB(safe.left + 16, safe.top + 12,
        screen.width - safe.right - 16, screen.height - safe.bottom - 12);
    final target = targetRect?.intersect(Offset.zero & screen);
    final rect = target == null || target.isEmpty ? null : target;
    final below = rect != null && rect.center.dy < bounds.center.dy;
    const gap = 24.0;
    final available = rect == null
        ? 0.0
        : below
            ? bounds.bottom - rect.bottom - gap
            : rect.top - bounds.top - gap;
    final anchored = rect != null && available >= 180;
    final width = math.min(380.0, bounds.width);
    final center = rect?.center.dx ?? bounds.center.dx;
    final left = (center - width / 2)
        .clamp(bounds.left, math.max(bounds.left, bounds.right - width))
        .toDouble();
    final accent = context.accent;

    return Stack(children: [
      Positioned.fill(
        child: AbsorbPointer(
          child: CustomPaint(painter: _Spotlight(rect, stepIndex == 0)),
        ),
      ),
      Positioned(
        left: left,
        width: width,
        top: anchored && below ? rect.bottom + gap : bounds.top,
        bottom: anchored && !below
            ? screen.height - rect.top + gap
            : screen.height - bounds.bottom,
        child: Align(
          alignment: !anchored
              ? Alignment.center
              : below
                  ? Alignment.topCenter
                  : Alignment.bottomCenter,
          child: Stack(clipBehavior: Clip.none, children: [
            Material(
              color: context.cardColor,
              elevation: 4,
              shadowColor: const Color(0x6600211b),
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                key: ValueKey(stepIndex),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        for (var i = 0; i < total; i++)
                          Expanded(
                              child: Container(
                            height: 5,
                            margin: const EdgeInsets.only(right: 5),
                            decoration: BoxDecoration(
                              color:
                                  i <= stepIndex ? accent : context.cardBorder,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          )),
                        const SizedBox(width: 8),
                        Text('${stepIndex + 1} / $total',
                            style: TextStyle(
                                color: accent,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                      ]),
                      const SizedBox(height: 16),
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              color: context.accentBg,
                              borderRadius: BorderRadius.circular(15)),
                          child: Icon(step.icon, color: accent, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Semantics(
                                header: true,
                                liveRegion: true,
                                child: Text(t(step.title),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                            color: context.textPrimary,
                                            fontSize: 20,
                                            height: 1.2)))),
                      ]),
                      const SizedBox(height: 12),
                      Text(t(step.hint),
                          style: TextStyle(
                              color: context.textMuted,
                              fontSize: 15,
                              height: 1.45)),
                      const SizedBox(height: 18),
                      OverflowBar(
                        alignment: MainAxisAlignment.spaceBetween,
                        overflowAlignment: OverflowBarAlignment.end,
                        children: [
                          if (!isLast)
                            TextButton(
                              onPressed: onSkip,
                              style: TextButton.styleFrom(
                                  foregroundColor: context.textMuted),
                              child: Text(t('Skip')),
                            ),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              shape: const StadiumBorder(),
                              minimumSize: const Size(120, 48),
                            ),
                            onPressed: onNext,
                            iconAlignment: IconAlignment.end,
                            icon: Icon(
                                isLast
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 20),
                            label: Text(t(isLast ? 'Done' : 'Next')),
                          ),
                        ],
                      ),
                    ]),
              ),
            ),
            if (anchored)
              Positioned(
                left: (center - left - 8).clamp(24.0, width - 40),
                top: below ? -7 : null,
                bottom: below ? null : -7,
                child: Transform.rotate(
                    angle: math.pi / 4,
                    child: ColoredBox(
                        color: context.cardColor,
                        child: const SizedBox.square(dimension: 16))),
              ),
          ]),
        ),
      ),
    ]);
  }
}

class _Spotlight extends CustomPainter {
  const _Spotlight(this.target, this.profile);
  final Rect? target;
  final bool profile;

  @override
  void paint(Canvas canvas, Size size) {
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    final rect = target;
    if (rect != null) {
      final frame = profile ? rect.inflate(4) : rect.deflate(1.5);
      final hole = RRect.fromRectAndRadius(
          frame, Radius.circular(profile ? frame.height / 2 : 13));
      mask.addRRect(hole);
      canvas.drawPath(mask, Paint()..color = const Color(0x99052521));
      canvas.drawRRect(
          hole,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = const Color(0xff7ce7cb));
    } else {
      canvas.drawPath(mask, Paint()..color = const Color(0x99052521));
    }
  }

  @override
  bool shouldRepaint(_Spotlight oldDelegate) =>
      target != oldDelegate.target || profile != oldDelegate.profile;
}
