import 'package:flutter/material.dart';

import 'design.dart';
import 'strings.dart';

const seenGuideTourKey = 'seenGuideTour';

class TourStep {
  const TourStep({
    required this.tab,
    required this.tabName,
    required this.alignment,
    required this.icon,
    required this.accent,
    required this.background,
    required this.title,
    required this.body,
  });

  final int tab;
  final String tabName;
  final Alignment alignment;
  final IconData icon;
  final Color accent;
  final Color background;
  final String title;
  final String body;
}

const guideTourSteps = <TourStep>[
  TourStep(
    tab: 0,
    tabName: 'Today',
    alignment: Alignment.bottomCenter,
    icon: Icons.person_outline_rounded,
    accent: teal,
    background: mint,
    title: 'Patient Profile',
    body:
        'Tap your name at the top right to switch between family members or add a new profile.',
  ),
  TourStep(
    tab: 0,
    tabName: 'Today',
    alignment: Alignment.bottomCenter,
    icon: Icons.today_rounded,
    accent: teal,
    background: mint,
    title: "Today's Doses",
    body:
        'See all scheduled medicines for today. Tap Taken to log intake (stock auto-deducts), Skip to miss, or Undo to revert.',
  ),
  TourStep(
    tab: 1,
    tabName: 'Medicines',
    alignment: Alignment.bottomCenter,
    icon: Icons.medication_rounded,
    accent: teal,
    background: Color(0xffe0f2f1),
    title: 'Medicines & Stock',
    body:
        'Tap Add medicine to pick Tablet/Capsule (no), Syrup (ml), or Other, set Course days or Lifetime, and use Once / Twice / 3 times presets. Use Restock or the ⋮ menu to Edit, Edit Qty, Archive, or Delete.',
  ),
  TourStep(
    tab: 2,
    tabName: 'Health',
    alignment: Alignment.bottomCenter,
    icon: Icons.monitor_heart_rounded,
    accent: Color(0xffc04a2b),
    background: Color(0xfffdecec),
    title: 'Health Tracking & PDF',
    body:
        'Tap Add to record daily Blood Pressure and Blood Sugar (mg/dL or mmol/L). Filter Daily to Yearly or Custom, inspect trend charts, and tap PDF to export a printable report.',
  ),
  TourStep(
    tab: 3,
    tabName: 'History',
    alignment: Alignment.bottomCenter,
    icon: Icons.history_rounded,
    accent: Color(0xff38598e),
    background: Color(0xffe9f1fe),
    title: 'Dose History',
    body:
        'Use the date arrows or calendar picker to review past days, check Taken/Skipped doses, or undo any entry.',
  ),
  TourStep(
    tab: 4,
    tabName: 'Settings',
    alignment: Alignment.bottomCenter,
    icon: Icons.settings_rounded,
    accent: amber,
    background: cream,
    title: 'Settings, Alarms & Backup',
    body:
        'Switch language (English, Marathi, Hindi), enable device alarm reminders and precise alarms, test alerts, and save/restore encrypted local backups. Replay this guide anytime under App guide.',
  ),
];

/// Floating interactive popup card docked cleanly at the bottom so the actual
/// live screen above remains clearly visible for every step.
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
        // Light scrim blocks accidental background taps while keeping the screen readable.
        Positioned.fill(
          child: AbsorbPointer(
            child: ColoredBox(color: const Color(0x330c2622)),
          ),
        ),
        Align(
          alignment: step.alignment,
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
                child: Material(
                  elevation: 12,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: BorderSide(color: teal.withValues(alpha: 0.35), width: 1.5),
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
                                color: mint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${stepIndex + 1} / $total · ${t(step.tabName)}',
                                style: const TextStyle(
                                  color: teal,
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
                                color: step.background,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t(step.title), style: theme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text(
                                    t(step.body),
                                    style: theme.bodyMedium?.copyWith(
                                      color: muted,
                                      fontSize: 13.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (var i = 0; i < total; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(right: 5),
                                height: 6,
                                width: i == stepIndex ? 18 : 6,
                                decoration: BoxDecoration(
                                  color: i == stepIndex ? teal : line,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            const Spacer(),
                            PressScale(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(120, 42),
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
      ],
    );
  }
}
