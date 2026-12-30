import 'dart:ui';

import 'package:flutter/material.dart';

import 'design.dart';
import 'strings.dart';

const seenGuideTourKey = 'seenGuideTour';

class TourStep {
  const TourStep({
    required this.tab,
    required this.tabName,
    required this.icon,
    required this.accent,
    required this.background,
    required this.title,
    required this.points,
  });

  final int tab;
  final String tabName;
  final IconData icon;
  final Color accent;
  final Color background;
  final String title;
  final List<String> points;
}

const guideTourSteps = <TourStep>[
  TourStep(
    tab: 0,
    tabName: 'Today',
    icon: Icons.person_outline_rounded,
    accent: teal,
    background: mint,
    title: 'Patient Profile',
    points: [
      'Tap your name at the top.',
      'Switch or add family profiles.',
    ],
  ),
  TourStep(
    tab: 0,
    tabName: 'Today',
    icon: Icons.today_rounded,
    accent: teal,
    background: mint,
    title: "Today's Doses",
    points: [
      'Taken: marks dose & reduces Qty.',
      'Skip: skips dose without changing Qty.',
      'Undo: reverses any marked dose.',
    ],
  ),
  TourStep(
    tab: 1,
    tabName: 'Medicines',
    icon: Icons.medication_rounded,
    accent: teal,
    background: Color(0xffe0f2f1),
    title: 'Medicines & Stock',
    points: [
      'Tablet/Capsule uses no; Syrup uses ml.',
      'Pick Course days or Lifetime.',
      'Use Once / Twice / 3 times presets.',
      'Tap ⋮ to Edit, Archive, or Delete.',
    ],
  ),
  TourStep(
    tab: 2,
    tabName: 'Health',
    icon: Icons.monitor_heart_rounded,
    accent: Color(0xffc04a2b),
    background: Color(0xfffdecec),
    title: 'Health Tracking & PDF',
    points: [
      'Add daily BP & Blood Sugar (mg/dL).',
      'Filter Daily, Weekly, Monthly or Yearly.',
      'Tap PDF to save a printable report.',
    ],
  ),
  TourStep(
    tab: 3,
    tabName: 'History',
    icon: Icons.history_rounded,
    accent: Color(0xff38598e),
    background: Color(0xffe9f1fe),
    title: 'Dose History',
    points: [
      'Use arrows or calendar to pick a date.',
      'View past Taken / Skipped doses or Undo.',
    ],
  ),
  TourStep(
    tab: 4,
    tabName: 'Settings',
    icon: Icons.settings_rounded,
    accent: amber,
    background: cream,
    title: 'Settings, Alarms & Backup',
    points: [
      'Choose English, Marathi, or Hindi.',
      'Turn on alarm reminders & test alert.',
      'Save/restore encrypted local backup.',
    ],
  ),
];

/// Translucent glass-style bottom popup guide so the live screen above
/// stays clearly visible while each feature is explained in simple bullets.
class GuideTourPopup extends StatelessWidget {
  const GuideTourPopup({
    super.key,
    required this.stepIndex,
    required this.onNext,
    required this.onSkip,
  });

  final int stepIndex;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final step = guideTourSteps[stepIndex];
    final total = guideTourSteps.length;
    final isLast = stepIndex == total - 1;
    final theme = Theme.of(context).textTheme;

    return Stack(
      children: [
        // Transparent tap blocker keeps the live screen 100% clear while preventing accidental tab switches.
        const Positioned.fill(
          child: AbsorbPointer(
            child: ColoredBox(color: Colors.transparent),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: TweenAnimationBuilder<double>(
                key: ValueKey(stepIndex),
                tween: Tween(begin: 0.96, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) => Opacity(
                  opacity: ((scale - 0.96) / 0.04).clamp(0.0, 1.0),
                  child: Transform.scale(scale: scale, child: child),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Material(
                      color: context.cardColor.withValues(alpha: 0.88),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                        side: BorderSide(
                          color: context.accent.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: context.accentBg
                                        .withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${stepIndex + 1} / $total · ${t(step.tabName)}',
                                    style: TextStyle(
                                      color: context.accent,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  onPressed: onSkip,
                                  child: Text(t('Skip')),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    color: step.background
                                        .withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    step.icon,
                                    color: step.accent,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(t(step.title),
                                          style: theme.titleMedium),
                                      const SizedBox(height: 6),
                                      for (final point in step.points)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 4),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 6),
                                                child: Icon(
                                                  Icons.circle,
                                                  size: 6,
                                                  color: context.accent,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  t(point),
                                                  style: theme.bodyMedium
                                                      ?.copyWith(
                                                    color: context.textPrimary,
                                                    fontSize: 13.5,
                                                    height: 1.35,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                for (var i = 0; i < total; i++)
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.only(right: 5),
                                    height: 6,
                                    width: i == stepIndex ? 18 : 6,
                                    decoration: BoxDecoration(
                                      color: i == stepIndex
                                          ? context.accent
                                          : context.cardBorder,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                const Spacer(),
                                PressScale(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(116, 40),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                    ),
                                    onPressed: onNext,
                                    icon: Icon(
                                      isLast
                                          ? Icons.check_rounded
                                          : Icons.arrow_forward_rounded,
                                      size: 18,
                                    ),
                                    label: Text(t(isLast ? 'Done' : 'Next')),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
