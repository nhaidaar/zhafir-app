import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/beru_hero.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../view_models/profiles_state.dart';
import '../widgets/avatar_card.dart';
import 'nickname_view.dart';

class HandoffView extends StatefulWidget {
  const HandoffView({
    super.key,
    required this.profile,
    required this.onReady,
    this.canEdit = true,
    this.together = false,
  });
  final ProfileDraft profile;
  final VoidCallback onReady;
  final bool canEdit;
  final bool together;

  @override
  State<HandoffView> createState() => _HandoffViewState();
}

class _HandoffViewState extends State<HandoffView> {
  Future<void> _edit() async {
    await NicknameView.edit(context, widget.profile);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final text = Theme.of(context).textTheme;
    final avatar = profile.avatar;
    final tablet = context.tablet;
    final action = widget.together
        ? 'Pilih bersama'
        : tablet
        ? 'Berikan kepada anak'
        : 'Aku siap!';
    const togetherHint =
        'Pilih teman belajar bersama anak. Setelah itu, orang tua perlu memasukkan PIN untuk menyimpan profil.';
    final details = Row(
      spacing: 16,
      children: [
        CircleAvatar(
          radius: tablet ? 36 : 32,
          backgroundColor: avatar.color,
          child: SvgPicture.asset(
            'assets/${avatar.asset}.svg',
            width: tablet ? 60 : 52,
            semanticsLabel: 'Avatar ${avatar.label}',
          ),
        ),
        Expanded(
          child: Column(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(profile.name, style: text.titleLarge),
              Text(
                'Kelas ${profile.grade}',
                style: text.bodyLarge!.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        if (tablet && widget.canEdit)
          _Pill('Ubah nama', 'profile', style: text.labelLarge!)
        else
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.success,
            child: AppIcon('done', color: AppColors.surface, size: 22),
          ),
      ],
    );
    final info = widget.canEdit
        ? Semantics(
            hint: 'Ubah nama anak',
            child: ChoiceCard(onTap: _edit, padding: 16, child: details),
          )
        : Padding(padding: const EdgeInsets.all(16), child: details);

    if (tablet && widget.canEdit) {
      return LearningScaffold(
        label: 'Keluarga',
        header: Row(
          spacing: 16,
          children: [
            RoundAction(
              icon: 'back',
              label: 'Kembali',
              onTap: () => context.pop(),
            ),
            Expanded(child: Text('Keluarga', style: text.titleLarge)),
            _Pill('Orang tua', 'shield', style: text.labelMedium!),
          ],
        ),
        sections: [
          Heading(
            'Profil anak',
            start: true,
            description: widget.together
                ? togetherHint
                : 'Pilih nama panggilan dan gambar yang mudah dikenali anak.',
          ),
          Column(
            spacing: AppLayout.gutter,
            children: [_TabletWelcome(profile.name), info],
          ),
          Column(
            spacing: AppLayout.gutter,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Avatar anak', style: text.titleLarge),
              ChoiceGrid(
                columns: 4,
                gap: 24,
                children: [
                  for (final choice in Avatar.values)
                    AvatarCard(
                      avatar: choice,
                      selected: choice == avatar,
                      onTap: () => setState(() => profile.avatar = choice),
                    ),
                ],
              ),
            ],
          ),
          PrimaryAction(action, onTap: widget.onReady),
        ],
      );
    }
    return LearningScaffold(
      label: 'Profil siap',
      step: widget.canEdit ? 4 : null,
      sections: [
        Column(
          spacing: context.shortScreen ? 12 : 32,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MeadowIllustration(
              height: 262,
              children: [
                const BeruHero('cheer', 4, 55, 194),
                const Art('objects/sparkle', 212, 25, 20),
                Positioned(
                  left: 195,
                  top: 43,
                  child: CircleAvatar(
                    radius: 61,
                    backgroundColor: AppColors.surface,
                    child: SvgPicture.asset(
                      'assets/${avatar.asset}.svg',
                      width: 98,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                const Positioned(
                  left: 278,
                  top: 130,
                  child: CircleAvatar(
                    backgroundColor: AppColors.success,
                    child: AppIcon('done', color: AppColors.surface),
                  ),
                ),
              ],
            ),
            Heading(
              widget.together
                  ? 'Teman untuk ${profile.name}'
                  : 'Sekarang giliran anak',
            ),
            info,
            Text(
              widget.together
                  ? togetherHint
                  : 'Berikan perangkat ini kepada anak.\nBeru siap menemani!',
              style: text.bodyLarge!.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        PrimaryAction(action, onTap: widget.onReady),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.icon, {required this.style});
  final String label;
  final String icon;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => Container(
    decoration: const ShapeDecoration(
      color: AppColors.lavender,
      shape: StadiumBorder(),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        AppIcon(icon, size: 20, color: AppColors.reward),
        Text(label, style: style.copyWith(color: AppColors.reward)),
      ],
    ),
  );
}

class _TabletWelcome extends StatelessWidget {
  const _TabletWelcome(this.name);
  final String name;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MeadowIllustration(
      width: 672,
      height: 216,
      children: [
        const BeruHero('wave', 396, 12, 200),
        const Art('objects/sparkle', 551, 32, 32),
        Positioned(
          left: 24,
          top: 51,
          width: 368,
          height: 114,
          child: Container(
            padding: const EdgeInsets.all(24),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hai, $name!', style: text.headlineMedium),
                  Text(
                    'Aku Beru. Salam kenal!',
                    style: text.bodyLarge!.copyWith(color: AppColors.plum),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Art('objects/sparkle', 356, 120, 22),
      ],
    );
  }
}
