import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/repository.dart';
import '../data/schedule.dart';
import 'design.dart';
import 'illustration.dart';
import 'strings.dart';

class PatientHeader extends StatelessWidget {
  final Key? profileKey;
  const PatientHeader({super.key, this.profileKey, required this.name, required this.onTap});
  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, top: 2),
      child: OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        spacing: 8,
        overflowSpacing: 8,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                  color: teal, borderRadius: BorderRadius.circular(13)),
              child: const Icon(Icons.health_and_safety_rounded,
                  color: Colors.white, size: 27),
            ),
            const SizedBox(width: 10),
            Flexible(
                child: Text(t('Aushadh Mitra'),
                    style: Theme.of(context).textTheme.titleLarge)),
          ]),
          Tooltip(
              message: t('Patient'),
              child: PressScale(
                enabled: onTap != null,
                child: OutlinedButton(
                  key: profileKey,
                  style: OutlinedButton.styleFrom(
                      backgroundColor: context.cardColor,
                      side: BorderSide(color: context.cardBorder),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8)),
                  onPressed: onTap == null
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onTap!();
                        },
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    CircleAvatar(
                        backgroundColor: context.accentBg,
                        radius: 15,
                        child: Icon(Icons.person_rounded,
                            size: 20, color: context.accent)),
                    const SizedBox(width: 7),
                    Flexible(
                        child: Text(name,
                            style: TextStyle(color: context.textPrimary))),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                  ]),
                ),
              )),
        ],
      ),
    );
  }
}

class DailySummary extends StatelessWidget {
  const DailySummary({super.key, required this.day, required this.doses});
  final DateTime day;
  final List<Data> doses;
  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final taken = doses.where((d) => d['status'] == 'Taken').length;
    final total = doses.length;
    final theme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(20, 20, 10, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
            colors: [Color(0xff00574f), Color(0xff007b69)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final showArt = constraints.maxWidth >= 250 &&
            MediaQuery.textScalerOf(context).scale(16) < 24;
        final artSize = (constraints.maxWidth * .43).clamp(100.0, 154.0);
        return Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(MaterialLocalizations.of(context).formatFullDate(day),
                    style: theme.bodyMedium!.copyWith(
                        color: const Color(0xffcdfff2),
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 7),
                Text(t("Today's doses"),
                    style: theme.headlineSmall!.copyWith(color: Colors.white)),
                const SizedBox(height: 12),
                if (total == 0)
                  Text(t('No doses scheduled'),
                      style: theme.bodyMedium!.copyWith(color: Colors.white))
                else ...[
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                        '${displayNumber(context, taken)} / ${displayNumber(context, total)}  ${t('Taken')}',
                        key: ValueKey((taken, total)),
                        style: theme.titleMedium!.copyWith(color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: taken / total),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, __) => LinearProgressIndicator(
                        value: value,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(10),
                        backgroundColor: const Color(0x44ffffff),
                        color: const Color(0xff91f0cb)),
                  ),
                ],
              ])),
          if (showArt)
            CustomPaint(
                size: Size.square(artSize),
                painter: const MedicineIllustration()),
        ]);
      }),
    );
  }
}

class ReminderBanner extends StatelessWidget {
  const ReminderBanner(
      {super.key,
      required this.until,
      required this.warning,
      this.paused = false,
      this.onTap});
  final DateTime? until;
  final bool paused;
  final String? warning;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Material(
      color: warning == null
          ? (context.isDark ? darkMint : const Color(0xffe0f1ed))
          : context.warnBg,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
            child: Row(children: [
              Icon(
                  warning == null
                      ? Icons.notifications_none_rounded
                      : Icons.notifications_paused_outlined,
                  color: warning == null ? teal : amber),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    if (warning != null)
                      Text(t(warning!),
                          style: TextStyle(
                              color: context.warnColor,
                              fontWeight: FontWeight.bold)),
                    Text(
                        until == null
                            ? t(paused
                                ? 'Reminders are off'
                                : 'No reminders scheduled')
                            : '${t('Scheduled through')} · ${dateAndTime(context, until!.toLocal())}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    if (until != null || onTap != null)
                      Text(
                          t(until != null
                              ? 'Open app regularly to renew reminders.'
                              : 'Notification settings'),
                          style: TextStyle(
                              color: context.textMuted, fontSize: 13)),
                  ])),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: context.accent),
            ]),
          )),
    );
  }
}

