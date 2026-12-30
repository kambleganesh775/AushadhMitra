import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database.dart';
import '../data/repository.dart';
import 'backup.dart';
import 'reminders.dart';

final dbProvider = Provider<AppDatabase>((ref) => AppDatabase());
final repoProvider =
    Provider<Repository>((ref) => Repository(ref.watch(dbProvider)));
final reminderProvider = Provider<ReminderService>((ref) => ReminderService());
final backupProvider =
    Provider<BackupService>((ref) => BackupService(ref.watch(repoProvider)));

class DiaryState {
  final int patient;
  final String language;
  final int revision;
  const DiaryState(this.patient, this.language, this.revision);
}

class DiaryController extends StateNotifier<DiaryState> {
  final Repository repo;
  final ReminderService reminders;
  final SharedPreferences prefs;
  DiaryController(this.repo, this.reminders, this.prefs)
      : super(DiaryState(prefs.getInt('patient') ?? 1,
            prefs.getString('language') ?? 'en', 0));

  Future<void> _tail = Future<void>.value();
  Future<void> refresh({bool reschedule = true}) {
    final next = _tail.then((_) => _refresh(reschedule: reschedule));
    _tail = next.catchError((Object _) {});
    return next;
  }

  Future<void> _refresh({required bool reschedule}) async {
    await repo.ensureToday();
    final patients = await repo.patients();
    if (reschedule) {
      reminders.language = state.language;
      reminders.paused = prefs.getBool('remindersPaused') ?? false;
      try {
        await reminders.refresh(repo);
      } catch (_) {
        reminders.unavailable();
      }
    }
    // A notification can select another profile while alarms are scheduling.
    final selected = patients.any((p) => p['id'] == state.patient)
        ? state.patient
        : patients.first['id'] as int;
    state = DiaryState(selected, state.language, state.revision + 1);
  }

  Future<void> select(int patient) async {
    await prefs.setInt('patient', patient);
    state = DiaryState(patient, state.language, state.revision + 1);
  }

  Future<void> toggleReminders(bool enable) async {
    if (enable) await reminders.requestPermissions();
    await prefs.setBool('remindersPaused', !enable);
    await refresh();
  }

  Future<void> clearDiary() async {
    await _tail;
    await reminders.clear();
    await repo.clearDiary();
    notificationTarget.value = null;
    await prefs.remove('patient');
    await refresh();
  }

  Future<void> language(String language) async {
    await prefs.setString('language', language);
    state = DiaryState(state.patient, language, state.revision + 1);
    await refresh();
  }
}

final diaryProvider = StateNotifierProvider<DiaryController, DiaryState>(
    (ref) => DiaryController(ref.watch(repoProvider),
        ref.watch(reminderProvider), ref.watch(prefsProvider)));
final prefsProvider =
    Provider<SharedPreferences>((ref) => throw UnimplementedError());
