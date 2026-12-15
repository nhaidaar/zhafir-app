import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';

class FamilyProfile extends StatelessWidget {
  const FamilyProfile(
    this.profile, {
    super.key,
    this.action,
    this.trailing,
    this.detail,
  });

  final ChildProfile profile;
  final String? action, detail;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final stacked =
        MediaQuery.sizeOf(context).width < 480 &&
        MediaQuery.textScalerOf(context).scale(16) > 21;
    return Row(
      spacing: AppLayout.gap,
      children: [
        CircleAvatar(
          radius: action == null ? 32 : 38,
          backgroundColor: profile.avatar.color,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: IllustrationAsset(profile.avatar.asset),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(profile.name, style: text.titleLarge),
              Text(
                detail ?? 'Kelas ${profile.grade}',
                style: text.bodyLarge!.copyWith(color: AppColors.textSecondary),
              ),
              if (action != null)
                Text(
                  action!,
                  style: text.labelMedium!.copyWith(color: AppColors.reward),
                ),
              if (stacked) ?trailing,
            ],
          ),
        ),
        if (!stacked) ?trailing,
      ],
    );
  }
}
