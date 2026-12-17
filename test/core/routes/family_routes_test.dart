import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/connected_app.dart';
import 'package:zhafir/features/downloads/data/curriculum_codec.dart';
import 'package:zhafir/features/downloads/domain/curriculum_repository.dart';
import 'package:zhafir/features/family/data/family_database.dart';
import 'package:zhafir/features/family/data/remote_family_repository.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/progress/domain/rewards.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

import 'route_tester.dart';

class _Cache extends Fake implements FamilyDatabase {
  final saves = <String, CachedFamily>{};
  bool failWrite = false;
  bool failErase = false;
  @override
  Future<CachedFamily?> read(String owner) async => saves[owner];
  @override
  Future<void> save(
    String owner,
    Map<String, dynamic> data, [
    LevelScores? scores,
  ]) async {
    if (failWrite) throw Exception('Storage full');
    saves[owner] = (data: data, scores: scores ?? saves[owner]!.scores);
  }

  @override
  Future<void> erase(String owner) async {
    if (failErase) throw Exception('Storage unavailable');
    saves.remove(owner);
  }
}

class _Family extends Fake implements RemoteFamilyRepository {
  final children = <ChildProfile>[];
  bool custom = false;
  final requests = <String>[];
  final sent = <CompletedQuiz>[];
  final summaries = <QuizSummary>[];
  @override
  Future<Rewards> rewards(String child, {Purchase? purchase}) async {
    if (offline) throw FamilyError.offline;
    return purchase == null
        ? const Rewards(balance: 10)
        : Rewards(owned: {purchase.item});
  }

  @override
  Future<List<QuizSummary>> history(String child) async {
    if (offline) throw FamilyError.offline;
    return summaries.where((row) => row.key.child == child).toList();
  }

  Completer<void>? uploading;
  FamilyError? submissionError;
  final unlocked = <Object>{};
  @override
  Future<QuizReceipt> submitQuiz(CompletedQuiz entry) async {
    sent.add(entry);
    final disconnected = offline;
    if (uploading != null) await uploading!.future;
    if (entry.key.child == 'a' && submissionError != null) {
      throw submissionError!;
    }
    if (disconnected) throw FamilyError.offline;
    unlocked.add(entry.key.child);
    return (earnedXp: 0, levelXp: 40);
  }

  @override
  Future<List<StudyPath>> paths(int grade) async {
    if (offline) throw FamilyError.offline;
    if (!custom) return catalog.where((p) => p.grades.contains(grade)).toList();
    return [
      readPath({
        'grade': grade,
        'revision': 5,
        'pathId': 'live',
        'subject': {'name': 'Hitung bersama', 'art': 'sempoa'},
        'levels': [
          {
            'id': 'live-1',
            'position': 1,
            'title': 'Jeruk dari kebun',
            'xp': 40,
            'art': 'kebun-jeruk',
          },
          {
            'id': 'live-2',
            'position': 2,
            'title': 'Jeruk untuk teman',
            'xp': 10,
            'art': 'berbagi-rata',
          },
        ],
      }, grade),
    ];
  }

  @override
  Future<LevelPackage> download(
    String child,
    StudyPath path,
    int number,
  ) async {
    requests.add('$child/${path.id}/$number/${path.revision}');
    if (error != null) throw error!;
    if (number == 2 && !unlocked.contains(child)) throw FamilyError.locked;
    final math = catalog.firstWhere((p) => p.id == 'b-mtk');
    return (
      path: withLesson(path, number, math.levels.first.lesson!),
      quiz: shortMathQuizzes['b-mtk-1']!,
    );
  }

  int challenges = 0;
  int pinChecks = 0;
  Completer<void>? pendingCheck;
  FamilyError? error;
  bool deleted = false;
  int signOuts = 0;
  bool requireCode = false;
  bool offline = false;
  int addCalls = 0;
  LevelScores scores = {};
  void existing() {
    pin = '012345';
    parentId = 'family';
    expiresAt = DateTime.now().add(const Duration(days: 1));
    children.addAll([
      ChildProfile('Tari', Avatar.earth, 3, Companion.bilu, null, 'a'),
      ChildProfile('Ayu', Avatar.bird, 1, Companion.rubi, null, 'b'),
    ]);
    scores = {
      (child: 'a', grade: 3, path: 'b-mtk', level: 'b-mtk-1'): (
        xp: 23,
        stars: 2,
      ),
    };
  }

  @override
  Future<void> verifyPin(String pin) async {
    pinChecks++;
    if (pendingCheck != null) await pendingCheck!.future;
    if (error != null) throw error!;
    if (this.pin != pin) throw FamilyError.forbidden;
  }

  @override
  Future<void> edit(
    ChildProfile original,
    ChildProfile updated,
    String pin,
  ) async {
    await verifyPin(pin);
    children[children.indexWhere((c) => c.id == original.id)] = updated;
  }

  @override
  Future<void> confirmationCode() async {
    challenges++;
  }

  @override
  Future<void> withdraw(String id, String code) async {
    if (code != '765432' || challenges == 0) throw FamilyError.forbidden;
    children.removeWhere((c) => c.id == id);
    scores.removeWhere((key, _) => key.child == id);
  }

  @override
  Future<void> deleteAccount(String code) async {
    if (code != '765432' || challenges == 0) throw FamilyError.forbidden;
    deleted = true;
    children.clear();
    await forget();
  }

  @override
  Future<void> forget() async {
    parentId = null;
    expiresAt = null;
  }

