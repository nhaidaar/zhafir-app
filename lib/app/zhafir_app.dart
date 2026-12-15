import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/routes/app_router.dart';
import 'package:zhafir/core/routes/onboarding_routes.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter(onboardingRoutes);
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
        builder: (context, ref, _) {
          final settings = ref.watch(familySettingsControllerProvider);
          ref.listen(quizResultsControllerProvider, (before, after) {
            if (settings.sound &&
                before != null &&
                after.length > before.length) {
              SystemSound.play(SystemSoundType.click);
            }
          });
          return MaterialApp.router(
            title: 'Zhafir',
            debugShowCheckedModeBanner: false,
            locale: _indonesia,
            supportedLocales: const [_indonesia],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.light,
            routerConfig: ref.watch(_routerProvider),
            builder: (context, child) {
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  disableAnimations:
                      media.disableAnimations || settings.reduceMotion,
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
