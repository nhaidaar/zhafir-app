import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../widgets/avatar_card.dart';
import '../widgets/setup_hint.dart';

class AvatarView extends StatelessWidget {
  const AvatarView({super.key, required this.onChoose});
  final ValueChanged<Avatar> onChoose;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Avatar anak',
    step: 2,
    sections: [
      const Heading(
        'Pilih avatar anak',
        description: 'Pilih satu gambar agar anak\nmudah mengenali profilnya.',
      ),
      ChoiceGrid(
        columns: MediaQuery.orientationOf(context) == Orientation.landscape
            ? 4
            : 2,
        gap: context.tablet ? 24 : AppLayout.gap,
        children: [
          for (final avatar in Avatar.values)
            AvatarCard(avatar: avatar, onTap: () => onChoose(avatar)),
        ],
      ),
      const SetupHint('Ketuk satu gambar untuk memilih kelas.', bottom: 68),
    ],
  );
}
