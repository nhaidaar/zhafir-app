import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:rive/rive.dart' show RiveNative;
import 'package:zhafir/app/zhafir_app.dart';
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
  runApp(const ZhafirApp());
}
