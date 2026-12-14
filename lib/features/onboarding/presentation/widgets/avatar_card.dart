import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';

class AvatarCard extends StatelessWidget {
  const AvatarCard({
    super.key,
    required this.avatar,
    required this.onTap,
    this.profile,
    this.selected,
  });
  final Avatar avatar;
  final VoidCallback onTap;
  final ChildProfile? profile;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final child = profile;
    final large = context.tablet && selected == null;
    final panelHeight = switch ((context.shortScreen, large, child != null)) {
      (true, _, _) => 80.0,
      (_, true, true) => 136.0,
      (_, true, false) => 172.0,
      (_, false, true) => 100.0,
      _ => selected == null ? 122.0 : 108.0,
    };
    return ChoiceCard(
      radius: 26,
      selected: selected,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppLayout.gap,
        children: [
          Container(
            height: panelHeight,
            decoration: BoxDecoration(
              color: avatar.color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: SvgPicture.asset(
                    'assets/${avatar.asset}.svg',
                    width: context.shortScreen
                        ? 72
                        : large
                        ? 128
                        : 90,
                    excludeFromSemantics: true,
                  ),
                ),
                if (selected == null) ...[
                  const Art('objects/sparkle', 10, 15, 16),
                  Positioned(
                    bottom: 15,
                    right: 12,
                    child: SvgPicture.asset(
                      'assets/objects/sparkle.svg',
                      width: 14,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (child == null)
            Text(
              avatar.label,
              textAlign: TextAlign.center,
              style: selected == null ? text.titleLarge : text.labelLarge,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                spacing: 4,
                children: [
                  Text(
                    child.name,
                    textAlign: TextAlign.center,
                    style: text.labelLarge,
                  ),
                  Text(
                    'Kelas ${child.grade}',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium!.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
