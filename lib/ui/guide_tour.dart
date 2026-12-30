import 'package:flutter/material.dart';

import 'design.dart';
import 'strings.dart';

const seenGuideTourKey = 'seenGuideTour';

class TourStep {
  const TourStep({
    required this.tab,
    required this.icon,
    required this.accent,
    required this.background,
    required this.title,
    required this.body,
  });

  final int tab;
  final IconData icon;
  final Color accent;
  final Color background;
  final String title;
  final String body;
}

const guideTourSteps = <TourStep>[
  TourStep(
    tab: 0,
    icon: Icons.person_outline_rounded,
    accent: teal,
    background: mint,
    title: 'Patient Profile',
    body:
        'Tap your name at the top right to switch between family members or add a new profile.',
  ),
  TourStep(
    tab: 0,
    icon: Icons.today_rounded,
    accent: teal,
    background: mint,
    title: "Today's Doses",
    body:
        'See all scheduled medicines for today. Tap Taken to log intake (stock auto-deducts), Skip to miss, or Undo to revert.',
  ),
  TourStep(
    tab: 1,
    icon: Icons.medication_rounded,
    accent: teal,
    background: Color(0xffe0f2f1),
    title: 'Medicines & Stock',
    body:
        'Tap Add medicine to pick Tablet/Capsule (no), Syrup (ml), or Other, set Course days or Lifetime, and use Once / Twice / 3 times presets. Use Restock or the ⋮ menu to Edit, Edit Qty, Archive, or Delete.',
  ),
  TourStep(
    tab: 2,
    icon: Icons.monitor_heart_rounded,
    accent: Color(0xffc04a2b),
    background: Color(0xfffdecec),
    title: 'Health Tracking & PDF',
    body:
        'Tap Add to record daily Blood Pressure and Blood Sugar (mg/dL or mmol/L). Filter Daily to Yearly or Custom, inspect trend charts, and tap PDF to export a printable report.',
  ),
  TourStep(
    tab: 3,
    icon: Icons.history_rounded,
    accent: Color(0xff38598e),
    background: Color(0xffe9f1fe),
    title: 'Dose History',
    body:
        'Use the date arrows or calendar picker to review past days, check Taken/Skipped doses, or undo any entry.',
  ),
  TourStep(
    tab: 4,
    icon: Icons.settings_rounded,
    accent: amber,
    background: cream,
    title: 'Settings, Alarms & Backup',
    body:
        'Switch language (English, Marathi, Hindi), enable device alarm reminders and precise alarms, test alerts, and save/restore encrypted local backups. Replay this guide anytime under App guide.',
  ),
];

/// Floating interactive popup card shown above the live screen for each step.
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
        // Dim the background gently while keeping the bottom NavigationBar visible.
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(color: const Color(0x550c2622)),
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.94, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) => Opacity(
                  opacity: ((scale - 0.94) / 0.06).clamp(0.0, 1.0),
                  child: Transform.scale(scale: scale, child: child),
                ),
                child: Material(
                  elevation: 10,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: const BorderSide(color: line, width: 1.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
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
                                '${stepIndex + 1} / $total',
                                style: const TextStyle(
                                  color: teal,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: onSkip,
                              child: Text(t('Skip')),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AnimatedSwitcher(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          switchInCurve: Curves.easeOutCubic,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.04, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                          child: Row(
                            key: ValueKey(stepIndex),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 52,
                                width: 52,
                                decoration: BoxDecoration(
                                  color: step.background,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  step.icon,
                                  color: step.accent,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t(step.title), style: theme.titleLarge),
                                    const SizedBox(height: 6),
                                    Text(
                                      t(step.body),
                                      style: theme.bodyMedium?.copyWith(
                                        color: muted,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < total; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                height: 6,
                                width: i == stepIndex ? 20 : 6,
                                decoration: BoxDecoration(
                                  color: i == stepIndex ? teal : line,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        PressScale(
                          child: FilledButton.icon(
                            onPressed: onNext,
                            icon: Icon(
                              isLast
                                  ? Icons.check_rounded
                                  : Icons.close_rounded,
                            ),
                            label: Text(t(isLast ? 'Done' : 'Close & Next')),
                          ),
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