  @override
  Future<void> signOut() async {
    if (error != null) throw error!;
    signOuts++;
    await forget();
  }

  String? pin;
  String? email;
  @override
  String? parentId;
  @override
  String get origin => 'https://example.test';
  @override
  DateTime? expiresAt;
  Family get family =>
      (pinSet: pin != null, children: children, scores: scores);
  @override
  Future<({String parentId, Family? family})?> restore() async =>
      parentId == null
      ? null
      : (parentId: parentId!, family: offline ? null : family);
  @override
  Future<void> requestCode(String email) async {
    this.email = email;
  }

  @override
  Future<Family> signIn(String email, String code) async {
    if (email != this.email || code != '012345') throw FamilyError.invalidCode;
    parentId = 'family';
    expiresAt = DateTime.now().add(const Duration(days: 1));
    return family;
  }

  @override
  Future<void> setPin(String pin, {String? code}) async {
    if ((this.pin != null || requireCode) && code != '765432') {
      throw FamilyError.forbidden;
    }
    this.pin = pin;
  }

  @override
  Future<ChildProfile> add(ChildProfile child, String pin) async {
    addCalls++;
    if (error != null) throw error!;
    if (pin != this.pin) throw FamilyError.forbidden;
    final saved = ChildProfile(
      child.name,
      child.avatar,
      child.grade,
      child.companion,
      null,
      'server-id',
    );
    children.add(saved);
    return saved;
  }
}

extension on WidgetTester {
  Future<void> pin(String digits) async {
    expect(find.byType(TextField), findsNothing);
    for (final digit in digits.split('')) {
      final button = find.widgetWithText(OutlinedButton, digit);
      if (button.hitTestable().evaluate().isEmpty) await ensureVisible(button);
      await tap(button);
      await pumpAndSettle();
    }
  }

  Future<void> enter(String value) async {
    final field = find.byType(TextField);
    await ensureVisible(field);
    await enterText(field, value);
    await pumpAndSettle();
  }
}

