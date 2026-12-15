import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';

import '../view_models/profiles_state.dart';
import '../widgets/profile_actions.dart';

class CompanionView extends ConsumerStatefulWidget {
  const CompanionView({super.key, required this.profile});
  final ProfileDraft profile;

  @override
  ConsumerState<CompanionView> createState() => _CompanionViewState();
}

class _CompanionViewState extends ConsumerState<CompanionView> {
  late Companion _friend = widget.profile.companion;
  bool _saved = false;

  Future<void> _confirm() async {
    if (_saved) {
      context.go('/subjects', extra: widget.profile.saved!);
    } else {
      widget.profile.companion = _friend;
      final saved = await saveProfile(context, ref, widget.profile);
      if (mounted && saved) setState(() => _saved = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tablet = context.tablet;
    final text = Theme.of(context).textTheme;
    return LearningScaffold(
      label: 'Teman belajar',
      step: tablet ? (_saved ? 2 : 1) : null,
      total: 2,
      sections: [
        Heading(
          'Hai, ${widget.profile.name}!',
          description: tablet
              ? 'Pilih teman untuk menemani petualanganmu.'
              : 'Siapa yang ikut bertualang?',
        ),
        Column(
          spacing: context.shortScreen
              ? 12
              : tablet
              ? 24
              : 20,
          children: [
            _Greeting(friend: _friend, saved: _saved),
            ChoiceGrid(
              columns: 3,
              gap: tablet ? 24 : 12,
              children: [
                for (final friend in Companion.values)
                  ChoiceCard(
                    selected: friend == _friend,
                    padding: context.shortScreen ? 8 : 12,
                    onTap: () {
                      setState(() {
                        _friend = friend;
                        _saved = false;
                      });
                    },
                    child: Column(
                      spacing: AppLayout.gap,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (tablet)
                          Container(
                            height: 144,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: friend.color,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: SvgPicture.asset(
                              'assets/characters/${friend.name}-ready.svg',
                              width: 136,
                              excludeFromSemantics: true,
                            ),
                          )
                        else
                          FittedBox(
                            child: ClipOval(
                              child: Container(
                                width: 80,
                                height: 80,
                                color: friend.color,
                                child: Stack(
                                  children: [
                                    Art(
                                      'characters/${friend.name}-ready',
                                      -17,
                                      -6,
                                      114,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        Text(friend.label, style: text.labelLarge),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            _saved
                ? '${_friend.label} siap menemanimu!'
                : tablet
                ? 'Teman belajarmu bisa diganti nanti.'
                : 'Kamu bisa ganti teman nanti.',
            textAlign: TextAlign.center,
            style: _saved
                ? text.labelLarge!.copyWith(color: AppColors.success)
                : (tablet ? text.bodyLarge : text.bodyMedium)!.copyWith(
                    color: AppColors.textSecondary,
                  ),
          ),
        ),
        PrimaryAction(_saved ? 'Selesai' : 'Simpan teman', onTap: _confirm),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.friend, required this.saved});
  final Companion friend;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tablet = context.tablet;
    final compact = context.shortScreen;
    final large = MediaQuery.textScalerOf(context).scale(17) > 21;
    final asset = 'characters/${friend.name}-${saved ? 'cheer' : 'wave'}';
    final animated = IllustrationAsset.animationsEnabled(context);

    final greeting = Semantics(
      liveRegion: true,
      child: Text(
        saved
            ? 'Asyik, kita satu tim!'
            : 'Aku ${friend.label}. ${friend.greeting}',
        textAlign: TextAlign.center,
        style:
            (compact
                    ? text.labelMedium
                    : tablet
                    ? text.titleLarge
                    : text.labelLarge)!
                .copyWith(color: AppColors.plum),
      ),
    );
    return Column(
      spacing: AppLayout.gap,
      children: [
        if (large) greeting,
        Stack(
          children: [
            MeadowIllustration(
              width: tablet ? 672 : 342,
              height: tablet ? 342 : 253,
              cloudDrop: tablet ? 28 : 22,
              children: [
                Positioned(
                  left: tablet ? 206 : 79,
                  top: tablet ? 82 : 59,
                  width: tablet ? 260 : 185,
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppTheme.swapDuration,
                    child: Stack(
                      key: ValueKey(asset),
                      children: [
                        // Bilu and the grass share the same green.
                        if (!animated && friend == Companion.bilu)
                          ImageFiltered(
                            imageFilter: ImageFilter.dilate(
                              radiusX: 2,
                              radiusY: 2,
                            ),
                            child: SvgPicture.asset(
                              'assets/$asset.svg',
                              excludeFromSemantics: true,
                              colorFilter: const ColorFilter.mode(
                                AppColors.surface,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        IllustrationAsset(asset),
                      ],
                    ),
                  ),
                ),
                Art(
                  'objects/sparkle',
                  tablet ? 175 : 61,
                  tablet ? 120 : 94,
                  tablet ? 36 : 23,
                ),
                Art(
                  'objects/sparkle',
                  tablet ? 476 : 268,
                  tablet ? 214 : 164,
                  tablet ? 30 : 24,
                ),
                if (!saved && !animated)
                  Art(
                    'objects/wave-marks',
                    tablet ? 201 : 70,
                    tablet ? 166 : 126,
                    tablet ? 40 : 31,
                  ),
              ],
            ),
            if (!large)
              Positioned(
                top: compact
                    ? 4
                    : tablet
                    ? 20
                    : 16,
                left: 12,
                right: 12,
                child: Center(
                  child: Container(
                    alignment: Alignment.center,
                    constraints: BoxConstraints(
                      maxWidth: tablet ? 402 : 310,
                      minHeight: compact
                          ? 26
                          : tablet
                          ? 64
                          : 44,
                    ),
                    decoration: const ShapeDecoration(
                      shape: StadiumBorder(),
                      color: AppColors.surface,
                    ),
                    child: greeting,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
