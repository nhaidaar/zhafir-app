import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/grade_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../widgets/family_profile.dart';

class ChangeGradeView extends StatelessWidget {
  const ChangeGradeView({
    super.key,
    required this.profile,
    required this.onChoose,
  });
  final ChildProfile profile;
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Orang tua',
    sections: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.shortScreen ? AppLayout.gutter : 48,
        children: [
          const Heading(
            'Ubah kelas anak',
            description: 'XP dan kemajuan di kelas sebelumnya tetap tersimpan.',
          ),
          FamilyProfile(profile),
          GradeGrid(current: profile.grade, onChoose: onChoose),
        ],
      ),
      OutlinedButton(
        onPressed: () => context.pop(),
        child: const Text('Tetap di kelas ini', textAlign: TextAlign.center),
      ),
    ],
  );
}
