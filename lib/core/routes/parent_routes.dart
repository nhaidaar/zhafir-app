import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zhafir/features/downloads/presentation/view_models/curriculum_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/family/presentation/views/verification_view.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/onboarding/presentation/views/nickname_view.dart';
import 'package:zhafir/features/onboarding/presentation/widgets/profile_actions.dart';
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
import 'package:zhafir/features/quiz/presentation/view_models/quiz_sync_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_sync_state.dart';
import 'package:zhafir/features/recovery/presentation/views/recovery_view.dart';
import 'package:zhafir/shared/models/child_profile.dart';

import 'subject_routes.dart';

// Approval belongs to this visit. No PIN or credential goes in the URL.
class _ParentAccess {
  const _ParentAccess(this.childId);
  final Object childId;
}

const _signIn = '/parent?returning=true';

enum Removed { profile, lastProfile, account }

final parentRoutes = [
  GoRoute(
    path: 'parent-gate',
    redirect: (_, state) => state.extra is ChildProfile ? null : _signIn,
    builder: (context, state) => ParentGateView(
      onConfirm: () async {
        final family = ProviderScope.containerOf(
          context,
          listen: false,
        ).read(familyAccessProvider);
        if (family != null) {
          final approved = await VerificationView.confirm(
            context,
            family,
            onPin: family.repository.verifyPin,
          );
          if (!context.mounted || !approved) return;
        }
        context.pushReplacement(
          '/family',
          extra: _ParentAccess((state.extra as ChildProfile).id),
        );
      },
    ),
  ),
  _parentRoute(
    'family',
    (context, ref, access, profile) => ParentHomeView(
      profile: profile,
      xp: ref.watch(levelScoresProvider).xpFor(profile.id),
      onRename: () async {
        final draft = ProfileDraft(profile);
        await NicknameView.edit(context, draft);
        if (context.mounted && draft.name != profile.name) {
          await saveProfile(context, ref, draft);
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
      onConfirm: () async {
        final family = ref.read(familyAccessProvider);
        if (family != null) {
          final confirmed = await VerificationView.confirm(
            context,
            family,
            onRemove: (code) =>
                family.repository.withdraw(profile.id as String, code),
            removalLabel: 'Hapus profil',
          );
          if (!context.mounted || !confirmed) return;
        }
        ref
            .read(familySettingsControllerProvider.notifier)
            .removeChild(profile.id);
        final empty = ref.read(profilesControllerProvider).profiles.isEmpty;
        if (empty && family != null) {
          return family.leave(FamilyExit.lastProfile);
        }
        context.go(
          '/removed',
          extra: empty ? Removed.lastProfile : Removed.profile,
        );
      },
    ),
  ),
  _accountRoute(
    'delete-account',
    (context, ref, access) => DeleteAccountView(
      onContinue: () => context.push('/confirm-account', extra: access),
    ),
  ),
  _accountRoute(
    'confirm-account',
    (context, ref, _) => ConfirmRemovalView(
      name: null,
      onConfirm: () async {
        final family = ref.read(familyAccessProvider);
        if (family != null) {
          final confirmed = await VerificationView.confirm(
            context,
            family,
            onRemove: family.repository.deleteAccount,
            removalLabel: 'Hapus akun keluarga',
          );
          if (!context.mounted || !confirmed) return;
        }
        ref.read(familySettingsControllerProvider.notifier).deleteAccount();
        if (family != null) return family.leave(FamilyExit.deleted);
        context.go('/removed', extra: Removed.account);
      },
    ),
  ),
  GoRoute(
    path: 'removed',
    redirect: (_, state) => state.extra is Removed ? null : '/',
    builder: (context, state) {
      final hasProfiles = state.extra == Removed.profile;
      return RemovalCompleteView(
        hasProfiles: hasProfiles,
        account: state.extra == Removed.account,
        onDone: () => hasProfiles
            ? context.go('/profiles', extra: true)
            : context.go('/'),
      );
    },
  ),
  _accountRoute(
    'sign-out',
    (context, ref, _) => ref.watch(pendingQuizzesProvider).isNotEmpty
        ? _pendingResults(context, ref)
        : ref.watch(downloadsProvider).pending.isNotEmpty
        ? RecoveryView.pending(
            onSecondary: context.pop,
            onPrimary: () =>
                Navigator.of(context).popUntil(ModalRoute.withName('journey')),
          )
        : const SignOutView(),
  ),
  _parentRoute('child-progress', (context, ref, access, profile) {
    return forGrade(ref, profile, (paths) {
      final scores = ref.watch(levelScoresProvider);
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
        scores: scores,
        last: last,
        stage: last == null
            ? null
            : scores.containsKey(last.key)
            ? 'Selesai'
            : ref.watch(lessonsProvider(last.key)).stage.label,
      );
    });
  }),
  _parentRoute('change-grade', (context, ref, access, profile) {
    if (ref
        .watch(pendingQuizzesProvider)
        .any((entry) => entry.key.child == profile.id)) {
      return _pendingResults(context, ref);
    }
    return ChangeGradeView(
      profile: profile,
      onChoose: (grade) async {
        if (grade != profile.grade) {
          final paths = ref.read(subjectCatalogProvider).value ?? const [];
          final current = paths
              .where(
                (p) =>
                    p.id == profile.pathId && p.grades.contains(profile.grade),
              )
              .firstOrNull;
          var choices = paths;
          if (current != null &&
              ref.read(curriculumRepositoryProvider) != null) {
            try {
              choices = await ref.read(gradePathsProvider(grade).future);
            } on FamilyError {
              // A missing map should not block an authorized grade change.
            }
            if (!context.mounted || ModalRoute.isCurrentOf(context) != true) {
              return;
            }
          }
          final next = choices
              .where(
                (p) =>
                    p.grades.contains(grade) &&
                    p.subject == current?.subject &&
                    p.topic?.name == current?.topic?.name,
              )
              .firstOrNull;
          final saved = await saveProfile(
            context,
            ref,
            ProfileDraft(profile)..grade = grade,
            pathId: next?.id,
          );
          if (!context.mounted || !saved) return;
        }
        context.pop();
      },
    );
  }),
];

Widget _pendingResults(BuildContext context, WidgetRef ref) =>
    RecoveryView.pending(
      retry: true,
      blocked:
          ref.watch(quizSyncProvider) == QuizSyncState.blocked &&
          !ref.watch(downloadsProvider).offline,
      onPrimary: ref.read(quizSyncProvider.notifier).sync,
      onSecondary: context.pop,
    );

// An empty family has no child from which to enter parent settings.
GoRoute _accountRoute(
  String path,
  Widget Function(BuildContext, WidgetRef, Object?) build,
) => GoRoute(
  path: path,
  redirect: (context, state) {
    if (state.extra is _ParentAccess) return null;
    final scope = ProviderScope.containerOf(context, listen: false);
    final profiles = scope.read(profilesControllerProvider);
    return scope.read(familyAccessProvider) != null &&
            profiles.signedIn &&
            profiles.profiles.isEmpty
        ? null
        : _signIn;
  },
  builder: (_, state) =>
      Consumer(builder: (context, ref, _) => build(context, ref, state.extra)),
);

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
