import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/onboarding/presentation/welcome_screen.dart';

class ZhafirApp extends StatelessWidget {
  const ZhafirApp({super.key});

  static const _indonesia = Locale('id', 'ID');

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'Zhafir',
        debugShowCheckedModeBanner: false,
        locale: _indonesia,
        supportedLocales: const [_indonesia],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light,
        home: const WelcomeScreen(),
      ),
    );
  }
}
