import 'package:flutter/widgets.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';

const accessories = {'bow': 'pita', 'hat': 'topi', 'crown': 'mahkota'};

class DressedCompanion extends StatelessWidget {
  const DressedCompanion(this.friend, this.item, {super.key});
  final Companion friend;
  final String? item;

  @override
  Widget build(BuildContext context) {
    final name = accessories[item];
    final bow = item == 'bow';
    return Semantics(
      image: true,
      label: name == null ? friend.label : '${friend.label} memakai $name',
      child: FittedBox(
        child: SizedBox.square(
          dimension: 336,
          child: Stack(
            children: [
              Positioned(
                left: 8,
                top: 16,
                width: 320,
                height: 320,
                child: IllustrationAsset('characters/${friend.name}-ready'),
              ),
              if (name != null)
                Positioned(
                  left: bow ? 119 : 112,
                  top: bow
                      ? 176
                      : friend == Companion.bilu
                      ? 10
                      : 2,
                  width: bow ? 76 : 104,
                  child: Transform.rotate(
                    angle: -.05,
                    child: IllustrationAsset('rewards/$item'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
