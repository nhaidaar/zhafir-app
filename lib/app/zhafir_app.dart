import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/routes/app_router.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/onboarding/presentation/welcome_screen.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter([
    GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
  ]);
  ref.onDispose(router.dispose);
  return router;
});

class ZhafirApp extends StatelessWidget {
  const ZhafirApp({super.key});

  static const _indonesia = Locale('id', 'ID');

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          title: 'Zhafir',
          debugShowCheckedModeBanner: false,
          locale: _indonesia,
          supportedLocales: const [_indonesia],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light,
          routerConfig: ref.watch(_routerProvider),
        ),
      ),
    );
  }
}
