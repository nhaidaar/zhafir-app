import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rive/rive.dart' show RiveNative;
import 'package:zhafir/app/local_session.dart';
import 'package:zhafir/app/zhafir_app.dart';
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

Future<void> openFamily(Future<Directory> Function() supportDirectory) async {
  final LocalSession session;
  try {
    final directory = await supportDirectory();
    session = await LocalSession.open(
      File('${directory.path}/family.json'),
      await loadSubjectCatalog(rootBundle),
    );
  } catch (_) {
    runApp(StorageProblem(onRetry: () => openFamily(supportDirectory)));
    return;
  }
  runApp(
    UncontrolledProviderScope(
      container: session.container,
      child: ZhafirApp(session: session),
    ),
  );
}
