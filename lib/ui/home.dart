import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repository.dart';
import '../data/schedule.dart';
import '../services/backup_files.dart';
import '../services/controller.dart';
import '../services/reminders.dart';
import 'backup_dialog.dart';
import 'design.dart';
import 'dose_alarm.dart';
import 'diary_cards.dart';
import 'guide_tour.dart';
import 'health_page.dart';
import 'medicine_form.dart';
import 'settings.dart';
import 'privacy.dart';
import 'strings.dart';

class DiaryHome extends ConsumerStatefulWidget {
  const DiaryHome({super.key});
  @override
  ConsumerState<DiaryHome> createState() => _DiaryHomeState();
}

class _DiaryHomeState extends ConsumerState<DiaryHome>
    with WidgetsBindingObserver {
  int tab = 0;
  int? tourStep;
  final _profileKey = GlobalKey();
  final _navBarKey = GlobalKey();
  Rect? _tourRect;
  bool showReminders = false;
  DateTime historyDay = localDay(DateTime.now());
  bool busy = false;
  String? backupStatus;
  Timer? dayCheck;
  (int, int, DateTime)? request;
  Future<Map<String, List<Data>>>? records;
  (int, int)? _patientsKey;
  Future<List<Data>>? _patientsFuture;
  String lastDay = dayKey(DateTime.now());
  String t(String s) => translate(ref.read(diaryProvider).language, s);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    notificationTarget.addListener(openNotification);
    dayCheck = Timer.periodic(const Duration(minutes: 1), (_) {
      final today = dayKey(DateTime.now());
      if (today != lastDay && mounted) {
        lastDay = today;
        run(() => ref.read(diaryProvider.notifier).refresh());
      } else if (mounted && (tab == 0 || tab == 3)) {
        // Keep the pending / not recorded labels up to date.
        setState(() {});
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await run(() => ref.read(diaryProvider.notifier).refresh());
      if (!mounted) return;
      final openedFromNotification = notificationTarget.value != null;
      await openNotification();
      if (openedFromNotification || !mounted) return;
      await _maybePromptNotifications();
      if (!mounted) return;
      final seen = ref.read(prefsProvider).getBool(seenGuideTourKey) ?? false;
      if (!seen && mounted) {
        startGuideTour();
      }
    });
  }

  @override
  void dispose() {
    dayCheck?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    notificationTarget.removeListener(openNotification);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      run(() => ref.read(diaryProvider.notifier).refresh());
    }
  }

  final _alarms = <String>{};

  Future<void> openNotification() async {
    final key = notificationTarget.value;
    if (key == null || !mounted) return;
    notificationTarget.value = null;
    if (!_alarms.add(key) || _alarms.length > 1) return;
    while (mounted && _alarms.isNotEmpty) {
      final current = _alarms.first;
      try {
        final repo = ref.read(repoProvider);
        await repo.ensureToday();
        final rows = await repo.pendingAlarm(current);
        if (!mounted) return;
        if (rows.isEmpty) {
          await ref.read(reminderProvider).stop(current);
          continue;
        }
        final dose = rows.first;
        await ref.read(diaryProvider.notifier).select(dose['patient'] as int);
        if (!mounted) return;
        setState(() {
          historyDay = DateTime.parse(dose['day'] as String);
          tourStep = null;
          tab = 3;
        });
        await Navigator.of(context).push<void>(MaterialPageRoute(
            fullscreenDialog: true, builder: (_) => DoseAlarm(dose: dose)));
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(
                  t('Action failed. Check the input or device settings.'))));
        }
      } finally {
        _alarms.remove(current);
      }
    }
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    if (mounted) setState(() => busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text(t('Action failed. Check the input or device settings.'))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> confirm(String title, String message) async =>
      await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
                  title: Text(t(title)),
                  scrollable: true,
                  content: Text(t(message)),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(t('Cancel'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(t('Confirm')))
                  ])) ??
      false;

  Future<String?> input(String title,
      {Data? medicine, bool replace = false}) async {
    final numeric = medicine != null;
    final initial =
        replace ? displayNumber(context, medicine!['stock'] as num) : '';
    var value = initial;
    final fieldKey = GlobalKey<FormFieldState<String>>();
    return showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text(t(title)),
                scrollable: true,
                content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (medicine != null) ...[
                        Text(medicine['name'] as String,
                            style: Theme.of(c).textTheme.titleMedium),
                        Text(
                            "${t('Qty')} · ${displayNumber(c, medicine['stock'] as num)} ${medicine['unit']}"),
                        if (!replace)
                          Text(
                              "${t('Restock date')} · ${MaterialLocalizations.of(c).formatShortDate(DateTime.now())}"),
                        const SizedBox(height: 18),
                      ],
                      TextFormField(
                          key: fieldKey,
                          initialValue: initial,
                          autofocus: true,
                          decoration: InputDecoration(
                              labelText: t(numeric
                                  ? (replace ? 'New total' : 'Qty to add')
                                  : 'Name'),
                              suffixText:
                                  numeric ? medicine['unit'] as String : null),
                          validator: (v) {
                            if (numeric) {
                              final n = parseAmount(value);
                              if (n == null ||
                                  !n.isFinite ||
                                  n < 0 ||
                                  (!replace && n == 0)) {
                                return t('Enter a valid value');
                              }
                            }
                            return value.trim().isEmpty ? t('Required') : null;
                          },
                          keyboardType: numeric
                              ? const TextInputType.numberWithOptions(
                                  decimal: true)
                              : TextInputType.text,
                          onChanged: (v) => value = v),
                    ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: Text(t('Cancel'))),
                  FilledButton(
                      onPressed: () {
                        if (fieldKey.currentState!.validate()) {
                          Navigator.pop(c, value);
                        }
                      },
                      child: Text(t('Done')))
                ]));
  }

  Future<void> patientPicker() async {
    final patients = await ref.read(repoProvider).patients();
    if (!mounted) return;
    final current = ref.read(diaryProvider).patient;
    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            16 + MediaQuery.viewInsetsOf(c).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(t('Patient')),
                for (final p in patients)
                  ListTile(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    selected: current == p['id'],
                    selectedTileColor: context.accentBg,
                    leading: const Icon(Icons.person_outline_rounded),
                    title: Text(patientName(p)),
                    trailing: current == p['id']
                        ? const Icon(Icons.check_circle_rounded)
                        : null,
                    onTap: () => Navigator.pop(c, p['id'] as int),
                  ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                    onPressed: () => Navigator.pop(c, -1),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: Text(t('Add patient'))),
              ],
            ),
          ),
        ),
      ),
    );
    if (selected == -1 && mounted) {
      final name = await input('Add patient');
      if (name != null && name.trim().isNotEmpty) {
        await ref.read(repoProvider).addPatient(name);
        if (mounted) await patientPicker();
      }
    } else if (selected != null && mounted) {
      await ref.read(diaryProvider.notifier).select(selected);
    }
  }

  Future<void> mark(Data d, String status) async {
    final title = status == 'Taken'
        ? 'Mark taken?'
        : status == 'Skipped'
            ? 'Skip dose?'
            : 'Undo this record?';
    var message =
        '${d['name']} · ${d['label']}\n${dateAndTime(context, DateTime.fromMillisecondsSinceEpoch(d['due'] as int))}';
    if (status == 'Taken') {
      final rows = await ref.read(repoProvider).query(
          'SELECT stock FROM medicines WHERE id=?', [d['medicine'] as int]);
      if (rows.isEmpty) return;
      final m = rows.first;
      if ((m['stock'] as num) < (d['quantity'] as num)) {
        message +=
            '\n${t('The available quantity is low. Only the remaining amount will be deducted.')}';
      }
      if ((d['due'] as int) > DateTime.now().millisecondsSinceEpoch) {
        message += '\n${t('This dose is scheduled for later.')}';
      }
    }
    if (!mounted || !await confirm(title, message)) return;
    await run(() async {
      await ref.read(repoProvider).mark(d['dose_key'] as String, status);
      await ref.read(diaryProvider.notifier).refresh();
    });
  }

  Future<void> stock(Data m, bool replace) async {
    final value = await input(replace ? 'Edit Qty' : 'Restock',
        medicine: m, replace: replace);
    final amount = value == null ? null : parseAmount(value);
    if (amount == null ||
        !amount.isFinite ||
        amount < 0 ||
        (!replace && amount == 0)) {
      return;
    }
    await run(() async {
      await ref
          .read(repoProvider)
          .stock(m['id'] as int, amount, replace: replace);
      await ref.read(diaryProvider.notifier).refresh(reschedule: false);
    });
  }

  Future<void> showRestocks(Data m) async {
    final rows = await ref.read(repoProvider).restocksFor(m['id'] as int);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        top: false,
        child: ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          itemCount: rows.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(t('Restock history')),
                    Text(m['name'] as String,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    const Divider(),
                  ]);
            }
            final row = rows[index - 1];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  Icon(Icons.add_circle_outline_rounded, color: context.accent),
              title: Text(MaterialLocalizations.of(context)
                  .formatShortDate(DateTime.parse(row['day'] as String))),
              subtitle: Text(
                  "+${displayNumber(context, row['amount'] as num)} ${m['unit']}"),
            );
          },
        ),
      ),
    );
  }

  Future<void> archive(Data m) async {
    if (!await confirm('Archive this medicine?', m['name'] as String)) return;
    await run(() async {
      await ref.read(repoProvider).archive(m['id'] as int);
      await ref.read(diaryProvider.notifier).refresh();
    });
  }

  Future<void> deleteMedicine(Data m) async {
    final message =
        "${m['name']}\n${t('This permanently deletes this medicine, its dose history and restock records.')}";
    if (!await confirm('Delete this medicine?', message)) return;
    await run(() async {
      await ref.read(repoProvider).deleteMedicine(m['id'] as int);
      await ref.read(diaryProvider.notifier).refresh();
    });
  }

  void backupMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t(message))));
  }

  Future<void> backup(bool restore) => run(() async {
        var error = restore
            ? 'Could not open the file. Check your connection and try again.'
            : 'Could not save the backup. Try another location.';
        try {
          final service = ref.read(backupProvider);
          BackupDocument? document;
          if (restore) {
            setState(() => backupStatus = 'Opening backup…');
            document = await BackupFiles.open();
            if (document == null || !mounted) return;
            setState(() => backupStatus = null);
          }
          final password = await showDialog<String>(
            context: context,
            builder: (_) => BackupDialog(fileName: document?.name),
          );
          if (password == null || !mounted) return;
          if (document == null) {
            setState(() => backupStatus = 'Saving backup…');
            final bytes = await service.export(password);
            if (mounted && await BackupFiles.save(bytes)) {
              backupMessage('Backup saved to the selected location.');
            }
          } else {
            setState(() => backupStatus = 'Restoring backup…');
            error = 'Restore failed. Check your password and backup file.';
            await service.restore(document.bytes, password);
            if (!mounted) return;
            error = 'Backup restored. Reopen the app to refresh your records.';
            // Restored IDs can match unrelated alarms from the old diary.
            notificationTarget.value = null;
            await ref.read(reminderProvider).clear();
            if (!mounted) return;
            await ref.read(diaryProvider.notifier).refresh();
            backupMessage('Backup restored.');
          }
        } on BackupTooLarge {
          backupMessage('Backup files must be 20 MB or smaller.');
        } catch (_) {
          backupMessage(error);
        } finally {
          if (mounted) setState(() => backupStatus = null);
        }
      });

  String patientName(Data p) => p['id'] == 1 && p['name'] == 'My profile'
      ? t('My profile')
      : p['name'] as String;

  Future<Map<String, List<Data>>> load(int patient, DateTime date) async {
    final repo = ref.read(repoProvider);
    await repo.ensureToday();
    return {
      'patients': await repo.patients(),
      'medicines': await repo.inventory(patient),
      'doses': await repo.doses(patient, date),
    };
  }

  Widget historyPicker() {
    final first = DateTime(2000);
    final last = DateTime(2100, 12, 31);
    void move(int n) => setState(() => historyDay =
        DateTime(historyDay.year, historyDay.month, historyDay.day + n));
    return Panel(
        padding: const EdgeInsets.all(6),
        child: Row(children: [
          IconButton(
              tooltip: t('Previous'),
              onPressed: historyDay.isAfter(first) ? () => move(-1) : null,
              icon: const Icon(Icons.chevron_left_rounded)),
          Expanded(
              child: TextButton.icon(
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
                MaterialLocalizations.of(context).formatShortDate(historyDay),
                textAlign: TextAlign.center),
            onPressed: () async {
              final d = await showDatePicker(
                  context: context,
                  initialDate: historyDay.isBefore(first)
                      ? first
                      : (historyDay.isAfter(last) ? last : historyDay),
                  firstDate: first,
                  lastDate: last);
              if (d != null && mounted) setState(() => historyDay = d);
            },
          )),
          IconButton(
              tooltip: t('Next'),
              onPressed: historyDay.isBefore(last) ? () => move(1) : null,
              icon: const Icon(Icons.chevron_right_rounded)),
        ]));
  }

  Future<void> deleteDiary() => run(() async {
        final consent = await showDialog<bool>(
            context: context, builder: (_) => const DeleteDiaryDialog());
        if (consent != true || !mounted) return;
        await ref.read(diaryProvider.notifier).clearDiary();
        if (!mounted) return;
        setState(() {
          historyDay = localDay(DateTime.now());
          request = null;
          tab = 0;
        });
        backupMessage('Diary deleted');
      });

  void _measureTourTarget() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || tourStep == null) return;
      final step = tourStep!;
      Rect? rect;
      if (step == 0) {
        final box =
            _profileKey.currentContext?.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) {
          rect = box.localToGlobal(Offset.zero) & box.size;
        }
      } else {
        final barBox =
            _navBarKey.currentContext?.findRenderObject() as RenderBox?;
        if (barBox != null && barBox.hasSize) {
          final origin = barBox.localToGlobal(Offset.zero);
          final tabIndex = guideTourSteps[step].tab;
          final tabWidth = barBox.size.width / 5;
          rect = Rect.fromLTWH(
            origin.dx + tabWidth * tabIndex,
            origin.dy,
            tabWidth,
            barBox.size.height,
          );
        }
      }
      if (rect != _tourRect) {
        setState(() => _tourRect = rect);
      }
    });
  }

  void startGuideTour() {
    setState(() {
      tourStep = 0;
      _tourRect = null;
      tab = guideTourSteps.first.tab;
    });
    _measureTourTarget();
  }

  Future<void> finishGuideTour() async {
    await ref.read(prefsProvider).setBool(seenGuideTourKey, true);
    if (mounted) {
      setState(() {
        tourStep = null;
        _tourRect = null;
        tab = 0;
      });
    }
  }

  Future<void> _maybePromptNotifications() async {
    final prefs = ref.read(prefsProvider);
    if (prefs.getBool('askedNotificationPermission') == true) return;
    final reminders = ref.read(reminderProvider);
    if (!reminders.ready ||
        reminders.paused ||
        reminders.permitted ||
        reminders.channelBlocked ||
        !mounted) {
      return;
    }
    await run(() async {
      await ref.read(diaryProvider.notifier).toggleReminders(true);
      await prefs.setBool('askedNotificationPermission', true);
    });
  }

  void nextTourStep() {
    final current = tourStep;
    if (current == null) return;
    if (current + 1 >= guideTourSteps.length) {
      finishGuideTour();
      return;
    }
    final next = current + 1;
    setState(() {
      tourStep = next;
      _tourRect = null;
      tab = guideTourSteps[next].tab;
    });
    _measureTourTarget();
  }

  Widget settings() {
    final reminders = ref.read(reminderProvider);
    return DiarySettings(
      language: ref.watch(diaryProvider).language,
      reminders: reminders,
      showReminders: showReminders,
      onDelete: busy ? null : deleteDiary,
      onReplayTour: startGuideTour,
      onLanguage: busy
          ? null
          : (code) =>
              run(() => ref.read(diaryProvider.notifier).language(code)),
      onToggle: busy
          ? null
          : () => run(() => ref
              .read(diaryProvider.notifier)
              .toggleReminders(!reminders.enabled)),
      onFullScreen: busy
          ? null
          : () => run(() async {
                await reminders.requestFullScreen();
                if (mounted) await ref.read(diaryProvider.notifier).refresh();
              }),
      onExact: busy
          ? null
          : () => run(() async {
                await reminders.requestExact();
                if (mounted) await ref.read(diaryProvider.notifier).refresh();
              }),
      onDeviceSettings:
          busy ? null : () => run(reminders.openNotificationSettings),
      onTest: busy ? null : () => run(reminders.test),
      backupStatus: backupStatus,
      onExport: busy ? null : () => backup(false),
      onRestore: busy ? null : () => backup(true),
    );
  }

  Widget healthTab(DiaryState state) {
    final nextKey = (state.patient, state.revision);
    if (_patientsKey != nextKey || _patientsFuture == null) {
      _patientsKey = nextKey;
      _patientsFuture = ref.read(repoProvider).patients();
    }
    return FutureBuilder<List<Data>>(
      future: _patientsFuture,
      builder: (context, snap) {
        final patients = snap.data ?? const <Data>[];
        final selected = patients.isEmpty
            ? null
            : patients.firstWhere(
                (p) => p['id'] == state.patient,
                orElse: () => patients.first,
              );
        return HealthPage(
          patient: state.patient,
          patientName:
              selected == null ? t('My profile') : patientName(selected),
          onPatientTap: busy ? null : () => run(patientPicker),
        );
      },
    );
  }

  Widget diary(DiaryState state, int currentTab) {
    final date = currentTab == 3 ? historyDay : localDay(DateTime.now());
    final next = (state.patient, state.revision, date);
    if (request != next) {
      request = next;
      records = load(state.patient, date);
    }
    return FutureBuilder<Map<String, List<Data>>>(
      key: ValueKey((state.patient, date, currentTab)),
      future: records,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(t('Unable to load records')),
            TextButton.icon(
                icon: const Icon(Icons.refresh_rounded),
                label: Text(t('Retry')),
                onPressed: () => setState(() => request = null)),
          ]));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snap.data!;
        final patients = data['patients']!;
        final selected = patients.firstWhere((p) => p['id'] == state.patient,
            orElse: () => patients.first);
        final doses = data['doses']!;
        // Show doses awaiting a decision first. History stays chronological.
        final ordered = currentTab == 0
            ? [
                ...doses.where((d) => d['status'] == 'Pending'),
                ...doses.where((d) => d['status'] != 'Pending')
              ]
            : doses;
        final meds = data['medicines']!;
        final reminders = ref.read(reminderProvider);
        final notes = {
          for (final m in meds) m['id']: m['instructions'] as String
        };
        final disabled = busy || snap.connectionState != ConnectionState.done;
        final add = PressScale(
          enabled: !disabled,
          child: FilledButton.icon(
            onPressed: disabled
                ? null
                : () => Navigator.of(context).push(diaryPageRoute(
                    MedicineForm(patientName: patientName(selected)))),
            icon: const Icon(Icons.add_rounded),
            label: Text(t('Add medicine')),
          ),
        );
        return ListView(
          key: PageStorageKey((state.patient, currentTab, date)),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            PatientHeader(
                profileKey: currentTab == 0 ? _profileKey : null,
                name: patientName(selected),
                onTap: disabled ? null : () => run(patientPicker)),
            if (currentTab == 1) ...[
              SectionTitle(t('Medicines'), action: meds.isEmpty ? null : add),
              if (meds.isEmpty) EmptyDiary(noMedicines: true, addButton: add),
              for (final (i, m) in [
                for (final archived in [false, true])
                  ...meds.where((m) => (m['archived_at'] != null) == archived),
              ].indexed)
                FadeSlideIn(
                  index: i,
                  child: InventoryCard(
                      medicine: m,
                      onEdit: disabled
                          ? null
                          : () => Navigator.of(context)
                                  .push(diaryPageRoute(MedicineForm(
                                patientName: patientName(selected),
                                existing: m,
                              ))),
                      onHistory:
                          disabled ? null : () => run(() => showRestocks(m)),
                      onStock: disabled ? null : (replace) => stock(m, replace),
                      onArchive: disabled ? null : () => archive(m),
                      onDelete: disabled ? null : () => deleteMedicine(m)),
                ),
            ] else ...[
              if (currentTab == 0) ...[
                DailySummary(day: date, doses: doses),
                if (!reminders.paused &&
                    meds.any((m) => m['archived_at'] == null) &&
                    (reminders.warning != null ||
                        !reminders.fullScreenAllowed ||
                        !reminders.exact))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ReminderBanner(
                      until: reminders.until,
                      paused: false,
                      warning: reminders.warning ??
                          (!reminders.exact
                              ? 'Some reminders use approximate timing'
                              : 'Full-screen alarms are off.'),
                      onTap: () => setState(() {
                        showReminders = true;
                        tab = 4;
                      }),
                    ),
                  ),
                if (doses.isEmpty)
                  EmptyDiary(noMedicines: meds.isEmpty, addButton: add),
                if (doses.isNotEmpty) SectionTitle(t('Schedule'), action: add),
              ] else ...[
                SectionTitle(t('History')),
                historyPicker(),
                if (doses.isEmpty) const EmptyDiary(noMedicines: false),
              ],
              for (final (i, d) in ordered.indexed)
                FadeSlideIn(
                  index: i,
                  child: DoseCard(
                      dose: d,
                      notes: notes[d['medicine']] ?? '',
                      onMark: disabled ? null : (status) => mark(d, status)),
                ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(diaryProvider);
    // Single source of truth: during the guide tour, always lock the visible tab to the active step.
    final activeTab = tourStep != null ? guideTourSteps[tourStep!].tab : tab;
    if (tourStep != null) {
      // Recalculate the highlight after orientation and inset changes.
      MediaQuery.sizeOf(context);
      MediaQuery.paddingOf(context);
      _measureTourTarget();
    }
    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.025),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(activeTab),
                    child: activeTab == 4
                        ? settings()
                        : activeTab == 2
                            ? healthTab(state)
                            : diary(state, activeTab),
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
                border: Border(top: BorderSide(color: context.cardBorder))),
            child: NavigationBar(
                key: _navBarKey,
                selectedIndex: activeTab,
                onDestinationSelected: (i) {
                  if (tourStep != null) return;
                  if (i != tab) HapticFeedback.selectionClick();
                  setState(() {
                    showReminders = false;
                    tab = i;
                  });
                },
                destinations: [
                  for (final e in [
                    (Icons.today_outlined, Icons.today_rounded, 'Today'),
                    (
                      Icons.medication_outlined,
                      Icons.medication_rounded,
                      'Medicines'
                    ),
                    (
                      Icons.monitor_heart_outlined,
                      Icons.monitor_heart_rounded,
                      'Health'
                    ),
                    (Icons.history_rounded, Icons.history_rounded, 'History'),
                    (
                      Icons.settings_outlined,
                      Icons.settings_rounded,
                      'Settings'
                    ),
                  ])
                    NavigationDestination(
                        icon: Icon(e.$1, color: context.textMuted),
                        selectedIcon: Icon(e.$2, color: context.accent),
                        label: t(e.$3)),
                ]),
          ),
        ),
        if (tourStep != null)
          GuideTourOverlay(
            stepIndex: tourStep!,
            targetRect: _tourRect,
            onNext: nextTourStep,
            onSkip: finishGuideTour,
          ),
      ],
    );
  }
}