class EmptyDiary extends StatelessWidget {
  const EmptyDiary({super.key, required this.noMedicines, this.addButton});
  final bool noMedicines;
  final Widget? addButton;
  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return Panel(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          CircleAvatar(
              radius: 32,
              backgroundColor: context.accentBg,
              child: Icon(
                  noMedicines
                      ? Icons.medication_outlined
                      : Icons.event_available_rounded,
                  color: context.accent,
                  size: 34)),
          const SizedBox(height: 16),
          Text(t(noMedicines ? 'No medicines yet' : 'No doses for this day'),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center),
          if (noMedicines) ...[
            const SizedBox(height: 6),
            Text(t('Add your first medicine to see your daily schedule.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: context.textMuted)),
          ],
          if (addButton != null) ...[const SizedBox(height: 20), addButton!],
        ]));
  }
}

class DoseCard extends StatelessWidget {
  const DoseCard(
      {super.key,
      required this.dose,
      required this.notes,
      required this.onMark});
  final Data dose;
  final String notes;
  final ValueChanged<String>? onMark;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context).textTheme;
    final stored = dose['status'] as String;
    final pending = stored == 'Pending';
    final due = DateTime.fromMillisecondsSinceEpoch(dose['due'] as int);
    final status =
        pending && due.isBefore(DateTime.now()) ? 'Not recorded' : stored;
    final dayTime = due.hour >= 6 && due.hour < 18;
    final takenAt = dose['taken_at'] as int?;
    return Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          overflowSpacing: 8,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(dayTime ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded,
                  size: 21,
                  color: dayTime
                      ? const Color(0xffd57c13)
                      : const Color(0xff7468b5)),
              const SizedBox(width: 8),
              Flexible(
                  child: Text(displayTime(context, dose['time'] as String),
                      style: theme.titleMedium)),
            ]),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(
                key: ValueKey(status),
                child: switch (status) {
                  'Taken' => StatusLabel(t(status), Icons.check_circle_rounded),
                  'Skipped' => StatusLabel(t(status), Icons.skip_next_rounded,
                      color: context.textMuted,
                      background: context.isDark
                          ? const Color(0xff233330)
                          : const Color(0xffeef2f2)),
                  'Not recorded' => StatusLabel(t(status), Icons.history_rounded,
                      color: context.warnColor, background: context.warnBg),
                  _ => StatusLabel(t(status), Icons.schedule_rounded,
                      color: context.isDark
                          ? const Color(0xff90caf9)
                          : const Color(0xff38598e),
                      background: context.isDark
                          ? const Color(0xff1b2d42)
                          : const Color(0xffe9f1fe)),
                },
              ),
            ),
          ]),
      const SizedBox(height: 12),
      Text(dose['name'] as String,
          style: theme.titleLarge!.copyWith(fontSize: 20)),
      const SizedBox(height: 3),
      Text(dose['label'] as String, style: theme.bodyLarge),
      if (notes.isNotEmpty)
        Text(notes, style: TextStyle(color: context.textMuted)),
      const SizedBox(height: 14),
      AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topLeft,
        child: pending
            ? OverflowBar(spacing: 10, overflowSpacing: 8, children: [
                PressScale(
                  enabled: onMark != null,
                  child: FilledButton.icon(
                      onPressed: onMark == null
                          ? null
                          : () {
                              HapticFeedback.lightImpact();
                              onMark!('Taken');
                            },
                      icon: const Icon(Icons.check_rounded),
                      label: Text(t('Taken'))),
                ),
                PressScale(
                  enabled: onMark != null,
                  child: OutlinedButton.icon(
                      onPressed: onMark == null
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              onMark!('Skipped');
                            },
                      icon: const Icon(Icons.skip_next_rounded),
                      label: Text(t('Skip'))),
                ),
              ])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(),
                  OverflowBar(
                      alignment: MainAxisAlignment.spaceBetween,
                      spacing: 6,
                      children: [
                        if (takenAt != null)
                          Text(
                              dateAndTime(
                                  context,
                                  DateTime.fromMillisecondsSinceEpoch(takenAt)),
                              style: theme.bodySmall!
                                  .copyWith(color: context.textMuted)),
                        TextButton.icon(
                            onPressed: onMark == null
                                ? null
                                : () {
                                    HapticFeedback.selectionClick();
                                    onMark!('Pending');
                                  },
                            icon: const Icon(Icons.undo_rounded),
                            label: Text(t('Undo'))),
                      ]),
                ],
              ),
      ),
    ]));
  }
}

