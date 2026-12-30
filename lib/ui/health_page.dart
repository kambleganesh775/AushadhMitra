import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/health.dart';
import '../data/repository.dart';
import '../data/schedule.dart';
import '../services/backup_files.dart';
import '../services/controller.dart';
import '../services/health_pdf.dart';
import 'design.dart';
import 'diary_cards.dart';
import 'health_chart.dart';
import 'health_form.dart';
import 'strings.dart';

class HealthPage extends ConsumerStatefulWidget {
  const HealthPage({
    super.key,
    required this.patient,
    required this.patientName,
    required this.onPatientTap,
  });

  final int patient;
  final String patientName;
  final VoidCallback? onPatientTap;

  @override
  ConsumerState<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends ConsumerState<HealthPage> {
  HealthPeriod period = HealthPeriod.weekly;
  DateTime anchor = localDay(DateTime.now());
  DateTime? customStart;
  DateTime? customEnd;
  String chartKind = 'bp';
  String sugarUnit = 'mg/dL';
  bool exporting = false;
  int revision = 0;
  (int, String, String, int, int)? _requestKey;
  Future<List<Data>>? _recordsFuture;

  String t(String s) => context.tr(s);

  (DateTime, DateTime) get bounds => periodBounds(
        period,
        anchor: anchor,
        customStart: customStart,
        customEnd: customEnd,
      );

  Future<void> openForm({String initialKind = 'bp', Data? existing}) async {
    final saved = await Navigator.of(context).push<bool>(
      diaryPageRoute(
        HealthRecordForm(
          patient: widget.patient,
          patientName: widget.patientName,
          initialKind: initialKind,
          defaultSugarUnit: sugarUnit,
          existing: existing,
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() => revision++);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t('Health record saved.'))),
      );
    }
  }

  Future<void> deleteRecord(Data r) async {
    final confirm = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(t('Delete health record?')),
            content: Text(
              r['kind'] == 'bp'
                  ? '${r['systolic']}/${r['diastolic']} mmHg'
                  : '${formatGlucose((r['glucose'] as num).toDouble(), r['glucose_unit'] as String)} ${r['glucose_unit']}',
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: Text(t('Cancel'))),
              FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(c).colorScheme.error),
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(t('Delete'))),
            ],
          ),
        ) ??
        false;
    if (!confirm || !mounted) return;
    try {
      await ref.read(repoProvider).deleteHealthRecord(r['id'] as int, widget.patient);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(t('Action failed. Check the input or device settings.')),
        ));
      }
      return;
    }
    if (!mounted) return;
    setState(() => revision++);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t('Health record deleted.'))),
    );
  }

  Future<void> pickCustomRange() async {
    final (rawStart, rawEnd) = bounds;
    final first = DateTime(2000);
    final last = DateTime.now().add(const Duration(days: 1));
    var s = rawStart.isBefore(first) ? first : (rawStart.isAfter(last) ? last : rawStart);
    var e = rawEnd.isBefore(s) ? s : (rawEnd.isAfter(last) ? last : rawEnd);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange: DateTimeRange(start: s, end: e),
    );
    if (picked == null || !mounted) return;
    setState(() {
      period = HealthPeriod.custom;
      customStart = picked.start;
      customEnd = picked.end;
    });
  }

  Future<void> exportPdf(List<Data> records) async {
    if (exporting) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Icon(Icons.picture_as_pdf_outlined, color: ctx.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(t('PDF Health Report'),
                      style: Theme.of(ctx).textTheme.titleLarge),
                ),
              ]),
              const SizedBox(height: 6),
              Text(
                t('Share directly on WhatsApp, email, or other apps, or save to your device.'),
                style: TextStyle(color: ctx.textMuted),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.pop(ctx, 'share'),
                icon: const Icon(Icons.share_rounded),
                label: Text(t('Share PDF (WhatsApp & others)')),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(ctx, 'save'),
                icon: const Icon(Icons.download_rounded),
                label: Text(t('Save PDF to device')),
              ),
            ],
          ),
        ),
      ),
    );
    if (action == null || !mounted) return;

    setState(() => exporting = true);
    try {
      final (start, end) = bounds;
      final bytes = await buildHealthReportPdf(
        patientName: widget.patientName,
        period: period,
        start: start,
        end: end,
        records: records,
        sugarUnit: sugarUnit,
      );
      if (!mounted) return;
      final name =
          'Aushadh-Mitra-Health-${period.name}-${dayKey(start)}-to-${dayKey(end)}.pdf';
      if (action == 'share') {
        await BackupFiles.sharePdf(
          bytes,
          name,
          text:
              'Aushadh Mitra Health Report (${widget.patientName}, ${dayKey(start)} to ${dayKey(end)})',
          title: t('Share PDF report'),
        );
      } else {
        final saved = await BackupFiles.savePdf(bytes, name);
        if (mounted && saved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(t('PDF report saved.'))),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('Could not export PDF report.'))),
        );
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  Color _toneColor(HealthTone tone) => switch (tone) {
        HealthTone.normal => context.accent,
        HealthTone.elevated => context.warnColor,
        HealthTone.high =>
          context.isDark ? const Color(0xffff8a80) : const Color(0xffb42318),
        HealthTone.low =>
          context.isDark ? const Color(0xff90caf9) : const Color(0xff38598e),
      };

  Color _toneBg(HealthTone tone) => switch (tone) {
        HealthTone.normal => context.accentBg,
        HealthTone.elevated => context.warnBg,
        HealthTone.high =>
          context.isDark ? const Color(0xff3d1d1d) : const Color(0xfffdecec),
        HealthTone.low =>
          context.isDark ? const Color(0xff1b2d42) : const Color(0xffe9f1fe),
      };

  String _rangeLabel(BuildContext context, DateTime start, DateTime end) {
    final local = MaterialLocalizations.of(context);
    if (dayDistance(start, end) == 0) {
      return local.formatShortDate(start);
    }
    return '${local.formatShortDate(start)} – ${local.formatShortDate(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final (start, end) = bounds;
    final repo = ref.watch(repoProvider);
    final diaryRevision = ref.watch(diaryProvider.select((s) => s.revision));
    final reqKey =
        (widget.patient, dayKey(start), dayKey(end), revision, diaryRevision);
    if (_requestKey != reqKey || _recordsFuture == null) {
      _requestKey = reqKey;
      _recordsFuture = repo.healthRecordsFor(
        widget.patient,
        start: start,
        end: end,
      );
    }
    return FutureBuilder<List<Data>>(
      key: ValueKey(reqKey),
      future: _recordsFuture,
      builder: (context, snap) {
        final records = snap.data ?? const <Data>[];
        final bpStats = BpStats.compute(records);
        final sugarStats = SugarStats.compute(records, sugarUnit);
        final bpChart = buildBpChart(records, period);
        final sugarChart = buildSugarChart(records, period, sugarUnit);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            PatientHeader(
              name: widget.patientName,
              onTap: widget.onPatientTap,
            ),
            SectionTitle(
              t('Health'),
              action: OverflowBar(spacing: 8, children: [
                OutlinedButton.icon(
                  onPressed: exporting || !snap.hasData
                      ? null
                      : () => exportPdf(records),
                  icon: exporting
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.picture_as_pdf_outlined, size: 19),
                  label: Text(t('PDF')),
                ),
                FilledButton.icon(
                  onPressed: () => openForm(initialKind: chartKind),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(t('Add')),
                ),
              ]),
            ),

            // Period filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  for (final p in HealthPeriod.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(t(p.label)),
                        selected: period == p,
                        selectedColor: context.accentBg,
                        onSelected: (_) {
                          if (p == HealthPeriod.custom) {
                            pickCustomRange();
                          } else {
                            setState(() => period = p);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),

            // Date range navigator
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: t('Previous'),
                    onPressed: period == HealthPeriod.custom
                        ? pickCustomRange
                        : () =>
                            setState(() => anchor = shiftAnchor(period, anchor, -1)),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: TextButton.icon(
                      icon: const Icon(Icons.calendar_month_outlined, size: 18),
                      label: Text(
                        _rangeLabel(context, start, end),
                        textAlign: TextAlign.center,
                      ),
                      onPressed: period == HealthPeriod.custom
                          ? pickCustomRange
                          : () async {
                              final first = DateTime(2000);
                              final last =
                                  DateTime.now().add(const Duration(days: 1));
                              var initial = anchor;
                              if (initial.isBefore(first)) initial = first;
                              if (initial.isAfter(last)) initial = last;
                              final d = await showDatePicker(
                                context: context,
                                initialDate: initial,
                                firstDate: first,
                                lastDate: last,
                              );
                              if (d != null && mounted) {
                                setState(() => anchor = d);
                              }
                            },
                    ),
                  ),
                  IconButton(
                    tooltip: t('Next'),
                    onPressed: period == HealthPeriod.custom
                        ? pickCustomRange
                        : () =>
                            setState(() => anchor = shiftAnchor(period, anchor, 1)),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),

            if (snap.hasError)
              Panel(
                child: Column(children: [
                  Text(t('Unable to load records')),
                  TextButton.icon(
                    onPressed: () => setState(() => revision++),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(t('Retry')),
                  ),
                ]),
              )
            else if (!snap.hasData)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              // Dashboard KPI cards
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 480 &&
                      MediaQuery.textScalerOf(context).scale(16) <= 20;
                  final bpCard = _SummaryCard(
                    icon: Icons.favorite_outline_rounded,
                    title: t('Blood Pressure'),
                    value: bpStats == null
                        ? '—'
                        : '${bpStats.latest['systolic']}/${bpStats.latest['diastolic']}',
                    unit: bpStats == null ? '' : 'mmHg',
                    status: bpStats == null
                        ? null
                        : bpStatus(
                            bpStats.latest['systolic'] as int,
                            bpStats.latest['diastolic'] as int,
                          ),
                    lines: bpStats == null
                        ? [t('No BP records')]
                        : [
                            "${t('Average')} · ${bpStats.avgSys.round()}/${bpStats.avgDia.round()} mmHg",
                            "${t('Range')} · ${bpStats.minSys}/${bpStats.minDia}–${bpStats.maxSys}/${bpStats.maxDia}",
                            if (bpStats.avgPulse != null)
                              "${t('Pulse Rate')} · ${bpStats.avgPulse!.round()} BPM",
                            "${t('Records')} · ${bpStats.count}",
                          ],
                    toneColor: _toneColor,
                    toneBg: _toneBg,
                    onAdd: () => openForm(initialKind: 'bp'),
                  );

                  final sugarCard = _SummaryCard(
                    icon: Icons.water_drop_outlined,
                    title: t('Blood Sugar'),
                    value: sugarStats == null
                        ? '—'
                        : formatGlucose(sugarStats.latestValue, sugarUnit),
                    unit: sugarStats == null ? '' : sugarUnit,
                    status: sugarStats == null
                        ? null
                        : sugarStatus(
                            glucoseInUnit(sugarStats.latest, 'mg/dL'),
                            sugarStats.latest['glucose_type'] as String? ??
                                'Random',
                          ),
                    lines: sugarStats == null
                        ? [t('No sugar records')]
                        : [
                            "${t('Average')} · ${formatGlucose(sugarStats.avg, sugarUnit)} $sugarUnit",
                            "${t('Range')} · ${formatGlucose(sugarStats.min, sugarUnit)}–${formatGlucose(sugarStats.max, sugarUnit)}",
                            "${t('Records')} · ${sugarStats.count}",
                          ],
                    toneColor: _toneColor,
                    toneBg: _toneBg,
                    onAdd: () => openForm(initialKind: 'sugar'),
                  );

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: bpCard),
                        const SizedBox(width: 12),
                        Expanded(child: sugarCard),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [bpCard, sugarCard],
                  );
                },
              ),

              // Trend charts
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(
                      t('Trends'),
                      icon: Icons.show_chart_rounded,
                      action: SegmentedButton<String>(
                        segments: [
                          ButtonSegment(
                            value: 'bp',
                            label: Text(t('BP')),
                          ),
                          ButtonSegment(
                            value: 'sugar',
                            label: Text(t('Sugar')),
                          ),
                        ],
                        selected: {chartKind},
                        showSelectedIcon: false,
                        onSelectionChanged: (s) =>
                            setState(() => chartKind = s.first),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: chartKind == 'sugar'
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Wrap(spacing: 8, children: [
                                for (final u in sugarUnits)
                                  ChoiceChip(
                                    label: Text(u),
                                    selected: sugarUnit == u,
                                    selectedColor: context.accentBg,
                                    onSelected: (_) =>
                                        setState(() => sugarUnit = u),
                                  ),
                              ]),
                            )
                          : const SizedBox.shrink(),
                    ),
                    if ((chartKind == 'bp' ? bpChart : sugarChart).isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          t('No readings in this period to chart.'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.textMuted),
                        ),
                      )
                    else if (chartKind == 'bp')
                      HealthTrendChart(
                        points: bpChart,
                        primaryColor: context.isDark
                            ? const Color(0xffff8a65)
                            : const Color(0xffc04a2b),
                        primaryLabel: 'SYS',
                        secondaryColor: context.accent,
                        secondaryLabel: 'DIA',
                        unit: 'mmHg',
                      )
                    else
                      HealthTrendChart(
                        points: sugarChart,
                        primaryColor: context.accent,
                        primaryLabel: t('Blood Sugar'),
                        unit: sugarUnit,
                      ),
                  ],
                ),
              ),

              // Standard reference ranges card
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    leading: Icon(Icons.info_outline_rounded,
                        color: context.accent),
                    title: Text(
                      t('Standard reference ranges'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      t('BP (mmHg) & Blood Sugar guide'),
                      style: TextStyle(color: context.textMuted, fontSize: 12.5),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          t('Blood Pressure'),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final r in bpStandardRanges)
                        _RangeRow(
                          label: t(r.label),
                          range: r.range,
                          color: _toneColor(r.tone),
                          background: _toneBg(r.tone),
                        ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${t('Blood Sugar')} · ${t('Fasting')} ($sugarUnit)',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final r
                          in sugarStandardRanges(sugarUnit, fasting: true))
                        _RangeRow(
                          label: t(r.label),
                          range: r.range,
                          color: _toneColor(r.tone),
                          background: _toneBg(r.tone),
                        ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${t('Blood Sugar')} · ${t('After Meal')} / ${t('Random')} ($sugarUnit)',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final r
                          in sugarStandardRanges(sugarUnit, fasting: false))
                        _RangeRow(
                          label: t(r.label),
                          range: r.range,
                          color: _toneColor(r.tone),
                          background: _toneBg(r.tone),
                        ),
                      const SizedBox(height: 10),
                      Text(
                        t('General adult guide only. Always follow targets set by your healthcare professional.'),
                        style: TextStyle(
                            color: context.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              // Records history list
              SectionTitle(
                '${t('Records')} (${records.length})',
              ),
              if (records.isEmpty)
                Panel(
                  padding:
                      const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: context.accentBg,
                        child: Icon(Icons.monitor_heart_outlined,
                            color: context.accent, size: 30),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t('No health records yet'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t('Add your first BP or blood sugar reading to see trends.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.textMuted),
                      ),
                      const SizedBox(height: 16),
                      OverflowBar(
                        alignment: MainAxisAlignment.center,
                        spacing: 10,
                        overflowSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () => openForm(initialKind: 'bp'),
                            icon: const Icon(Icons.favorite_outline_rounded),
                            label: Text(t('Add BP')),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => openForm(initialKind: 'sugar'),
                            icon: const Icon(Icons.water_drop_outlined),
                            label: Text(t('Add Sugar')),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                for (final r in records) _buildRecordCard(context, r),
            ],
          ],
        );
      },
    );
  }

  Widget _buildRecordCard(BuildContext context, Data r) {
    final isBp = r['kind'] == 'bp';
    final dt = DateTime.fromMillisecondsSinceEpoch(r['recorded_at'] as int);
    final status = isBp
        ? bpStatus(r['systolic'] as int, r['diastolic'] as int)
        : sugarStatus(
            glucoseInUnit(r, 'mg/dL'),
            r['glucose_type'] as String? ?? 'Random',
          );
    final title = isBp
        ? '${r['systolic']}/${r['diastolic']} mmHg'
        : '${formatGlucose(glucoseInUnit(r, sugarUnit), sugarUnit)} $sugarUnit';
    final subtitle = isBp
        ? [
            dateAndTime(context, dt),
            if (r['pulse'] != null) '${r['pulse']} BPM',
          ].join(' · ')
        : '${dateAndTime(context, dt)} · ${t(r['glucose_type'] as String? ?? 'Random')}';
    final notes = r['notes'] as String? ?? '';

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: isBp
                    ? (context.isDark
                        ? const Color(0xff3d1d1d)
                        : const Color(0xfffdecec))
                    : context.accentBg,
                child: Icon(
                  isBp
                      ? Icons.favorite_outline_rounded
                      : Icons.water_drop_outlined,
                  color: isBp
                      ? (context.isDark
                          ? const Color(0xffff8a65)
                          : const Color(0xffc04a2b))
                      : context.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(subtitle,
                        style: TextStyle(color: context.textMuted, fontSize: 13)),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(t('Edit'))),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      t('Delete'),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                ],
                onSelected: (v) => v == 'edit'
                    ? openForm(existing: r)
                    : deleteRecord(r),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusLabel(
                t(status.label),
                Icons.circle,
                color: _toneColor(status.tone),
                background: _toneBg(status.tone),
              ),
              if (notes.isNotEmpty)
                Text(notes, style: TextStyle(color: context.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.lines,
    required this.toneColor,
    required this.toneBg,
    required this.onAdd,
  });

  final IconData icon;
  final String title;
  final String value;
  final String unit;
  final HealthStatus? status;
  final List<String> lines;
  final Color Function(HealthTone) toneColor;
  final Color Function(HealthTone) toneBg;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: context.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: theme.labelLarge)),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: context.tr('Add'),
                onPressed: onAdd,
                icon: Icon(Icons.add_circle_outline_rounded,
                    color: context.accent),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Wrap(
              key: ValueKey((value, unit)),
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(value, style: theme.headlineSmall),
                if (unit.isNotEmpty)
                  Text(unit, style: TextStyle(color: context.textMuted)),
              ],
            ),
          ),
          if (status != null) ...[
            const SizedBox(height: 8),
            StatusLabel(
              context.tr(status!.label),
              Icons.health_and_safety_outlined,
              color: toneColor(status!.tone),
              background: toneBg(status!.tone),
            ),
          ],
          const SizedBox(height: 10),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(l,
                  style: TextStyle(color: context.textMuted, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

class _RangeRow extends StatelessWidget {
  const _RangeRow({
    required this.label,
    required this.range,
    required this.color,
    required this.background,
  });

  final String label;
  final String range;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Spacer(),
          Text(
            range,
            style: TextStyle(
              color: context.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
