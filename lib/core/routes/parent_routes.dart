import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/onboarding/presentation/views/nickname_view.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/parent/presentation/views/change_grade_view.dart';
import 'package:zhafir/features/parent/presentation/views/confirm_removal_view.dart';
import 'package:zhafir/features/parent/presentation/views/delete_account_view.dart';
import 'package:zhafir/features/parent/presentation/views/family_settings_view.dart';
import 'package:zhafir/features/parent/presentation/views/parent_gate_view.dart';
import 'package:zhafir/features/parent/presentation/views/parent_home_view.dart';
import 'package:zhafir/features/parent/presentation/views/parent_progress_view.dart';
import 'package:zhafir/features/parent/presentation/views/permission_view.dart';
import 'package:zhafir/features/parent/presentation/views/removal_complete_view.dart';
import 'package:zhafir/features/parent/presentation/views/sign_out_view.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/recovery/presentation/views/recovery_view.dart';
import 'package:zhafir/shared/models/child_profile.dart';

import 'subject_routes.dart';

// A simulated confirmation belongs to this visit and never goes in the URL.
class _ParentAccess {
  const _ParentAccess(this.childId);
  final Object childId;
}

const _signIn = '/parent?returning=true';

enum _Removed { profile, lastProfile, account }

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
      onPermission: () => context.push('/child-permission', extra: access),
      onDelete: () => context.push('/delete-account', extra: access),
      onSignOut: () => context.push('/sign-out', extra: access),
    ),
  ),
  _parentRoute(
    'child-permission',
    (context, ref, access, profile) => PermissionView(
      profile: profile,
      onWithdraw: () => context.push('/remove-profile', extra: access),
    ),
  ),
  _parentRoute(
    'remove-profile',
    (context, ref, access, profile) => ConfirmRemovalView(
      name: profile.name,
      onConfirm: () {
        ref
            .read(familySettingsControllerProvider.notifier)
            .removeChild(profile.id);
        final empty = ref.read(profilesControllerProvider).profiles.isEmpty;
        context.go(
          '/removed',
          extra: empty ? _Removed.lastProfile : _Removed.profile,
        );
      },
    ),
  ),
  _parentRoute(
    'delete-account',
    (context, ref, access, profile) => DeleteAccountView(
      onContinue: () => context.push('/confirm-account', extra: access),
    ),
  ),
  _parentRoute(
    'confirm-account',
    (context, ref, access, profile) => ConfirmRemovalView(
      name: null,
      onConfirm: () {
        ref.read(familySettingsControllerProvider.notifier).deleteAccount();
        context.go('/removed', extra: _Removed.account);
      },
    ),
  ),
  GoRoute(
    path: 'removed',
    redirect: (_, state) => state.extra is _Removed ? null : '/',
    builder: (context, state) {
      final hasProfiles = state.extra == _Removed.profile;
      return RemovalCompleteView(
        hasProfiles: hasProfiles,
        account: state.extra == _Removed.account,
        onDone: () => hasProfiles
            ? context.go('/profiles', extra: true)
            : context.go('/'),
      );
    },
  ),
  _parentRoute(
    'sign-out',
    (context, ref, access, profile) =>
        ref.watch(downloadsProvider).pending.isNotEmpty
        ? RecoveryView.pending(
            onSecondary: context.pop,
            onPrimary: () =>
                Navigator.of(context).popUntil(ModalRoute.withName('journey')),
          )
        : SignOutView(
            onConfirm: () {
              ref.read(familySettingsControllerProvider.notifier).signOut();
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
          final paths = ref.read(subjectCatalogProvider).value ?? const [];
          final current = paths
              .where((p) => p.id == profile.pathId)
              .firstOrNull;
          final next = paths
              .where(
                (p) =>
                    p.grades.contains(grade) &&
                    p.subject == current?.subject &&
                    p.topic?.name == current?.topic?.name,
              )
              .firstOrNull;
          ref
              .read(profilesControllerProvider.notifier)
              .save(ProfileDraft(profile)..grade = grade, pathId: next?.id);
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
