import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';

class FamilyProfile extends StatelessWidget {
  const FamilyProfile(
    this.profile, {
    super.key,
    this.onRename,
    this.background = AppColors.surface,
    this.trailing,
    this.detail,
  });

  final ChildProfile profile;
  final VoidCallback? onRename;
  final Color background;
  final String? detail;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final stacked =
        width < 360 ||
        width < 480 && MediaQuery.textScalerOf(context).scale(16) > 21;
    final white = background == AppColors.surface;
    final content = Row(
      spacing: AppLayout.gap,
      children: [
        CircleAvatar(
          radius: onRename == null ? 32 : 38,
          backgroundColor: white ? profile.avatar.color : AppColors.surface,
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
              if (onRename != null)
                Text(
                  'Ubah nama',
                  style: text.labelMedium!.copyWith(color: AppColors.reward),
                ),
              if (stacked) ?trailing,
            ],
          ),
        ),
        if (!stacked) ?trailing,
      ],
    );
    if (onRename != null) {
      return ChoiceCard(padding: 16, onTap: onRename!, child: content);
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
        border: white ? Border.all(color: AppColors.divider) : null,
        boxShadow: white ? const [AppTheme.bubble] : null,
      ),
      child: content,
    );
  }
}
