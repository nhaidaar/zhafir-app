import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rive/rive.dart' show RiveNative;
import 'package:zhafir/app/connected_app.dart';
import 'package:zhafir/app/local_session.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/features/family/data/family_api.dart';
import 'package:zhafir/features/family/data/family_database.dart';
import 'package:zhafir/features/family/data/remote_family_repository.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/services/font_license_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isAndroid || Platform.isIOS) {
    try {
      await RiveNative.init();
    } catch (error) {
      debugPrint(
        'Using static illustrations because Rive failed to load. $error',
      );
    }
  }
  registerFontLicense();
  await openFamily(getApplicationSupportDirectory);
}

Future<void> openFamily(
  Future<Directory> Function() supportDirectory, {
  bool preview = const bool.fromEnvironment('ZHAFIR_PREVIEW'),
  String apiUrl = appFlavor == 'staging'
      ? 'https://api.zhafir-staging.naufal.work'
      : const String.fromEnvironment('ZHAFIR_API_URL'),
}) async {
  void retry() =>
      openFamily(supportDirectory, preview: preview, apiUrl: apiUrl);
  try {
    final directory = await supportDirectory();
    if (preview) {
      final paths = await loadSubjectCatalog(rootBundle);
      final session = await LocalSession.open(
        File('${directory.path}/family.json'),
        paths,
      );
      runApp(
        UncontrolledProviderScope(
          container: session.container,
          child: ZhafirApp(session: session),
        ),
      );
      return;
    }
    final loopback = Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
    final api = FamilyApi(
      apiUrl.isEmpty && kDebugMode ? 'http://$loopback:8787' : apiUrl,
    );
    runApp(
      ConnectedApp(
        networks: Connectivity().onConnectivityChanged,
        repository: RemoteFamilyRepository(api),
        db: FamilyDatabase(File('${directory.path}/families.sqlite')),
      ),
    );
  } on ArgumentError {
    runApp(
      StorageProblem(
        onRetry: retry,
        message: 'Alamat layanan keluarga belum diatur dengan benar.',
      ),
    );
  } catch (_) {
    runApp(StorageProblem(onRetry: retry));
  }
}
