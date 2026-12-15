import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zhafir/core/routes/parent_routes.dart';
import 'package:zhafir/core/routes/subject_routes.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/family/presentation/views/verification_view.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';

import '../../features/onboarding/presentation/view_models/profiles_state.dart';
import '../../features/onboarding/presentation/views/avatar_view.dart';
import '../../features/onboarding/presentation/views/companion_view.dart';
import '../../features/onboarding/presentation/views/consent_view.dart';
import '../../features/onboarding/presentation/views/grade_view.dart';
import '../../features/onboarding/presentation/views/handoff_view.dart';
import '../../features/onboarding/presentation/views/nickname_view.dart';
import '../../features/onboarding/presentation/views/parent_access_view.dart';
import '../../features/onboarding/presentation/views/parent_notice_view.dart';
import '../../features/onboarding/presentation/views/profiles_view.dart';
import '../../features/onboarding/presentation/views/welcome_view.dart';

const _returningParent = '/parent?returning=true';

bool _connected(BuildContext context) {
  final scope = ProviderScope.containerOf(context, listen: false);
  return scope.read(familyAccessProvider) != null &&
      scope.read(profilesControllerProvider).signedIn;
}

ProfilesView _picker(BuildContext context, {bool home = false}) => ProfilesView(
  home: home,
  onAdd: () => context.push<void>('/consent', extra: true),
  onSelect: (draft) => context.push<void>('/handoff', extra: draft),
);

final onboardingRoutes = [
  GoRoute(
    path: '/',
    builder: (context, _) => _connected(context)
        ? _picker(context, home: true)
        : WelcomeView(
            onStart: ({required returning}) =>
                context.push(returning ? _returningParent : '/parent'),
          ),
    routes: [
      ...subjectRoutes,
      ...parentRoutes,
      GoRoute(
        path: 'parent',
        redirect: (context, _) => _connected(context) ? '/' : null,
        builder: (context, state) {
          final access = ProviderScope.containerOf(
            context,
            listen: false,
          ).read(familyAccessProvider);
          if (access != null) return VerificationView(access: access);
          return ParentAccessView(
            onContinue: () {
              final returning =
                  state.uri.queryParameters['returning'] == 'true';
              if (returning) {
                ProviderScope.containerOf(
                  context,
                  listen: false,
                ).read(profilesControllerProvider.notifier).setSignedIn(true);
              }
              context.push(returning ? '/profiles' : '/consent', extra: true);
            },
          );
        },
      ),
      GoRoute(
        path: 'help',
        builder: (_, _) => const ParentNoticeView(declined: false),
      ),
      GoRoute(
        path: 'declined',
        builder: (_, _) => const ParentNoticeView(declined: true),
      ),
      GoRoute(
        path: 'profiles',
        redirect: (context, state) => _connected(context)
            ? '/'
            : state.extra == true
            ? null
            : _returningParent,
        builder: (context, _) => _picker(context),
      ),
      GoRoute(
        path: 'switch',
        redirect: (_, state) => state.extra == true ? null : _returningParent,
        builder: (context, _) => ProfilesView(
          onSelect: (draft) =>
              context.push<void>('/switch-child', extra: draft),
        ),
      ),
      _profileRoute(
        'switch-child',
        (context, draft) => HandoffView(
          profile: draft,
          canEdit: false,
          onReady: () => context.push('/companion', extra: draft),
        ),
      ),
      GoRoute(
        path: 'consent',
        redirect: (_, state) => state.extra == true ? null : '/parent',
        builder: (context, _) => ConsentView(
          onAgree: () => context.push('/nickname', extra: ProfileDraft()),
        ),
      ),
      _profileRoute(
        'nickname',
        (context, draft) => NicknameView(
          profile: draft,
          onNext: () => context.push<void>('/avatar', extra: draft),
        ),
      ),
      _profileRoute(
        'edit-name',
        (_, draft) => NicknameView(profile: draft, onNext: null),
      ),
      _profileRoute(
        'avatar',
        (context, draft) => AvatarView(
          onChoose: (avatar) {
            draft.avatar = avatar;
            context.push('/grade', extra: draft);
          },
        ),
      ),
      _profileRoute(
        'grade',
        (context, draft) => GradeView(
          onChoose: (grade) {
            draft.grade = grade;
            context.push('/handoff', extra: draft);
          },
        ),
      ),
      _profileRoute(
        'handoff',
        (context, draft) => HandoffView(
          profile: draft,
          together: draft.saved == null && _connected(context),
          onReady: () => context.push('/companion', extra: draft),
        ),
      ),
      _profileRoute('companion', (_, draft) => CompanionView(profile: draft)),
    ],
  ),
];

// Drafts stay in memory so a child's name never appears in a URL.
GoRoute _profileRoute(
  String path,
  Widget Function(BuildContext, ProfileDraft) build,
) => GoRoute(
  path: path,
  redirect: (_, state) => state.extra is ProfileDraft ? null : '/',
  builder: (context, state) => build(context, state.extra as ProfileDraft),
);
