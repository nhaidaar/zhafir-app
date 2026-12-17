import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/local_session.dart';
import 'package:zhafir/core/routes/app_router.dart';
import 'package:zhafir/core/routes/onboarding_routes.dart';
import 'package:zhafir/core/routes/parent_routes.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final access = ref.read(familyAccessProvider);
  final removed = switch (access?.exit) {
    FamilyExit.deleted => Removed.account,
    FamilyExit.lastProfile => Removed.lastProfile,
    _ => null,
  };
  final router = createAppRouter(
    onboardingRoutes,
    start: removed != null
        ? '/removed'
        : access?.startConsent == true
        ? '/consent'
        : access?.exit == FamilyExit.expired
        ? '/parent'
        : null,
    extra: removed,
    signedIn: ref.read(profilesControllerProvider).signedIn,
  );
  ref.onDispose(router.dispose);
  return router;
});

class ZhafirApp extends StatelessWidget {
  const ZhafirApp({super.key, this.session});
  final LocalSession? session;

  static const _indonesia = Locale('id', 'ID');

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(familySettingsControllerProvider);
          ref.listen(quizResultsControllerProvider, (before, after) {
            if (before == null || after.length <= before.length) return;
            if (settings.sound) SystemSound.play(SystemSoundType.click);
            if (settings.vibration) HapticFeedback.lightImpact();
          });
          return MaterialApp.router(
            title: appFlavor == 'staging' ? 'Zhafir (Staging)' : 'Zhafir',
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
                child: session == null
                    ? child!
                    : ValueListenableBuilder(
                        valueListenable: session!.saveFailed,
                        child: child,
                        builder: (context, failed, app) => Stack(
                          fit: StackFit.expand,
                          children: [
                            app!,
                            if (failed)
                              StorageProblem(
                                onRetry: session!.flush,
                                saving: true,
                              ),
                          ],
                        ),
                      ),
              );
            },
          );
        },
      ),
    );
  }
}

class StorageProblem extends StatelessWidget {
  const StorageProblem({
    super.key,
    required this.onRetry,
    this.saving = false,
    this.message,
  });
  final VoidCallback onRetry;
  final bool saving;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final view = LearningScaffold(
      label: 'Data keluarga',
      header: const Text('Data keluarga', textAlign: TextAlign.center),
      sections: [
        Text(
          saving
              ? 'Kemajuanmu belum tersimpan. Jangan tutup aplikasi. Minta orang tua memeriksa ruang penyimpanan.'
              : message ?? 'Data keluarga belum bisa dibuka. Minta orang tua untuk mencoba lagi.',
          textAlign: TextAlign.center,
        ),
        PrimaryAction('Coba lagi', onTap: onRetry),
      ],
    );
    if (saving) return BlockSemantics(child: view);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: view,
    );
  }
}