class InventoryCard extends StatelessWidget {
  const InventoryCard(
      {super.key,
      required this.medicine,
      required this.onStock,
      required this.onHistory,
      required this.onArchive,
      required this.onDelete,
      this.onEdit});
  final Data medicine;
  final ValueChanged<bool>? onStock;
  final VoidCallback? onHistory;
  final VoidCallback? onArchive;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final theme = Theme.of(context).textTheme;
    final local = MaterialLocalizations.of(context);
    final created =
        local.formatShortDate(DateTime.parse(medicine['created'] as String));
    final restocked = medicine['restock_day'] as String?;
    final stock = medicine['stock'] as num;
    final archived = medicine['archived_at'] != null;
    final low = !archived && stock <= (medicine['low'] as num);
    final times = (jsonDecode(medicine['times'] as String) as List)
        .cast<String>()
        .map((time) => displayTime(context, time))
        .join(', ');
    return Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
          CircleAvatar(
              backgroundColor: archived ? context.cardBorder : context.accentBg,
              child: Icon(
                  archived
                      ? Icons.archive_outlined
                      : medicine['unit'] == 'ml'
                          ? Icons.water_drop_outlined
                          : Icons.medication_outlined,
                  color: archived ? context.textMuted : context.accent)),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(medicine['name'] as String, style: theme.titleMedium),
          Text(medicine['dose'] as String),
        ])),
        PopupMenuButton<String>(
          enabled: archived
              ? onDelete != null
              : (onEdit != null ||
                  onStock != null ||
                  onArchive != null ||
                  onDelete != null),
          itemBuilder: (context) => [
            if (!archived) ...[
              if (onEdit != null)
                PopupMenuItem(value: 'edit', child: Text(t('Edit'))),
              PopupMenuItem(value: 'stock', child: Text(t('Edit Qty'))),
              PopupMenuItem(value: 'archive', child: Text(t('Archive'))),
            ],
            PopupMenuItem(
              value: 'delete',
              child: Text(
                t('Delete'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
          onSelected: (action) => switch (action) {
            'edit' => onEdit?.call(),
            'archive' => onArchive?.call(),
            'delete' => onDelete?.call(),
            _ => onStock?.call(true),
          },
        ),
      ]),
      const SizedBox(height: 14),
      Text("${t(medicine['frequency'] as String)} · $times",
          style: TextStyle(color: context.textMuted)),
      Builder(builder: (context) {
        final end = medicine['end'] as String?;
        final label = end == null
            ? t('Lifetime')
            : '${displayNumber(context, dayDistance(DateTime.parse(medicine['start'] as String), DateTime.parse(end)) + 1)} ${t('days')}';
        return Text("${t('Medicine course')} · $label",
            style: TextStyle(color: context.textMuted));
      }),
      if ((medicine['instructions'] as String).isNotEmpty)
        Text(medicine['instructions'] as String),
      const SizedBox(height: 8),
      Row(children: [
        Icon(Icons.event_outlined, size: 18, color: context.textMuted),
        const SizedBox(width: 8),
        Expanded(
            child: Text("${t('Date added')} · $created",
                style: TextStyle(color: context.textMuted))),
      ]),
      const SizedBox(height: 12),
      const Divider(),
      const SizedBox(height: 12),
      OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          overflowSpacing: 8,
          children: [
            Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      "${t('Qty')} · ${displayNumber(context, stock)} ${medicine['unit']}",
                      style: theme.labelLarge),
                  if (low)
                    Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: FadeSlideIn(
                          distance: 4,
                          child: StatusLabel(
                              t('Low Qty'), Icons.warning_amber_rounded,
                              color: context.warnColor,
                              background: context.warnBg),
                        )),
                ]),
            if (archived)
              Text(t('Archived'), style: TextStyle(color: context.textMuted))
            else
              FilledButton.tonalIcon(
                  onPressed: onStock == null ? null : () => onStock!(false),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(t('Restock'))),
          ]),
      if (restocked != null) ...[
        const SizedBox(height: 12),
        Material(
          color: context.softBg,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: Icon(Icons.history_rounded, color: context.accent),
            title: Text(t('Last restock'), style: theme.labelLarge),
            subtitle: Text(
                "${local.formatShortDate(DateTime.parse(restocked))} · +${displayNumber(context, medicine['restock_amount'] as num)} ${medicine['unit']}"),
            trailing: Icon(Icons.chevron_right_rounded, color: context.accent),
            onTap: onHistory,
          ),
        ),
      ],
    ]));
  }
}
