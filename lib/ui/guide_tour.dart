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
    hint: 'Tap here to switch or add family profiles.',
  ),
  TourStep(
    tab: 0,
    tabName: 'Today',
    icon: Icons.today_rounded,
    title: "Today's Doses",
    hint: 'Tap here to see doses & mark Taken / Skip / Undo.',
  ),
  TourStep(
    tab: 1,
    tabName: 'Medicines',
    icon: Icons.medication_rounded,
    title: 'Medicines & Stock',
    hint: 'Add Tablet (no) / Syrup (ml), presets, Restock & ⋮ Edit/Delete.',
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

/// Coach-mark overlay that highlights the real target button/tab with a
/// glowing ring, pointing hand icon, and a compact tooltip bubble — matching
/// the reference visual style while keeping the real screen fully visible.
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
    final rect = targetRect;
    final isTopTarget = rect != null && rect.center.dy < screen.height * 0.45;
    final accent = context.accent;

    return Stack(
      children: [
        // Subtle transparent tap shield — blocks stray taps without hiding the UI.
        const Positioned.fill(
          child: AbsorbPointer(
            child: ColoredBox(color: Color(0x14000000)),
          ),
        ),

        // Glowing highlight ring directly around the real target button / tab.
        if (rect != null)
          Positioned(
            left: (rect.left - 4).clamp(4.0, screen.width),
            top: (rect.top - 4).clamp(4.0, screen.height),
            width: rect.width + 8,
            height: rect.height + 8,
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                key: ValueKey('ring-$stepIndex'),
                tween: Tween(begin: 0.9, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                builder: (_, s, child) => Transform.scale(scale: s, child: child),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: accent, width: 2.5),
                    color: accent.withValues(alpha: 0.10),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.35),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // Pointing hand icon next to the highlighted target.
        if (rect != null)
          Positioned(
            left: (rect.center.dx - 18).clamp(8.0, screen.width - 44),
            top: isTopTarget
                ? rect.bottom + 4
                : (rect.top - 42).clamp(8.0, screen.height - 44),
            child: IgnorePointer(
              child: Transform.rotate(
                angle: isTopTarget ? 0 : 3.14159,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.touch_app_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),

        // Compact floating tooltip bubble positioned away from the target.
        Positioned(
          left: 16,
          right: 16,
          top: isTopTarget ? rect.bottom + 50 : null,
          bottom: !isTopTarget
              ? (rect != null
                  ? (screen.height - rect.top + 50).clamp(16.0, screen.height - 200)
                  : 96.0)
              : null,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: context.isDark ? 0.5 : 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(step.icon, color: accent, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${stepIndex + 1}/$total · ${t(step.title)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: context.textPrimary),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            onPressed: onSkip,
                            child: Text(t('Skip')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t(step.hint),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: context.textMuted,
                              fontSize: 13.5,
                              height: 1.35,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (var i = 0; i < total; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.only(right: 4),
                              height: 5,
                              width: i == stepIndex ? 16 : 5,
                              decoration: BoxDecoration(
                                color: i == stepIndex
                                    ? accent
                                    : context.cardBorder,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          const Spacer(),
                          PressScale(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(96, 36),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                              ),
                              onPressed: onNext,
                              icon: Icon(
                                isLast
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 17,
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
      ],
    );
  }
}
