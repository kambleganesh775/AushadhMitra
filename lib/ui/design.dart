import 'package:flutter/material.dart';

const teal = Color(0xff00695c);
const ink = Color(0xff133832);
const muted = Color(0xff516965);
const mint = Color(0xffdcf4ec);
const line = Color(0xffdeebe7);
const amber = Color(0xff884304);
const cream = Color(0xffffefd9);

ThemeData diaryTheme() {
  final colors = ColorScheme.fromSeed(seedColor: teal).copyWith(
    primary: teal,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: ink,
    onSurfaceVariant: muted,
    outlineVariant: line,
    secondaryContainer: mint,
    onSecondaryContainer: teal,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: colors);
  final type = base.textTheme;
  final button =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xffafc7c0)),
  );
  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xfff2f7f6),
    textTheme: type.copyWith(
      headlineSmall: type.headlineSmall!.copyWith(fontWeight: FontWeight.w700),
      titleLarge: type.titleLarge!.copyWith(fontWeight: FontWeight.w700),
      titleMedium:
          type.titleMedium!.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
      bodyMedium: type.bodyMedium!.copyWith(fontSize: 15, height: 1.45),
      labelLarge:
          type.labelLarge!.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xfff2f7f6),
      foregroundColor: ink,
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: mint,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
            color: selected ? teal : muted,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500);
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
      shape: button,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
      shape: button,
      minimumSize: const Size(48, 48),
      side: const BorderSide(color: Color(0xffb5d3cc)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    )),
    inputDecorationTheme: InputDecorationTheme(
      border: border,
      enabledBorder: border,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      errorMaxLines: 3,
    ),
    dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

class Panel extends StatelessWidget {
  const Panel(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: line)),
          clipBehavior: Clip.antiAlias,
          child: Padding(padding: padding, child: child),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.icon});
  final String text;
  final Widget? action;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12, top: 4),
        child: OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          overflowSpacing: 8,
          children: [
            Semantics(
                header: true,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (icon != null) ...[
                    Icon(icon, color: teal),
                    const SizedBox(width: 10)
                  ],
                  Flexible(
                      child: Text(text,
                          style: icon == null
                              ? Theme.of(context).textTheme.titleLarge
                              : Theme.of(context).textTheme.titleMedium)),
                ])),
            if (action != null) action!,
          ],
        ),
      );
}

class StatusLabel extends StatelessWidget {
  const StatusLabel(this.text, this.icon,
      {super.key, this.color = teal, this.background = mint});
  final String text;
  final IconData icon;
  final Color color;
  final Color background;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            color: background, borderRadius: BorderRadius.circular(12)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: color, size: 17),
              const SizedBox(width: 5),
              Flexible(
                  child: Text(text,
                      style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w600))),
            ])),
      );
}

String displayNumber(BuildContext context, num value) {
  final local = MaterialLocalizations.of(context);
  final digits = value.toString().replaceFirst(RegExp(r'\.0$'), '');
  return digits.replaceAllMapped(
      RegExp('[0-9]'), (match) => local.formatDecimal(int.parse(match[0]!)));
}

String dateAndTime(BuildContext context, DateTime date) {
  final local = MaterialLocalizations.of(context);
  return '${local.formatShortDate(date)} · ${TimeOfDay.fromDateTime(date).format(context)}';
}

String displayTime(BuildContext context, String time) {
  final parts = time.split(':');
  return TimeOfDay(hour: int.parse(parts.first), minute: int.parse(parts.last))
      .format(context);
}

/// Smooth slide-up + fade route used for forms and secondary pages.
Route<T> diaryPageRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 210),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );

/// Finite staggered fade + vertical slide entrance for cards and sections.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.distance = 12,
  });

  final Widget child;
  final int index;
  final double distance;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final delayMs = (index.clamp(0, 6)) * 35;
    final totalMs = 240 + delayMs;
    final startFrac = delayMs / totalMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(startFrac, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, distance * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Subtle press-down scale feedback for interactive pills and buttons.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