void main() {
  setUpRouteTests();
  late _Family api;
  late _Cache cache;
  late StreamController<List<ConnectivityResult>> networks;
  setUp(() {
    api = _Family();
    cache = _Cache();
    networks = StreamController.broadcast();
    addTearDown(networks.close);
  });
  Future<void> launch(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ConnectedApp(repository: api, db: cache, networks: networks.stream),
    );
    await tester.pumpAndSettle();
  }

  Future<void> journey(WidgetTester tester) async {
    api.existing();
    await launch(tester);
    expect(find.text('Dara'), findsNothing);
    for (final label in [
      'Tari',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
      'Matematika',
    ]) {
      await tester.tapLabel(label);
    }
    expect(find.text('23 XP'), findsOneWidget);
  }

  Future<void> gate(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Ruang orang tua'));
    await tester.pumpAndSettle();
    await tester.tapLabel('Konfirmasi akses');
    expect(find.text('Masukkan PIN orang tua'), findsOneWidget);
  }

  Future<void> settings(WidgetTester tester) async {
    await journey(tester);
    await gate(tester);
    await tester.pin('012345');
    await tester.tapLabel('Pengaturan keluarga');
  }

  testWidgets(
    'a locked download retries, saves the remote quiz and opens offline after restart',
    (tester) async {
      api.existing();
      api.custom = true;
      api.error = FamilyError.locked;
      await launch(tester);
      api.offline = true;
      for (final label in ['Tari', 'Aku siap!', 'Simpan teman', 'Selesai']) {
        await tester.tapLabel(label);
      }
      expect(find.textContaining('Peta belum bisa dibuka'), findsOneWidget);
      api.offline = false;
      await tester.tapLabel('Coba lagi');
      await tester.tapLabel('Hitung bersama');
      expect(find.text('Jeruk dari kebun'), findsOneWidget);
      for (final label in ['Lanjutkan', 'Mulai level 1', 'Mulai belajar']) {
        await tester.tapLabel(label);
      }
      expect(find.text('Level masih terkunci'), findsOneWidget);
      expect(cache.saves.values.single.data['downloads'], isEmpty);
      api.error = FamilyError.offline;
      await tester.tapLabel('Coba lagi');
      expect(find.text('Level belum tersimpan'), findsOneWidget);
      expect(cache.saves.values.single.data['downloads'], isEmpty);
      api.error = null;
      await tester.tapLabel('Coba lagi');
      for (final label in [
        'Lihat contoh',
        'Coba latihan',
        '1',
        '2',
        '3',
        'Pilih jawaban',
        '6 jeruk',
        '8 jeruk',
        'Lanjut ke kuis',
      ]) {
        await tester.tapLabel(label);
      }
      expect(find.text('1 soal'), findsOneWidget);
      expect(api.requests, List.filled(3, 'a/live/1/5'));
      await tester.pumpWidget(const SizedBox());
      api.offline = true;
      await launch(tester);
      for (final label in [
        'Tari',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Perjalananku',
        'Level tersimpan',
        'Jeruk dari kebun',
      ]) {
        await tester.tapLabel(label);
      }
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke level tersimpan',
      ]) {
        await tester.tapLabel(label);
      }
      expect(api.requests, hasLength(3));
      final first = api.sent.single;
      expect(first.key, (child: 'a', grade: 3, path: 'live', level: 'live-1'));
      expect(first.path.revision, 5);
      expect(first.pendingId, isNotEmpty);
      expect(cache.saves.values.single.data['history'].single['earned'], 40);
      await tester.tap(find.byTooltip('Kelola unduhan'));
      await tester.pumpAndSettle();
      await tester.tapLabel('Jeruk dari kebun');
      await tester.tapLabel('Hapus dari perangkat');
      expect(cache.saves.values.single.data['downloads'], isEmpty);
      expect(cache.saves.values.single.data['history'].single['earned'], 40);
      await tester.pumpWidget(const SizedBox());
      final cues = tester.watchFeedback();
      api.offline = false;
      await launch(tester);
      expect(api.sent, hasLength(2));
      expect(api.sent.last.pendingId, first.pendingId);
      expect(api.sent.last.result.attempt.answers.single.input, ['8 jeruk']);
      expect(cache.saves.values.single.data['history'].single['earned'], 0);
      expect(
        cache.saves.values.single.data['profiles'].first['rewards']?['balance'],
        10,
      );
      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      expect(api.sent, hasLength(2));
      expect(cues, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  Future<void> readyForQuiz(WidgetTester tester) async {
    api.existing();
    api.custom = true;
    await launch(tester);
    for (final label in [
      'Tari',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
      'Hitung bersama',
    ]) {
      await tester.tapLabel(label);
    }
    await tester.finishOrangePractice();
    expect(api.sent, isEmpty);
  }

  testWidgets(
    'confirmed accessories survive an offline restart and can be removed without spending',
    (tester) async {
      api.existing();
      api.custom = true;
      await launch(tester);
      for (final label in [
        'Tari',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Hitung bersama',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.tap(find.byTooltip('Lihat kemajuan'));
      await tester.pumpAndSettle();
      for (final action in [
        'Toko aksesori',
        'Beli pita',
        'Gunakan 10 koin',
        'Pakai pita',
      ]) {
        await tester.tapLabel(action);
      }
      expect(find.text('Lepas pita'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      api.offline = true;
      await launch(tester);
      for (final label in [
        'Tari',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Perjalananku',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.tap(find.byTooltip('Lihat kemajuan'));
      await tester.pumpAndSettle();
      await tester.tapLabel('Toko aksesori');
      expect(find.text('0 koin'), findsOneWidget);
      await tester.tapLabel('Lepas pita');
      expect(find.text('Pakai pita'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a second device shows each score without adding XP or opening answers',
    (tester) async {
      await journey(tester);
      for (final id in ['replay', 'first']) {
        api.summaries.add((
          attemptId: id,
          key: (child: 'a', grade: 3, path: 'b-mtk', level: 'b-mtk-1'),
          revision: 1,
          subject: 'Matematika',
          level: 1,
          title: 'Kebun jeruk',
          firstCorrect: 2,
          total: 3,
          stars: 1,
          earnedXp: id == 'first' ? 23 : 0,
        ));
      }
      await tester.tap(find.byTooltip('Lihat kemajuan'));
      await tester.pumpAndSettle();
      await tester.tapLabel('Riwayat kuis');
      expect(find.text('2 dari 3 benar'), findsNWidgets(2));
      expect(find.text('+23 XP'), findsOneWidget);
      expect(find.text('+0 XP'), findsOneWidget);
      expect(find.text('Jawaban ada di perangkat lain.'), findsNWidgets(2));
      await tester.tap(find.text('Kebun jeruk').first);
      await tester.pumpAndSettle();
      expect(find.text('Kembali ke riwayat'), findsNothing);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final size in [const Size(320, 568), const Size(1024, 768)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        await tester.checkAccessibility();
      }
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.backOne();
      expect(find.text('23 XP'), findsOneWidget);
      expect(api.sent, isEmpty);
      expect(cache.saves.values.single.data['history'], isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'one list keeps local review, matching replays and offline fallback',
    (tester) async {
      await readyForQuiz(tester);
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke peta',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.backOne();
      final local = api.sent.single;
      for (final id in ['another', local.pendingId!]) {
        api.summaries.add((
          attemptId: id,
          key: local.key,
          revision: 5,
          subject: 'Hitung bersama',
          level: 1,
          title: 'Jeruk dari kebun',
          firstCorrect: 1,
          total: 1,
          stars: 3,
          earnedXp: 0,
        ));
      }
      await tester.tap(find.byTooltip('Lihat kemajuan'));
      await tester.pumpAndSettle();
      await tester.tapLabel('Riwayat kuis');
      expect(find.text('1 dari 1 benar'), findsNWidgets(2));
      expect(find.text('Jawaban ada di perangkat lain.'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Jawaban ada di perangkat lain.')).dy,
        lessThan(tester.getTopLeft(find.text('Kelas 3 · Percobaan 1')).dy),
      );
      await tester.tapLabel('Kelas 3 · Percobaan 1');
      await tester.tapLabel('Kembali ke riwayat');
      await tester.backOne();
      api.offline = true;
      await tester.tapLabel('Riwayat kuis');
      expect(find.text('1 dari 1 benar'), findsOneWidget);
      await tester.tapLabel('Kelas 3 · Percobaan 1');
      await tester.tapLabel('Kembali ke riwayat');
      api.offline = false;
      await tester.tapLabel('Coba lagi');
      expect(find.text('1 dari 1 benar'), findsNWidgets(2));
      expect(api.sent, hasLength(1));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'reconnect retries the original quiz once after an offline restart',
    (tester) async {
      await readyForQuiz(tester);
      api.offline = true;
      await tester.tapLabel('Mulai kuis');
      await tester.tapLabel('8 jeruk');
      final first = api.sent.single;
      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      expect(api.sent, hasLength(2));
      networks.add([ConnectivityResult.none]);
      await tester.pumpAndSettle();
      expect(api.sent, hasLength(2));

      // Wi-Fi is available but the Worker is still unreachable.
      networks.add([ConnectivityResult.wifi]);
      await tester.pumpAndSettle();
      expect(api.sent, hasLength(3));
      expect(
        cache.saves.values.single.data['history'].single['pendingId'],
        first.pendingId,
      );
      api.offline = false;
      api.uploading = Completer<void>();
      networks.add([ConnectivityResult.mobile]);
      await tester.pumpAndSettle();
      networks.add([ConnectivityResult.wifi]);
      await tester.pumpAndSettle();
      expect(api.sent, hasLength(4));
      api.uploading!.complete();
      await tester.pumpAndSettle();
      networks.add([ConnectivityResult.mobile]);
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(api.sent, hasLength(4));
      for (final entry in api.sent) {
        expect(entry.pendingId, first.pendingId);
        expect(entry.key, first.key);
        expect(entry.completedDay, first.completedDay);
        expect(entry.path.revision, 5);
        expect(entry.result.attempt.answers.single.input, ['8 jeruk']);
      }
      expect(
        cache.saves.values.single.data['history'].single['pendingId'],
        isNull,
      );
      await tester.pumpWidget(const SizedBox());
      expect(networks.hasListener, isFalse);
    },
  );

  testWidgets('reconnect during a failing upload waits for its outcome', (
    tester,
  ) async {
    await readyForQuiz(tester);
    api.offline = true;
    api.uploading = Completer<void>();
    await tester.tapLabel('Mulai kuis');
    await tester.tapLabel('8 jeruk');
    api.offline = false;
    networks.add([ConnectivityResult.wifi]);
    networks.add([ConnectivityResult.mobile]);
    await tester.pumpAndSettle();
    final id = api.sent.single.pendingId;
    api.uploading!.complete();
    await tester.pumpAndSettle();
    expect(api.sent.map((entry) => entry.pendingId), [id, id]);
    expect(api.unlocked, {'a'});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reconnect and resume respect the rate limit retry delay', (
    tester,
  ) async {
    await readyForQuiz(tester);
    api.submissionError = FamilyError.limited;
    await tester.tapLabel('Mulai kuis');
    await tester.tapLabel('8 jeruk');
    final id = api.sent.single.pendingId;
    api.submissionError = null;
    networks.add([ConnectivityResult.wifi]);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(api.sent, hasLength(1));
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(api.sent.map((entry) => entry.pendingId), [id, id]);
    expect(api.unlocked, {'a'});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a failed save holds the upload until the retry ID is durable', (
    tester,
  ) async {
    await readyForQuiz(tester);
    await tester.tapLabel('Mulai kuis');
    cache.failWrite = true;
    await tester.tapLabel('8 jeruk');
    expect(find.textContaining('Kemajuanmu belum tersimpan'), findsOneWidget);
    expect(api.sent, isEmpty);
    cache.failWrite = false;
    await tester.tapLabel('Coba lagi');
    final savedDay =
        cache.saves.values.single.data['history'].single['completedDay'];
    expect(savedDay, isA<int>());
    final id = cache.saves.values.single.data['history'].single['pendingId'];
    expect(id, isNotEmpty);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(api.sent.single.pendingId, id);
    expect(api.sent.single.completedDay, savedDay);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'an expired upload locks the family and resumes only after sign-in',
    (tester) async {
      await readyForQuiz(tester);
      api.submissionError = FamilyError.expired;
      await tester.tapLabel('Mulai kuis');
      await tester.tapLabel('8 jeruk');
      expect(find.textContaining('Sesi Anda berakhir'), findsOneWidget);
      final id = api.sent.single.pendingId;
      api.submissionError = null;
      await tester.enter('ibu@example.test');
      await tester.tapLabel('Kirim kode');
      await tester.enter('012345');
      await tester.tapLabel('Masuk');
      expect(api.sent.map((e) => e.pendingId), [id, id]);
      expect(find.text('Tari'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'recovery handles temporary failures and a receipt arriving during PIN entry',
    (tester) async {
      await readyForQuiz(tester);
      api.submissionError = FamilyError.locked;
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke peta',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.backOne();
      await gate(tester);
      await tester.pin('012345');
      await tester.tapLabel('Hasil kuis tertunda');
      expect(find.textContaining('Level masih terkunci'), findsOneWidget);
      for (final failure in [
        FamilyError.invalidData,
        FamilyError.unavailable,
        FamilyError.limited,
      ]) {
        api.submissionError = failure;
        await tester.tapLabel('Coba lagi');
        expect(find.text('Simpan di perangkat saja'), findsNothing);
      }
      api.submissionError = FamilyError.tooManyAnswers;
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.textContaining('batas 100'), findsOneWidget);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final size in [const Size(320, 568), const Size(1024, 768)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Simpan di perangkat saja'));
        await tester.pumpAndSettle();
        await tester.checkAccessibility();
      }
      await tester.tapLabel('Simpan di perangkat saja');
      api.submissionError = null;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tester.backOne();
      expect(find.text('Ruang orang tua'), findsOneWidget);
      final row = cache.saves.values.single.data['history'].single;
      expect(row['localOnly'], isNull);
      expect(row['pendingId'], isNull);
      expect(row['earned'], 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a parent can keep a missing revision for review with a fresh PIN',
    (tester) async {
      await readyForQuiz(tester);
      api.submissionError = FamilyError.missing;
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke peta',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.backOne();
      await gate(tester);
      await tester.pin('012345');
      await tester.tapLabel('Hasil kuis tertunda');
      expect(find.textContaining('Tari · Kelas 3'), findsOneWidget);
      expect(find.textContaining('Jeruk dari kebun'), findsOneWidget);
      expect(find.textContaining('Versi pelajaran'), findsOneWidget);
      await tester.tapLabel('Simpan di perangkat saja');
      await tester.pin('111111');
      expect(find.textContaining('PIN belum cocok'), findsOneWidget);
      expect(
        cache.saves.values.single.data['history'].single['pendingId'],
        isNotNull,
      );
      await tester.pin('012345');
      expect(find.text('Ruang orang tua'), findsOneWidget);
      expect(find.text('Hasil kuis tertunda'), findsNothing);
      expect(find.text('23 XP'), findsOneWidget);
      await tester.tapLabel('Ubah kelas');
      expect(find.text('Ubah kelas anak'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Pengaturan keluarga');
      await tester.tapLabel('Keluar dari akun');
      expect(find.text('Keluar dari akun?'), findsOneWidget);
      final sent = api.sent.length;
      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      expect(api.sent, hasLength(sent));
      expect(
        cache.saves.values.single.data['history'].single['localOnly'],
        true,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a grade conflict keeps the original result and lets a sibling play and sync',
    (tester) async {
      await readyForQuiz(tester);
      api.submissionError = FamilyError.gradeChanged;
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke peta',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.backOne();
      expect(find.textContaining('Minta bantuan orang tua'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await launch(tester);
      for (final label in [
        'Ayu',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Hitung bersama',
      ]) {
        await tester.tapLabel(label);
      }
      expect(find.text('Hasil kuis tersimpan di sini'), findsNothing);
      await tester.finishOrangePractice();
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke peta',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.backOne();
      expect(api.unlocked, {'b'});
      expect(api.sent.last.key.grade, 1);
      expect(
        api.sent
            .where((e) => e.key.child == 'a')
            .map((e) => (e.key.grade, e.pendingId))
            .toSet(),
        {(3, api.sent.first.pendingId)},
      );
      await gate(tester);
      await tester.pin('012345');
      await tester.tapLabel('Ubah kelas');
      expect(find.text('Ubah kelas anak'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Pengaturan keluarga');
      await tester.tapLabel('Keluar dari akun');
      expect(find.text('Simpan kemajuan dulu'), findsOneWidget);
      expect(find.textContaining('Kelas di akun berubah'), findsOneWidget);
      expect(find.textContaining('Tari · Kelas 3'), findsOneWidget);
      api.submissionError = null;
      await tester.tapLabel('Coba lagi');
      expect(find.text('Keluar dari akun?'), findsOneWidget);
      expect(api.unlocked, {'a', 'b'});
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'opening the next download retries the previous result before requesting access',
    (tester) async {
      await readyForQuiz(tester);
      api.offline = true;
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke peta',
        'Lanjutkan',
      ]) {
        await tester.tapLabel(label);
      }
      expect(find.text('Jeruk untuk teman'), findsOneWidget);
      api.offline = false;
      await tester.tapLabel('Mulai belajar');
      expect(find.text('Lihat contoh'), findsOneWidget);
      expect(api.sent, hasLength(2));
      expect(api.sent.last.pendingId, api.sent.first.pendingId);
      expect(api.requests, ['a/live/1/5', 'a/live/2/5']);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'pending quiz protects grade and sign-out until automatic retry succeeds',
    (tester) async {
      await readyForQuiz(tester);
      api.offline = true;
      for (final label in [
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
        'Kembali ke peta',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.backOne();
      expect(find.text('63 XP'), findsOneWidget);
      expect(find.text('Hasil kuis tersimpan di sini'), findsOneWidget);
      await tester.tap(find.byTooltip('Simulasikan tanpa internet'));
      await tester.pumpAndSettle();
      networks.add([ConnectivityResult.wifi]);
      await tester.pumpAndSettle();
      expect(api.sent, hasLength(1));
      await tester.tap(find.byTooltip('Simulasikan internet kembali'));
      await tester.pumpAndSettle();
      expect(api.sent, hasLength(2));
      networks.addError(StateError('Network events unavailable'));
      await tester.pumpAndSettle();
      await tester.tapLabel('Tari');
      await tester.tapLabel('Ayu');
      expect(find.text('Kelas 1'), findsOneWidget);
      await tester.backOne();
      await tester.backOne();
      await gate(tester);
      await tester.pin('012345');
      await tester.tapLabel('Ubah kelas');
      expect(find.text('Simpan kemajuan dulu'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Pengaturan keluarga');
      await tester.tapLabel('Keluar dari akun');
      expect(find.text('Simpan kemajuan dulu'), findsOneWidget);
      expect(api.signOuts, 0);
      expect(find.text('Simpan di perangkat saja'), findsNothing);
      api.offline = false;
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(find.text('Keluar dari akun?'), findsOneWidget);
      expect(api.sent.map((e) => e.pendingId).toSet(), hasLength(1));
      await tester.backOne();
      await tester.backOne();
      await tester.tapLabel('Ubah kelas');
      expect(find.text('Ubah kelas anak'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'new parents verify email and consent before a child can be created with a confirmed PIN',
    (tester) async {
      await launch(tester);
      await tester.tapLabel('Mulai bersama');
      await tester.tapLabel('Kirim kode');
      expect(api.email, isNull);
      await tester.enter('  ibu@example.test ');
      await tester.tapLabel('Kirim kode');
      expect(api.email, 'ibu@example.test');
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofillHints, contains(AutofillHints.oneTimeCode));
      expect(field.keyboardType, TextInputType.number);
      await tester.enter('98 76-54');
      expect(find.text('9'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(field.controller!.text, '987654');
      expect(api.parentId, isNull);
      await tester.tapLabel('Masuk');
      expect(find.textContaining('Kode belum cocok'), findsOneWidget);
      expect(cache.saves, isEmpty);
      await tester.enter('012345');
      await tester.tapLabel('Masuk');
      expect(find.text('Dara'), findsNothing);
      await tester.tapLabel('Belum setuju');
      expect(api.children, isEmpty);
      await tester.tapLabel('Tinjau izin');
      await tester.tapLabel('Saya setuju');
      await tester.fillName('Nara');
      for (final action in [
        'Jeruk',
        'Kelas 3',
        'Pilih bersama',
        'Bilu',
        'Simpan teman',
      ]) {
        await tester.tapLabel(action);
      }
      expect(find.text('Buat PIN orang tua'), findsOneWidget);
      await tester.pin('001235');
      expect(find.text('Ulangi PIN'), findsOneWidget);
      await tester.tapLabel('Ganti PIN');
      await tester.pin('001234');
      await tester.pin('001233');
      expect(find.textContaining('Kedua PIN belum sama'), findsOneWidget);
      expect(api.pin, isNull);
      expect(api.children, isEmpty);
      await tester.pin('001234');
      expect(api.pin, '001234');
      expect(api.children.single.name, 'Nara');
      expect(api.children.single.companion, Companion.bilu);
      expect(api.children.single.grade, 3);
      expect(api.children.single.avatar, Avatar.orange);
      expect(find.text('Bilu siap menemanimu!'), findsOneWidget);
      final data = cache.saves.values.single.data;
      expect(data['profiles'].single['id'], 'server-id');
      for (final secret in ['001234', '012345', 'ibu@example.test']) {
        expect(data.toString(), isNot(contains(secret)));
      }
      await tester.tapLabel('Selesai');
      expect(find.text('Matematika'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'PIN survives rotation, submits once, and does not persist when closed',
    (tester) async {
      await journey(tester);
      await gate(tester);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      expect(find.text('0').hitTestable(), findsOneWidget);
      await tester.pin('012');
      await tester.backOne();
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      await tester.tapLabel('Konfirmasi akses');
      expect(find.bySemanticsLabel('0 dari 6 angka terisi'), findsOneWidget);
      await tester.pin('012');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final size in [const Size(568, 320), const Size(1024, 768)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('3 dari 6 angka terisi'), findsOneWidget);
      }
      expect(api.pinChecks, 0);
      api.pendingCheck = Completer<void>();
      await tester.pin('345');
      await tester.pin('012345');
      expect(api.pinChecks, 1);
      api.pendingCheck!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan keluarga'), findsOneWidget);
    },
  );

  testWidgets(
    'PIN keypad masks digits, supports backspace and pauses when limited',
    (tester) async {
      await journey(tester);
      await gate(tester);
      await tester.checkAccessibility();
      await tester.pin('0123');
      await tester.sendKeyEvent(LogicalKeyboardKey.digit9, character: '9');
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.text('01239'), findsNothing);
      expect(find.bySemanticsLabel('5 dari 6 angka terisi'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Hapus satu angka'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('4 dari 6 angka terisi'), findsOneWidget);
      api.error = FamilyError.limited;
      await tester.pin('45');
      expect(find.textContaining('Terlalu banyak percobaan'), findsOneWidget);
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('0 dari 6 angka terisi'), findsOneWidget);
      api.error = null;
      await tester.pump(const Duration(seconds: 30));
      await tester.pin('012345');
      expect(find.text('Pengaturan keluarga'), findsOneWidget);
    },
  );

  testWidgets(
    'siblings switch without a PIN, parent gate handles offline, wrong PIN, fresh email recovery and edits',
    (tester) async {
      await journey(tester);
      await tester.tapLabel('Tari');
      await tester.tapLabel('Ayu');
      expect(find.text('Kelas 1'), findsOneWidget);
      await tester.backOne();
      await tester.backOne();
      await gate(tester);
      api.error = FamilyError.offline;
      await tester.pin('012345');
      expect(find.textContaining('ke internet'), findsOneWidget);
      api.error = null;
      await tester.pin('000000');
      expect(find.textContaining('PIN belum cocok'), findsOneWidget);
      await tester.tapLabel('Lupa PIN?');
      expect(api.challenges, 1);
      await tester.enter('000000');
      tester.view.viewInsets = const FakeViewPadding(bottom: 305);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.text('Lanjutkan')).dy, lessThan(539));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tapLabel('Lanjutkan');
      expect(find.text('Buat PIN baru'), findsOneWidget);
      await tester.pin('005432');
      await tester.pin('005432');
      expect(api.pin, '012345');
      expect(find.textContaining('Kode belum cocok'), findsOneWidget);
      await tester.enter('765432');
      await tester.tapLabel('Simpan PIN');
      expect(api.pin, '005432');
      await tester.tapLabel('Ubah nama');
      await tester.tapLabel('Ubah nama');
      await tester.enter('Rara');
      await tester.tapLabel('Simpan nama');
      await tester.pin('005432');
      expect(api.children.first.name, 'Rara');
      await tester.tapLabel('Ubah kelas');
      await tester.tapLabel('Kelas 4');
      await tester.pin('000000');
      expect(api.children.first.grade, 3);
      await tester.pin('005432');
      expect(api.children.first.grade, 4);
      expect(api.children.first.id, 'a');
      expect(api.children.last.grade, 1);
      expect(find.text('23 XP'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'a revoked session replaces the child stack and sign-in restores local choices',
    (tester) async {
      await journey(tester);
      await gate(tester);
      api.error = FamilyError.expired;
      await tester.pin('012345');
      expect(find.textContaining('Sesi Anda berakhir'), findsOneWidget);
      expect(find.text('Tari', skipOffstage: false), findsNothing);
      expect(cache.saves.values.single.data['profiles'].first['path'], 'b-mtk');
      api.error = null;
      await tester.enter('ibu@example.test');
      await tester.tapLabel('Kirim kode');
      await tester.enter('012345');
      await tester.tapLabel('Masuk');
      expect(find.text('Tari'), findsOneWidget);
      expect(cache.saves.values.single.data['profiles'].first['path'], 'b-mtk');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'withdrawing consent requires a fresh code and erases only that child across local saves',
    (tester) async {
      await settings(tester);
      for (final label in [
        'Izin data anak',
        'Tarik izin dan hapus profil',
        'Konfirmasi dan hapus',
      ]) {
        await tester.tapLabel(label);
      }
      expect(api.challenges, 1);
      await tester.enter('000000');
      await tester.tapLabel('Hapus profil');
      expect(api.children, hasLength(2));
      expect(cache.saves.values.single.scores, isNotEmpty);
      await tester.enter('765432');
      await tester.tapLabel('Hapus profil');
      expect(api.children.single.name, 'Ayu');
      expect(cache.saves.values.single.scores, isEmpty);
      expect(
        cache.saves.values.single.data.toString(),
        isNot(contains('Tari')),
      );
      await tester.tapLabel('Pilih profil lain');
      expect(find.text('Ayu'), findsOneWidget);
      expect(find.text('Tari'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'account deletion waits for email confirmation and removes only the active family',
    (tester) async {
      cache.saves['other'] = (data: {'saved': true}, scores: {});
      await settings(tester);
      for (final label in [
        'Hapus akun',
        'Lanjut hapus akun',
        'Konfirmasi dan hapus',
      ]) {
        await tester.tapLabel(label);
      }
      expect(api.challenges, 1);
      expect(api.deleted, isFalse);
      await tester.enter('765432');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(api.deleted, isFalse);
      await tester.tapLabel('Hapus akun keluarga');
      expect(api.deleted, isTrue);
      expect(cache.saves.keys, ['other']);
      expect(find.text('Akun sudah dihapus'), findsOneWidget);
      await tester.tapLabel('Kembali ke awal');
      expect(find.text('Mulai bersama'), findsOneWidget);
      expect(find.text('Tari', skipOffstage: false), findsNothing);
    },
  );

  testWidgets(
    'sign-out failures leave the family open, success forgets the session without erasing scores',
    (tester) async {
      await settings(tester);
      await tester.tapLabel('Keluar dari akun');
      api.error = FamilyError.offline;
      await tester.tapLabel('Simpan dan keluar');
      expect(find.textContaining('ke internet'), findsOneWidget);
      expect(api.parentId, 'family');
      expect(cache.saves.values.single.data['signedIn'], isTrue);
      api.error = null;
      await tester.tapLabel('Simpan dan keluar');
      expect(api.signOuts, 1);
      expect(api.parentId, isNull);
      expect(cache.saves.values.single.data['signedIn'], isFalse);
      expect(cache.saves.values.single.scores, isNotEmpty);
      expect(find.text('Mulai bersama'), findsOneWidget);
      expect(find.text('Tari', skipOffstage: false), findsNothing);
    },
  );

  testWidgets(
    'a storage failure after sign-out locks the screen and retries only the local save',
    (tester) async {
      await settings(tester);
      await tester.tapLabel('Keluar dari akun');
      cache.failWrite = true;
      await tester.tapLabel('Simpan dan keluar');
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.text('Tari', skipOffstage: false), findsNothing);
      cache.failWrite = false;
      await tester.tapLabel('Coba lagi');
      expect(api.signOuts, 1);
      expect(cache.saves.values.single.data['signedIn'], false);
      expect(find.text('Mulai bersama'), findsOneWidget);
    },
  );

  testWidgets(
    'a failed local erase can finish without another email or deleting another account',
    (tester) async {
      await settings(tester);
      for (final label in [
        'Hapus akun',
        'Lanjut hapus akun',
        'Konfirmasi dan hapus',
      ]) {
        await tester.tapLabel(label);
      }
      cache.failErase = true;
      await tester.enter('765432');
      await tester.tapLabel('Hapus akun keluarga');
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.text('Tari', skipOffstage: false), findsNothing);
      cache.failErase = false;
      await tester.tapLabel('Coba lagi');
      expect(api.challenges, 1);
      expect(cache.saves, isEmpty);
      expect(find.text('Akun sudah dihapus'), findsOneWidget);
    },
  );

  testWidgets('a child cannot return to sign-in by backing out of the picker', (
    tester,
  ) async {
    api.existing();
    await launch(tester);
    await tester.backOne();
    expect(find.text('Siapa yang belajar?'), findsOneWidget);
    expect(find.text('Sudah punya akun'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a parent with no child can leave before giving consent', (
    tester,
  ) async {
    api.parentId = 'family';
    await launch(tester);
    expect(find.text('Belum ada profil anak'), findsOneWidget);
    await tester.tapLabel('Keluar dari akun');
    await tester.tapLabel('Simpan dan keluar');
    expect(api.signOuts, 1);
    expect(api.children, isEmpty);
    expect(find.text('Mulai bersama'), findsOneWidget);
  });
  testWidgets(
    'an active session locks at its deadline, even with no parent action',
    (tester) async {
      api.existing();
      api.expiresAt = DateTime.now().add(const Duration(seconds: 20));
      await launch(tester);
      expect(find.text('Tari'), findsOneWidget);
      await tester.pump(const Duration(seconds: 22));
      await tester.pumpAndSettle();
      expect(api.parentId, isNull);
      expect(find.text('Tari', skipOffstage: false), findsNothing);
      expect(find.textContaining('Sesi Anda berakhir'), findsOneWidget);
      expect(cache.saves.values.single.scores, isNotEmpty);
    },
  );

  testWidgets('the last withdrawal signs out without deleting the parent', (
    tester,
  ) async {
    api.existing();
    api.children.removeLast();
    await launch(tester);
    expect(tester.getCenter(find.text('Tari')).dx, closeTo(195, 1));
    for (final label in [
      'Tari',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
      'Matematika',
    ]) {
      await tester.tapLabel(label);
    }
    await gate(tester);
    await tester.pin('012345');
    for (final label in [
      'Pengaturan keluarga',
      'Izin data anak',
      'Tarik izin dan hapus profil',
      'Konfirmasi dan hapus',
    ]) {
      await tester.tapLabel(label);
    }
    await tester.enter('765432');
    await tester.tapLabel('Hapus profil');
    expect(api.children, isEmpty);
    expect(api.deleted, isFalse);
    expect(api.parentId, isNull);
    expect(cache.saves.values.single.scores, isEmpty);
    expect(cache.saves.values.single.data['profiles'], isEmpty);
    await tester.tapLabel('Kembali ke awal');
    expect(find.text('Mulai bersama'), findsOneWidget);
  });

  testWidgets(
    'an empty family reopened offline still offers first PIN setup and a delayed setup requires fresh email',
    (tester) async {
      api.parentId = 'family';
      await launch(tester);
      await tester.pumpWidget(const SizedBox());
      api.offline = true;
      await launch(tester);
      await tester.tapLabel('Tambah profil');
      await tester.tapLabel('Saya setuju');
      await tester.fillName('Nara');
      for (final label in [
        'Jeruk',
        'Kelas 3',
        'Pilih bersama',
        'Simpan teman',
      ]) {
        await tester.tapLabel(label);
      }
      expect(find.text('Buat PIN orang tua'), findsOneWidget);
      api.offline = false;
      api.requireCode = true;
      await tester.pin('000321');
      await tester.pin('000321');
      expect(api.challenges, 1);
      expect(api.addCalls, 0);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Kode dari email'), findsOneWidget);
      expect(find.text('Buat PIN baru'), findsNothing);
      await tester.enter('000000');
      await tester.tapLabel('Simpan PIN');
      expect(find.textContaining('Kode belum cocok'), findsOneWidget);
      expect(api.pin, isNull);
      expect(api.addCalls, 0);
      await tester.tapLabel('Kirim ulang kode');
      expect(api.challenges, 2);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      await tester.enter('765432');
      api.error = FamilyError.offline;
      await tester.tapLabel('Simpan PIN');
      expect(api.pin, '000321');
      expect(api.children, isEmpty);
      expect(cache.saves.values.single.data['profiles'], isEmpty);
      api.error = null;
      await tester.pin('000321');
      expect(api.children.single.name, 'Nara');
      expect(api.challenges, 2);
    },
  );

  testWidgets(
    'parents can request and resend a code with large type, keyboard and rotation',
    (tester) async {
      await launch(tester);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await tester.tapLabel('Sudah punya akun');
      tester.view.viewInsets = const FakeViewPadding(bottom: 286);
      await tester.pumpAndSettle();
      await tester.enter('ibu@example.test');
      await tester.tapLabel('Kirim kode');
      tester.view.resetViewInsets();
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      await tester.tapLabel('Kirim ulang kode');
      expect(find.text('Kode baru sudah dikirim.'), findsOneWidget);
      await tester.tapLabel('Ganti email');
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'ibu@example.test',
      );
      tester.view.physicalSize = const Size(1024, 768);
      tester.platformDispatcher.textScaleFactorTestValue = 1;
      await tester.pumpAndSettle();
      await tester.checkAccessibility();
    },
  );

  testWidgets(
    'a successful sign-in with unavailable storage retries the cache without reusing an email code',
    (tester) async {
      await launch(tester);
      await tester.tapLabel('Sudah punya akun');
      await tester.enter('ibu@example.test');
      await tester.tapLabel('Kirim kode');
      await tester.enter('012345');
      cache.failWrite = true;
      await tester.tapLabel('Masuk');
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      cache.failWrite = false;
      await tester.tapLabel('Coba lagi');
      expect(find.text('Izin untuk belajar'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
