import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/onboarding/presentation/views/nickname_view.dart';
import 'package:zhafir/features/parent/presentation/views/change_grade_view.dart';
import 'package:zhafir/features/parent/presentation/views/family_settings_view.dart';
import 'package:zhafir/features/parent/presentation/views/parent_gate_view.dart';
import 'package:zhafir/features/parent/presentation/views/parent_home_view.dart';
import 'package:zhafir/features/parent/presentation/views/parent_progress_view.dart';
import 'package:zhafir/features/parent/presentation/views/sign_out_view.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/shared/models/child_profile.dart';

import 'subject_routes.dart';

// A simulated confirmation belongs to this visit and never goes in the URL.
class _ParentAccess {
  const _ParentAccess(this.childId);
  final Object childId;
}

const _signIn = '/parent?returning=true';

final parentRoutes = [
  GoRoute(
    path: 'parent-gate',
    redirect: (_, state) => state.extra is ChildProfile ? null : _signIn,
    builder: (context, state) => ParentGateView(
      onConfirm: () => context.pushReplacement(
        '/family',
        extra: _ParentAccess((state.extra as ChildProfile).id),
      ),
    ),
  ),
  _parentRoute(
    'family',
    (context, ref, access, profile) => ParentHomeView(
      profile: profile,
      xp: ref.watch(quizResultsControllerProvider).xpFor(profile.id),
      onRename: () async {
        final draft = ProfileDraft(profile);
        await NicknameView.edit(context, draft);
        if (context.mounted && draft.name != profile.name) {
          ref.read(profilesControllerProvider.notifier).save(draft);
        }
      },
      onProgress: () => context.push('/child-progress', extra: access),
      onSettings: () => context.push('/family-settings', extra: access),
      onGrade: () => context.push('/change-grade', extra: access),
    ),
  ),
  _parentRoute(
    'family-settings',
    (context, ref, access, profile) => FamilySettingsView(
      onSignOut: () => context.push('/sign-out', extra: access),
    ),
  ),
  _parentRoute(
    'sign-out',
    (context, ref, access, profile) => SignOutView(
      onConfirm: () {
        ref.read(downloadsProvider.notifier).clear();
        context.go('/');
      },
    ),
  ),
  _parentRoute('child-progress', (context, ref, access, profile) {
    return forGrade(ref, profile, (paths) {
      final history = ref.watch(quizResultsControllerProvider);
      final last = ref
          .watch(lessonVisitsProvider)
          .where(
            (visit) =>
                visit.key.child == profile.id &&
                visit.key.grade == profile.grade,
          )
          .firstOrNull;
      return ParentProgressView(
        profile: profile,
        paths: paths,
        history: history,
        last: last,
        stage: last == null
            ? null
            : history.forLevel(last.key).isNotEmpty
            ? 'Selesai'
            : ref.watch(lessonsProvider(last.key)).stage.label,
      );
    });
  }),
  _parentRoute(
    'change-grade',
    (context, ref, access, profile) => ChangeGradeView(
      profile: profile,
      onChoose: (grade) {
        if (grade != profile.grade) {
          ref
              .read(profilesControllerProvider.notifier)
              .save(ProfileDraft(profile)..grade = grade);
        }
        context.pop();
      },
    ),
  ),
];

GoRoute _parentRoute(
  String path,
  Widget Function(BuildContext, WidgetRef, _ParentAccess, ChildProfile) build,
) => GoRoute(
  path: path,
  redirect: (_, state) => state.extra is _ParentAccess ? null : _signIn,
  builder: (_, state) => Consumer(
    builder: (context, ref, _) {
      final access = state.extra as _ParentAccess;
      final profile = ref
          .watch(profilesControllerProvider)
          .find(access.childId);
      if (profile == null) return const SizedBox.shrink();
      return build(context, ref, access, profile);
    },
  ),
);
