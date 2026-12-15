import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/family/presentation/views/verification_view.dart';
import 'package:zhafir/shared/models/child_profile.dart';

import '../view_models/profiles_controller.dart';
import '../view_models/profiles_state.dart';

Future<bool> saveProfile(
  BuildContext context,
  WidgetRef ref,
  ProfileDraft draft, {
  String? pathId,
}) async {
  final access = ref.read(familyAccessProvider);
  final previous = draft.saved;
  ChildProfile? created;
  if (access != null) {
    final next = draft.toProfile(pathId: pathId);
    if (previous != null &&
        next.name == previous.name &&
        next.grade == previous.grade &&
        next.avatar == previous.avatar &&
        next.companion == previous.companion) {
      return true;
    }
    final saved = await VerificationView.confirm(
      context,
      access,
      onPin: (pin) async {
        if (previous == null) {
          created = await access.repository.add(next, pin);
        } else {
          await access.repository.edit(previous, next, pin);
        }
      },
    );
    if (!context.mounted || !saved) return false;
  }
  ref
      .read(profilesControllerProvider.notifier)
      .save(draft, pathId: pathId, created: created);
  return true;
}
