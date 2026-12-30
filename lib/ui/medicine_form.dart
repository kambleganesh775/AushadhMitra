import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/reminders.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../data/repository.dart';
import '../data/schedule.dart';
import '../services/controller.dart';
import '../services/medicine_scanner.dart';
import 'design.dart';
import 'strings.dart';
import 'privacy.dart';

class MedicineForm extends ConsumerStatefulWidget {
  const MedicineForm({super.key, this.patientName, this.existing});
  final String? patientName;
  final Data? existing;
  @override
  ConsumerState<MedicineForm> createState() => _MedicineFormState();
}

class _MedicineFormState extends ConsumerState<MedicineForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final dose = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final unit = TextEditingController();
  final stock = TextEditingController(text: '30');
  final low = TextEditingController(text: '5');
  final notes = TextEditingController();
  final courseDays = TextEditingController();
  late final int patient;
  DateTime? selectedStart;
  DateTime get start => selectedStart ?? localDay(DateTime.now());
  DateTime? end;
  String courseMode = 'Lifetime';
  String medicineType = 'Tablet';
  String frequency = 'Daily';
  final times = <String>['08:00'];
  bool saving = false;
  bool scanning = false;

  static const _medicineTypes = ['Tablet', 'Capsule', 'Syrup', 'Other'];

  bool get _isCustomUnit => medicineType == 'Other';

  @override
  void initState() {
    super.initState();
    final state = ref.read(diaryProvider);
    final e = widget.existing;
    if (e != null) {
      patient = e['patient'] as int;
      name.text = e['name'] as String;
      dose.text = e['dose'] as String;
      notes.text = e['instructions'] as String? ?? '';
      quantity.text =
          (e['quantity'] as num).toString().replaceFirst(RegExp(r'\.0$'), '');
      stock.text =
          (e['stock'] as num).toString().replaceFirst(RegExp(r'\.0$'), '');
      low.text = (e['low'] as num).toString().replaceFirst(RegExp(r'\.0$'), '');
      unit.text = e['unit'] as String;
      medicineType = switch (unit.text) {
        'no' => 'Tablet',
        'ml' => 'Syrup',
        _ => 'Other',
      };
      selectedStart = DateTime.parse(e['start'] as String);
      final endStr = e['end'] as String?;
      if (endStr != null) {
        end = DateTime.parse(endStr);
        courseMode = 'Course days';
        courseDays.text = '${dayDistance(selectedStart!, end!) + 1}';
      } else {
        end = null;
        courseMode = 'Lifetime';
      }
      frequency = e['frequency'] as String;
      final savedTimes =
          (jsonDecode(e['times'] as String) as List).cast<String>();
      if (savedTimes.isNotEmpty) {
        times
          ..clear()
          ..addAll(savedTimes)
          ..sort();
      }
    } else {
      patient = state.patient;
      unit.text = 'no';
    }
  }

  void applyTimePreset(List<String> preset) {
    setState(() {
      times
        ..clear()
        ..addAll(preset)
        ..sort();
    });
  }

  void selectType(String type) {
    if (type == medicineType) return;
    setState(() {
      final previous = medicineType;
      medicineType = type;
      if (type == 'Syrup') {
        unit.text = 'ml';
        if (quantity.text.trim() == '1' &&
            stock.text.trim() == '30' &&
            low.text.trim() == '5') {
          quantity.text = '5';
          stock.text = '100';
          low.text = '20';
        }
      } else if (type == 'Tablet' || type == 'Capsule') {
        unit.text = 'no';
        if (previous == 'Syrup' &&
            quantity.text.trim() == '5' &&
            stock.text.trim() == '100' &&
            low.text.trim() == '20') {
          quantity.text = '1';
          stock.text = '30';
          low.text = '5';
        }
      } else {
        if (unit.text == 'no' || unit.text == 'ml') {
          unit.clear();
        }
      }
    });
  }

  @override
  void dispose() {
    for (final c in [
      name,
      dose,
      quantity,
      unit,
      stock,
      low,
      notes,
      courseDays
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncEndFromCourse() {
    if (courseMode != 'Course days') {
      end = null;
      return;
    }
    final n = parseAmount(courseDays.text);
    if (n != null &&
        n.isFinite &&
        n >= 1 &&
        n <= dayDistance(start, DateTime(9999, 12, 31)) + 1 &&
        n == n.roundToDouble()) {
      final days = n.toInt();
      end = DateTime(start.year, start.month, start.day + days - 1);
    } else {
      end = null;
    }
  }

  void selectCourseMode(String mode) {
    if (mode == courseMode) return;
    setState(() {
      courseMode = mode;
      if (mode == 'Lifetime') {
        end = null;
      } else {
        if (courseDays.text.trim().isEmpty) {
          courseDays.text = '5';
        }
        _syncEndFromCourse();
      }
    });
  }

  Future<void> date(bool isStart) async {
    final first = isStart ? DateTime(2000) : start;
    // Moving a course also moves its calculated end date.
    final last = isStart
        ? DateTime(2100, 12, 31)
        : (start.year > 2100 ? start : DateTime(2100, 12, 31));
    var initial = isStart ? start : end ?? start;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final d = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first,
        lastDate: last);
    if (d != null && mounted) {
      setState(() {
        if (isStart) {
          selectedStart = d;
          if (courseMode == 'Course days') _syncEndFromCourse();
        } else {
          selectedStart ??= start;
          end = d;
          courseMode = 'Course days';
          courseDays.text = '${dayDistance(start, d) + 1}';
        }
      });
    }
  }

  Future<void> pickTime([String? previous]) async {
    final initial = previous == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : TimeOfDay.fromDateTime(doseDateTime(start, previous));
    final time = await showTimePicker(context: context, initialTime: initial);
    if (time == null || !mounted) return;
    final value =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    if (value == previous) return;
    if (times.contains(value)) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Time already added'))));
      return;
    }
    setState(() {
      if (previous != null) times.remove(previous);
      times.add(value);
      times.sort();
    });
  }

  Future<void> save() async {
    if (saving) return;
    FocusScope.of(context).unfocus();
    final errors = form.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && errors.first.mounted) {
          Scrollable.ensureVisible(errors.first.context, alignment: .15);
        }
      });
      return;
    }
    setState(() => saving = true);
    try {
      final repo = ref.read(repoProvider);
      if (widget.existing == null) {
        await repo.addMedicine(
            patient: patient,
            name: name.text,
            dose: dose.text,
            quantity: parseAmount(quantity.text)!,
            unit: unit.text,
            stock: parseAmount(stock.text)!,
            low: parseAmount(low.text)!,
            start: start,
            end: end,
            frequency: frequency,
            times: [...times],
            instructions: notes.text);
      } else {
        await repo.updateMedicine(
            id: widget.existing!['id'] as int,
            originalStock: (widget.existing!['stock'] as num).toDouble(),
            name: name.text,
            dose: dose.text,
            quantity: parseAmount(quantity.text)!,
            unit: unit.text,
            stock: parseAmount(stock.text)!,
            low: parseAmount(low.text)!,
            start: start,
            end: end,
            frequency: frequency,
            times: [...times],
            instructions: notes.text);
      }
      if (!mounted) return;
      await ref.read(diaryProvider.notifier).refresh();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(context
                .tr('Action failed. Check the input or device settings.'))));
        setState(() => saving = false);
      }
    }
  }

  Future<void> _scanMedicine() async {
    FocusScope.of(context).unfocus();
    final t = context.tr;
    final source = await showModalBottomSheet<ImageSource>(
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
                Icon(Icons.document_scanner_outlined, color: ctx.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(t('Scan medicine'),
                      style: Theme.of(ctx).textTheme.titleLarge),
                ),
              ]),
              const SizedBox(height: 8),
              Text(
                t('Focus on the brand name on the front of the pack. Avoid glare. Scanning works offline.'),
                style: TextStyle(color: ctx.textMuted),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.pop(ctx, ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(t('Take photo')),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(ctx, ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(t('Choose from gallery')),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() => scanning = true);
    try {
      final result = await scanMedicineFromSource(source);
      if (!mounted) return;
      if (result == null) return;
      if (result.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(t(
              'Could not read medicine name. Try clearer lighting or enter manually.')),
        ));
        return;
      }

      var applyDetectedType = result.detectedType != null;
      final selectedName = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setSheetState) {
            final detected = result.detectedType;
            return SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.72,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(t('Select medicine name'),
                          style: Theme.of(ctx).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        t('Check the name and strength against the pack. Tap a match or close to type it yourself.'),
                        style: TextStyle(color: ctx.textMuted, fontSize: 13),
                      ),
                      if (detected != null) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilterChip(
                            showCheckmark: false,
                            avatar: Icon(
                              detected == 'Syrup'
                                  ? Icons.water_drop_outlined
                                  : Icons.medication_outlined,
                              size: 18,
                              color: ctx.accent,
                            ),
                            label: Text(
                              '${t('Detected type')}: ${t(detected)} (${detected == 'Syrup' ? 'ml' : 'no'})',
                            ),
                            selected: applyDetectedType,
                            selectedColor: ctx.accentBg,
                            onSelected: (v) =>
                                setSheetState(() => applyDetectedType = v),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      for (final (index, candidate)
                          in result.candidates.indexed) ...[
                        if (index > 0) const Divider(height: 1),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor:
                                index == 0 ? ctx.accentBg : ctx.softBg,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: index == 0 ? ctx.accent : ctx.textMuted,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          title: Text(
                            candidate,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Icon(Icons.chevron_right_rounded,
                              color: ctx.textMuted),
                          onTap: () => Navigator.pop(ctx, candidate),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
      if (selectedName != null && mounted) {
        name.text = selectedName;
        if (applyDetectedType && result.detectedType != null) {
          selectType(result.detectedType!);
        }
        setState(() {});
      }
    } catch (error) {
      if (!mounted) return;
      final code = error is PlatformException ? error.code : '';
      final denied =
          code == 'camera_access_denied' || code == 'photo_access_denied';
      final message = switch (code) {
        'camera_access_denied' =>
          'Camera access is off. Allow it in settings or choose a photo.',
        'photo_access_denied' =>
          'Photo access is off. Allow it in settings or take a photo.',
        'camera_access_restricted' ||
        'no_available_camera' =>
          'Camera unavailable. Choose a photo or enter the name manually.',
        _ =>
          'Could not read medicine name. Try clearer lighting or enter manually.',
      };
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(SnackBar(
        content: Text(t(message)),
        action: denied
            ? SnackBarAction(
                label: t('Open phone settings'),
                onPressed: () async {
                  try {
                    await deviceChannel.invokeMethod<void>('appSettings');
                  } catch (_) {
                    if (mounted) {
                      messenger.showSnackBar(SnackBar(
                          content: Text(t(
                              'Action failed. Check the input or device settings.'))));
                    }
                  }
                })
            : null,
      ));
    } finally {
      if (mounted) setState(() => scanning = false);
    }
  }

  Widget field(String label, TextEditingController controller,
      {bool numeric = false, String? suffix, Widget? suffixIcon}) {
    final t = context.tr;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: TextFormField(
        controller: controller,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        textInputAction: controller == low || controller == notes
            ? TextInputAction.done
            : TextInputAction.next,
        decoration: InputDecoration(
          labelText: t(label),
          suffixText: suffix,
          suffixIcon: suffixIcon,
        ),
        validator: (value) {
          if (controller == notes) return null;
          if (value == null || value.trim().isEmpty) return t('Required');
          if (numeric) {
            final n = parseAmount(value);
            if (n == null || !n.isFinite) return t('Enter a valid value');
            if (controller == quantity && n <= 0) {
              return t('Enter a number above zero');
            }
            if (n < 0) return t('Use zero or more');
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    // Refresh the date when the diary resumes or moves to a new day.
    ref.watch(diaryProvider.select((state) => state.revision));
    final local = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(
              t(widget.existing == null ? 'Add medicine' : 'Edit medicine'))),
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
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: saving
                            ? const SizedBox.square(
                                key: ValueKey('saving'),
                                dimension: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(
                                Icons.check_rounded,
                                key: ValueKey('check'),
                              ),
                      ),
                      label: Text(t('Save'))),
                )),
          )),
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
                        if (widget.patientName != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(children: [
                              Icon(Icons.person_outline_rounded,
                                  color: context.accent),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(
                                      '${t('Patient')} · ${widget.patientName}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge)),
                            ]),
                          ),
                        Panel(
                            child: Column(children: [
                          SectionTitle(t('Medicine details'),
                              icon: Icons.medication_outlined),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(t(diaryNotice),
                                style: TextStyle(color: context.textMuted)),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(children: [
                              Icon(Icons.event_outlined,
                                  color: context.accent, size: 19),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(
                                      "${t('Date added')} · ${local.formatShortDate(DateTime.now())}",
                                      style:
                                          TextStyle(color: context.textMuted))),
                            ]),
                          ),
                          field(
                            'Medicine name',
                            name,
                            suffixIcon: IconButton(
                              tooltip: t('Scan medicine'),
                              onPressed:
                                  scanning || saving ? null : _scanMedicine,
                              icon: scanning
                                  ? const SizedBox.square(
                                      dimension: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : Icon(Icons.document_scanner_outlined,
                                      color: context.accent),
                            ),
                          ),
                          field('Dose instructions', dose),
                          field('Notes', notes),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(t('Medicine course'),
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Wrap(spacing: 8, runSpacing: 4, children: [
                              for (final mode in const [
                                'Lifetime',
                                'Course days'
                              ])
                                ChoiceChip(
                                  label: Text(t(mode)),
                                  selected: courseMode == mode,
                                  selectedColor: context.accentBg,
                                  onSelected: (_) => selectCourseMode(mode),
                                ),
                            ]),
                          ),
                          AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: courseMode == 'Course days'
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 12, bottom: 4),
                                        child: TextFormField(
                                          controller: courseDays,
                                          autovalidateMode: AutovalidateMode
                                              .onUserInteraction,
                                          keyboardType: TextInputType.number,
                                          textInputAction: TextInputAction.next,
                                          decoration: InputDecoration(
                                            labelText: t('Course days'),
                                            suffixText: t('days'),
                                          ),
                                          onChanged: (_) =>
                                              setState(_syncEndFromCourse),
                                          validator: (value) {
                                            if (courseMode != 'Course days') {
                                              return null;
                                            }
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return t('Required');
                                            }
                                            final n = parseAmount(value);
                                            if (n == null ||
                                                !n.isFinite ||
                                                n < 1 ||
                                                n != n.roundToDouble()) {
                                              return t('Enter 1 or more days');
                                            }
                                            if (end == null) {
                                              return t('Enter a valid value');
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      if (end != null)
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            "${t('End date')} · ${local.formatShortDate(end!)}",
                                            style: TextStyle(
                                                color: context.textMuted,
                                                fontSize: 13),
                                          ),
                                        ),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ])),
                        Panel(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              SectionTitle(t('Schedule'),
                                  icon: Icons.calendar_month_outlined),
                              for (final isStart in [true, false])
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                      t(isStart ? 'Start date' : 'End date')),
                                  subtitle: Text(isStart
                                      ? local.formatShortDate(start)
                                      : end == null
                                          ? t('No end date')
                                          : local.formatShortDate(end!)),
                                  onTap: () => date(isStart),
                                  trailing: !isStart && end != null
                                      ? IconButton(
                                          tooltip: t('Remove'),
                                          icon: const Icon(Icons.clear),
                                          onPressed: () => setState(() {
                                                end = null;
                                                courseMode = 'Lifetime';
                                                courseDays.clear();
                                              }))
                                      : const Icon(Icons.chevron_right_rounded),
                                ),
                              const Divider(),
                              const SizedBox(height: 16),
                              Text(t('Frequency'),
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Wrap(spacing: 8, children: [
                                for (final f in [
                                  'Daily',
                                  'Alternate days',
                                  'Weekly'
                                ])
                                  ChoiceChip(
                                      label: Text(t(f)),
                                      selected: frequency == f,
                                      selectedColor: context.accentBg,
                                      onSelected: (_) =>
                                          setState(() => frequency = f)),
                              ]),
                              const SizedBox(height: 16),
                              Text(t('Reminder times'),
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Wrap(spacing: 8, runSpacing: 4, children: [
                                for (final preset in const [
                                  ('Once', ['08:00']),
                                  ('Twice', ['08:00', '20:00']),
                                  ('3 times', ['08:00', '14:00', '21:00']),
                                ])
                                  ActionChip(
                                    label: Text(t(preset.$1)),
                                    backgroundColor:
                                        times.length == preset.$2.length
                                            ? context.accentBg
                                            : null,
                                    onPressed: () => applyTimePreset(preset.$2),
                                  ),
                              ]),
                              const SizedBox(height: 4),
                              for (final time in times)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.schedule_rounded,
                                      color: context.accent),
                                  title: Text(displayTime(context, time)),
                                  onTap: () => pickTime(time),
                                  trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                            tooltip: t('Edit time'),
                                            icon:
                                                const Icon(Icons.edit_outlined),
                                            onPressed: () => pickTime(time)),
                                        if (times.length > 1)
                                          IconButton(
                                              tooltip: t('Remove'),
                                              onPressed: () => setState(
                                                  () => times.remove(time)),
                                              icon: const Icon(
                                                  Icons.remove_circle_outline)),
                                      ]),
                                ),
                              if (times.length < 24)
                                OutlinedButton.icon(
                                    onPressed: () => pickTime(),
                                    icon: const Icon(Icons.add),
                                    label: Text(t('Add time'))),
                            ])),
                        Panel(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                              SectionTitle(t('Qty'),
                                  icon: Icons.inventory_2_outlined),
                              Text(t('Medicine type'),
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Wrap(spacing: 8, runSpacing: 4, children: [
                                for (final type in _medicineTypes)
                                  ChoiceChip(
                                    label: Text(t(type)),
                                    selected: medicineType == type,
                                    selectedColor: context.accentBg,
                                    onSelected: (_) => selectType(type),
                                  ),
                              ]),
                              const SizedBox(height: 8),
                              field('Units per dose', quantity,
                                  numeric: true,
                                  suffix: _isCustomUnit ? null : unit.text),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                child: _isCustomUnit
                                    ? field('Unit', unit)
                                    : const SizedBox.shrink(),
                              ),
                              field('Qty', stock,
                                  numeric: true,
                                  suffix: _isCustomUnit ? null : unit.text),
                              field('Low Qty alert at', low,
                                  numeric: true,
                                  suffix: _isCustomUnit ? null : unit.text),
                            ])),
                      ])),
            ),
          ))),
    );
  }
}
