import 'package:flutter/painting.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/child_profile.dart';

extension AvatarVisuals on Avatar {
  (String, String, Color) get _art => switch (this) {
    Avatar.bird => ('Burung', 'objects/bird', AppColors.sky),
    Avatar.orange => ('Jeruk', 'subjects/jeruk', AppColors.honey),
    Avatar.sprout => ('Tunas', 'subjects/bibit', AppColors.mint),
    Avatar.earth => ('Bumi', 'subjects/globe', AppColors.lavender),
  };
  String get label => _art.$1;
  String get asset => _art.$2;
  Color get color => _art.$3;
}

extension CompanionVisuals on Companion {
  String get label => switch (this) {
    Companion.rubi => 'Rubi',
    Companion.bilu => 'Bilu',
    Companion.luna => 'Luna',
  };
  String get greeting => switch (this) {
    Companion.rubi => 'Ayo main!',
    Companion.bilu => 'Ayo cari tahu!',
    Companion.luna => 'Salam kenal!',
  };
  Color get color => switch (this) {
    Companion.rubi => AppColors.outlinePressed,
    Companion.bilu => AppColors.mint,
    Companion.luna => AppColors.lavender,
  };
}
