import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/health.dart';
import '../data/repository.dart';
import '../services/controller.dart';
import 'design.dart';
import 'strings.dart';

class HealthRecordForm extends ConsumerStatefulWidget {
  const HealthRecordForm({
    super.key,
    required this.patient,
    required this.patientName,
    this.initialKind = 'bp',
    this.defaultSugarUnit = 'mg/dL',
    this.existing,
  });

  final int patient;
  final String patientName;
  final String initialKind;
  final String defaultSugarUnit;
  final Data? existing;

  @override
  ConsumerState<HealthRecordForm> createState() => _HealthRecordFormState();
}

class _HealthRecordFormState extends ConsumerState<HealthRecordForm> {
  final form = GlobalKey<FormState>();
  final _diaKey = GlobalKey<FormFieldState<String>>();
  final sys = TextEditingController();
  final dia = TextEditingController();
  final pulse = TextEditingController();
  final glucose = TextEditingController();
  final notes = TextEditingController();

  late String kind;
  late String sugarUnit;
  late String sugarType;
  late DateTime recordedAt;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      kind = e['kind'] as String;
      recordedAt = DateTime.fromMillisecondsSinceEpoch(e['recorded_at'] as int);
      notes.text = e['notes'] as String? ?? '';
      if (kind == 'bp') {
        sys.text = '${e['systolic']}';
        dia.text = '${e['diastolic']}';
        if (e['pulse'] != null) pulse.text = '${e['pulse']}';
        sugarUnit = widget.defaultSugarUnit;
        sugarType = 'Fasting';
      } else {
        // Display rounding must not alter a reading when only notes change.
        glucose.text =
            (e['glucose'] as num).toString().replaceFirst(RegExp(r'\.0$'), '');
        sugarUnit = e['glucose_unit'] as String? ?? widget.defaultSugarUnit;
        sugarType = e['glucose_type'] as String? ?? 'Fasting';
      }
    } else {
      kind = widget.initialKind;
      sugarUnit = widget.defaultSugarUnit;
      sugarType = 'Fasting';
      recordedAt = DateTime.now();
    }
  }

  @override
  void dispose() {
    for (final c in [sys, dia, pulse, glucose, notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pickDate() async {
    final first = DateTime(2000);
    final last = DateTime.now().add(const Duration(days: 1));
    var initial = recordedAt;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked == null || !mounted) return;
    setState(() {
      recordedAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        recordedAt.hour,
        recordedAt.minute,
      );
    });
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(recordedAt),
    );
    if (picked == null || !mounted) return;
    setState(() {
      recordedAt = DateTime(
        recordedAt.year,
        recordedAt.month,
        recordedAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> save() async {
    if (saving) return;
    FocusScope.of(context).unfocus();
    if (!form.currentState!.validate()) return;
    setState(() => saving = true);
    final repo = ref.read(repoProvider);
    final id = widget.existing?['id'] as int?;
    try {
      if (kind == 'bp') {
        final s = parseAmount(sys.text)!.toInt();
        final d = parseAmount(dia.text)!.toInt();
        final pText = pulse.text.trim();
        final p = pText.isEmpty ? null : parseAmount(pText)!.toInt();
        await repo.saveBpRecord(
          id: id,
          patient: widget.patient,
          systolic: s,
          diastolic: d,
          pulse: p,
          recordedAt: recordedAt,
          notes: notes.text,
        );
      } else {
        final g = parseAmount(glucose.text)!;
        await repo.saveSugarRecord(
          id: id,
          patient: widget.patient,
          glucose: g,
          unit: sugarUnit,
          type: sugarType,
          recordedAt: recordedAt,
          notes: notes.text,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.tr('Please check the entered reading values.')),
        ));
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final editing = widget.existing != null;
    final local = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t(editing ? 'Edit health record' : 'Add health record')),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Center(
            heightFactor: 1,
            child: SizedBox(
              width: 648,
              child: FilledButton.icon(
                onPressed: saving ? null : save,
                icon: saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check_rounded),
                label: Text(t('Save')),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(children: [
                        Icon(Icons.person_outline_rounded,
                            color: context.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${t('Patient')} · ${widget.patientName}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ]),
                    ),
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionTitle(
                            t('Reading type'),
                            icon: Icons.monitor_heart_outlined,
                          ),
                          Wrap(spacing: 8, runSpacing: 4, children: [
                            ChoiceChip(
                              label: Text(t('Blood Pressure')),
                              selected: kind == 'bp',
                              selectedColor: context.accentBg,
                              onSelected: editing
                                  ? null
                                  : (_) => setState(() => kind = 'bp'),
                            ),
                            ChoiceChip(
                              label: Text(t('Blood Sugar')),
                              selected: kind == 'sugar',
                              selectedColor: context.accentBg,
                              onSelected: editing
                                  ? null
                                  : (_) => setState(() => kind = 'sugar'),
                            ),
                          ]),
                        ],
                      ),
                    ),
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (kind == 'bp') ...[
                            SectionTitle(t('Blood Pressure'),
                                icon: Icons.favorite_outline_rounded),
                            TextFormField(
                              controller: sys,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('Systolic (SYS)'),
                                suffixText: 'mmHg',
                              ),
                              onChanged: (_) {
                                if (dia.text.trim().isNotEmpty) {
                                  _diaKey.currentState?.validate();
                                }
                              },
                              validator: (v) {
                                final n =
                                    v == null ? null : parseAmount(v.trim());
                                if (n == null ||
                                    !n.isFinite ||
                                    n != n.roundToDouble() ||
                                    n < 40 ||
                                    n > 300) {
                                  return t('Enter 40–300 mmHg');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              key: _diaKey,
                              controller: dia,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('Diastolic (DIA)'),
                                suffixText: 'mmHg',
                              ),
                              validator: (v) {
                                final n =
                                    v == null ? null : parseAmount(v.trim());
                                if (n == null ||
                                    !n.isFinite ||
                                    n != n.roundToDouble() ||
                                    n < 20 ||
                                    n > 200) {
                                  return t('Enter 20–200 mmHg');
                                }
                                final s = parseAmount(sys.text.trim());
                                if (s != null && n >= s) {
                                  return t('DIA must be lower than SYS');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: pulse,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText:
                                    '${t('Pulse Rate')} (${t('Optional')})',
                                suffixText: 'BPM',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final n = parseAmount(v.trim());
                                if (n == null ||
                                    !n.isFinite ||
                                    n != n.roundToDouble() ||
                                    n < 25 ||
                                    n > 250) {
                                  return t('Enter 25–250 BPM');
                                }
                                return null;
                              },
                            ),
                          ] else ...[
                            SectionTitle(t('Blood Sugar'),
                                icon: Icons.water_drop_outlined),
                            Text(t('Unit'),
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Wrap(spacing: 8, children: [
                              for (final u in sugarUnits)
                                ChoiceChip(
                                  label: Text(u),
                                  selected: sugarUnit == u,
                                  selectedColor: context.accentBg,
                                  onSelected: (_) => setState(() {
                                    if (sugarUnit != u) {
                                      final parsed =
                                          parseAmount(glucose.text.trim());
                                      if (parsed != null &&
                                          parsed.isFinite &&
                                          parsed > 0) {
                                        final converted = u == 'mmol/L'
                                            ? mgDlToMmolL(parsed)
                                            : mmolLToMgDl(parsed);
                                        glucose.text =
                                            formatGlucose(converted, u);
                                      }
                                      sugarUnit = u;
                                    }
                                  }),
                                ),
                            ]),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: glucose,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t('Blood Glucose Level'),
                                suffixText: sugarUnit,
                              ),
                              validator: (v) {
                                final n =
                                    v == null ? null : parseAmount(v.trim());
                                if (n == null || !n.isFinite || n <= 0) {
                                  return t('Enter a valid value');
                                }
                                final mgDl =
                                    sugarUnit == 'mmol/L' ? mmolLToMgDl(n) : n;
                                if (mgDl < 20 || mgDl > 800) {
                                  return sugarUnit == 'mmol/L'
                                      ? t('Enter 1.1–44.4 mmol/L')
                                      : t('Enter 20–800 mg/dL');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            Text(t('Measurement Type'),
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Wrap(spacing: 8, runSpacing: 4, children: [
                              for (final type in sugarTypes)
                                ChoiceChip(
                                  label: Text(t(type)),
                                  selected: sugarType == type,
                                  selectedColor: context.accentBg,
                                  onSelected: (_) =>
                                      setState(() => sugarType = type),
                                ),
                            ]),
                          ],
                          const SizedBox(height: 16),
                          const Divider(),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.event_outlined,
                                color: context.accent),
                            title: Text(t('Date')),
                            subtitle: Text(local.formatShortDate(recordedAt)),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: pickDate,
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.schedule_rounded,
                                color: context.accent),
                            title: Text(t('Time')),
                            subtitle: Text(
                              TimeOfDay.fromDateTime(recordedAt)
                                  .format(context),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: pickTime,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: notes,
                            textInputAction: TextInputAction.done,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: '${t('Notes')} (${t('Optional')})',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
