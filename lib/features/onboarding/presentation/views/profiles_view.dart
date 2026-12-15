import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/beru_hero.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../view_models/profiles_controller.dart';
import '../view_models/profiles_state.dart';
import '../widgets/avatar_card.dart';
import '../widgets/profile_actions.dart';
import 'nickname_view.dart';

class ProfilesView extends ConsumerStatefulWidget {
  const ProfilesView({
    super.key,
    this.onAdd,
    required this.onSelect,
    this.home = false,
  });
  final bool home;
  final Future<void> Function(ProfileDraft) onSelect;
  final Future<void> Function()? onAdd;

  @override
  ConsumerState<ProfilesView> createState() => _ProfilesViewState();
}

class _ProfilesViewState extends ConsumerState<ProfilesView> {
  bool _editing = false;

  Future<void> _select(ChildProfile profile) async {
    final draft = ProfileDraft(profile);
    if (_editing) {
      await NicknameView.edit(context, draft);
    } else {
      await widget.onSelect(draft);
    }
    if (!mounted) return;
    final saved = draft.saved ?? profile;
    if (draft.name != saved.name || draft.avatar != saved.avatar) {
      await saveProfile(context, ref, draft);
      if (!mounted) return;
    }
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final profiles = ref.watch(profilesControllerProvider).profiles;
    final text = Theme.of(context).textTheme;
    Widget card(ChildProfile profile) => AvatarCard(
      avatar: profile.avatar,
      profile: profile,
      onTap: () => _select(profile),
    );
    return LearningScaffold(
      label: 'Keluarga',
      showBack: !widget.home,
      trailing: widget.onAdd == null || profiles.isEmpty
          ? null
          : RoundAction(
              label: _editing ? 'Selesai mengatur profil' : 'Kelola profil',
              icon: _editing ? 'close' : 'settings',
              onTap: () => setState(() => _editing = !_editing),
            ),
      sections: [
        if (profiles.isEmpty)
          const Heading(
            'Belum ada profil anak',
            description: 'Tambah profil untuk mulai belajar.',
          )
        else if (_editing)
          const Heading(
            'Ubah nama anak',
            description: 'Pilih profil yang ingin diubah namanya.',
          )
        else
          const Heading(
            'Siapa yang belajar?',
            description: 'Pilih profil untuk melanjutkan.',
          ),
        Column(
          spacing: 20,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (profiles.length == 1)
              Align(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.tablet ? 264 : 216,
                  ),
                  child: card(profiles.single),
                ),
              )
            else if (profiles.isNotEmpty)
              ChoiceGrid(
                columns: context.tablet && profiles.length >= 3 ? 3 : 2,
                children: profiles.map(card).toList(),
              ),
            if (!_editing && widget.onAdd != null)
              ChoiceCard(
                onTap: widget.onAdd!,
                radius: 20,
                padding: 16,
                child: Row(
                  spacing: 12,
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.lavender,
                      child: AppIcon('add', color: AppColors.reward),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text('Tambah profil', style: text.labelLarge),
                          Text(
                            'Buat tempat belajar baru',
                            style: text.bodyMedium!.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AppIcon('next', color: AppColors.reward),
                  ],
                ),
              ),
            if (widget.home && profiles.isEmpty) ...[
              OutlinedButton(
                onPressed: () => context.push('/sign-out'),
                child: const Text('Keluar dari akun'),
              ),
              TextButton(
                onPressed: () => context.push('/delete-account'),
                child: const Text('Hapus akun'),
              ),
            ],
            const MeadowIllustration(
              height: 202,
              children: [
                BeruHero('wave', 83, 19, 174),
                Art('objects/sparkle', 74, 62, 28),
                Art('objects/sparkle', 262, 84, 20),
              ],
            ),
            const SizedBox.shrink(),
          ],
        ),
      ],
    );
  }
}
