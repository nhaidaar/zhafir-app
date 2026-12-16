import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/routes/subject_routes.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/downloads/presentation/view_models/curriculum_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/family/data/family_database.dart';
import 'package:zhafir/features/family/data/remote_family_repository.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_sync_controller.dart';

import 'local_session.dart';
import 'zhafir_app.dart';

class ConnectedApp extends StatefulWidget {
  const ConnectedApp({
    super.key,
    required this.repository,
    required this.db,
    required this.networks,
  });
  final RemoteFamilyRepository repository;
  final FamilyDatabase db;
  final Stream<List<ConnectivityResult>> networks;

  @override
  State<ConnectedApp> createState() => _ConnectedAppState();
}

class _ConnectedAppState extends State<ConnectedApp> {
  RemoteFamilyRepository get repository => widget.repository;
  ProviderContainer? _container;
  LocalSession? _session;
  String? _owner;
  Timer? _expiry;
  VoidCallback? _retry;
  String? _message;
  bool _leaving = false;
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<List<ConnectivityResult>> _networks;

  @override
  void initState() {
    super.initState();
    _networks = widget.networks.listen(
      (networks) {
        if (!networks.hasConnectivity || _session == null || _leaving) return;
        _container?.read(quizSyncProvider.notifier).onReconnect();
      },
      onError: (Object _) {
        // The retry timer still runs if the platform cannot report connectivity.
      },
    );
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _checkExpiry();
        if (_session != null && !_leaving) {
          _container?.read(quizSyncProvider.notifier).sync();
        }
      },
    );
    _restore();
  }

  @override
  void dispose() {
    _networks.cancel();
    _lifecycle.dispose();
    _expiry?.cancel();
    _container?.dispose();
    super.dispose();
  }

  Future<void> _restore({Family? verified, bool afterLogin = false}) async {
    if (_retry != null) {
      setState(() {
        _retry = null;
        _message = null;
      });
    }
    try {
      if (verified == null) {
        final saved = await repository.restore();
        if (!mounted) return;
        if (saved == null) {
          _welcome();
          return;
        }
        verified = saved.family;
      }
      await _open(verified, cold: !afterLogin);
    } on FamilyError catch (error) {
      if (error == FamilyError.expired) {
        await repository.forget();
        _welcome(FamilyExit.expired);
      } else if (mounted) {
        setState(() {
          _retry = _restore;
          _message = error == FamilyError.offline
              ? 'Sambungkan perangkat ke internet untuk membuka profil pertama kali.'
              : 'Layanan keluarga belum bisa dihubungi. Coba lagi.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _retry = () => _restore(afterLogin: afterLogin));
      }
    }
  }

  ProviderContainer _scope({
    bool pinSet = true,
    bool startConsent = false,
    FamilyExit? exit,
  }) => ProviderContainer(
    overrides: [
      curriculumRepositoryProvider.overrideWithValue(repository),
      subjectCatalogProvider.overrideWith(
        (ref) => ref.watch(curriculumControllerProvider),
      ),
      flushSessionProvider.overrideWithValue(() async {
        final session = _session;
        if (session == null) throw FamilyError.expired;
        await session.flush();
        if (session.saveFailed.value) throw FamilyError.storage;
      }),
      familyAccessProvider.overrideWithValue(
        FamilyAccess(
          repository: repository,
          enter: (family) => _restore(verified: family, afterLogin: true),
          leave: _leave,
          pinSet: pinSet,
          startConsent: startConsent,
          exit: exit,
        ),
      ),
    ],
  );

  void _welcome([FamilyExit? exit]) {
    final scope = _scope(exit: exit);
    scope.read(profilesControllerProvider.notifier).restore(ProfilesState([]));
    _show(scope);
  }

  Future<void> _open(Family? family, {required bool cold}) async {
    final parent = repository.parentId;
    if (parent == null) throw FamilyError.expired;
    final owner = '${repository.origin}/$parent';
    final scope = _scope(
      pinSet: family?.pinSet ?? true,
      startConsent: !cold && family?.children.isEmpty == true,
    );
    final session = await LocalSession.connected(
      widget.db,
      owner,
      family,
      scope: scope,
    );
    _show(scope, session: session, owner: owner);
    if (!mounted) return;
    _checkExpiry();
    final uploader = scope.read(quizSyncProvider.notifier);
    scope.listen(pendingQuizzesProvider, (before, after) {
      if (after.length > (before?.length ?? 0)) uploader.sync();
    }, fireImmediately: true);
    scope.listen(downloadsProvider.select((s) => s.offline), (_, offline) {
      if (!offline) uploader.sync();
    });
  }

  void _checkExpiry() {
    _expiry?.cancel();
    final expiry = repository.expiresAt;
    if (_owner == null || expiry == null || !mounted) return;
    _expiry = Timer(
      expiry.difference(DateTime.now()),
      () => _leave(FamilyExit.expired),
    );
  }

  void _show(ProviderContainer scope, {LocalSession? session, String? owner}) {
    if (!mounted) {
      scope.dispose();
      return;
    }
    final previous = _container;
    setState(() {
      _session = session;
      _container = scope;
      _owner = owner;
    });
    // Dispose the previous router only after Flutter unmounts its screens.
    if (previous != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  Future<void> _leave(FamilyExit reason) async {
    if (_leaving || !mounted) return;
    setState(() {
      _leaving = true;
      _retry = null;
    });
    _expiry?.cancel();
    _container?.invalidate(quizSyncProvider);
    try {
      final owner = _owner;
      if (reason == FamilyExit.expired || reason == FamilyExit.lastProfile) {
        await repository.forget();
      }
      final session = _session;
      await session?.finish();
      if (reason == FamilyExit.deleted && owner != null) {
        await widget.db.erase(owner);
      } else if (session?.saveFailed.value == true) {
        _retryExit(reason);
        return;
      }
      _welcome(reason);
    } on Exception {
      _retryExit(reason);
    } finally {
      _leaving = false;
    }
  }

  void _retryExit(FamilyExit reason) {
    if (!mounted) return;
    setState(() {
      _message = reason == FamilyExit.deleted
          ? 'Data keluarga di perangkat ini belum terhapus. Coba lagi.'
          : 'Data belum tersimpan. Jangan tutup aplikasi. Periksa ruang penyimpanan lalu coba lagi.';
      _retry = () => _leave(reason);
    });
  }

  @override
  Widget build(BuildContext context) {
    final container = _container;
    final retry = _retry;
    if (retry != null) return StorageProblem(onRetry: retry, message: _message);
    if (_leaving || container == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Membuka profil keluarga',
            ),
          ),
        ),
      );
    }
    return UncontrolledProviderScope(
      key: ObjectKey(container),
      container: container,
      child: ZhafirApp(session: _session),
    );
  }
}
