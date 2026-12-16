import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/family_repository.dart';

// The standalone preview has no account or remote access.
final familyAccessProvider = Provider<FamilyAccess?>((ref) => null);

final flushSessionProvider = Provider<Future<void> Function()?>((ref) => null);

enum FamilyExit { signedOut, expired, lastProfile, deleted }

class FamilyAccess {
  FamilyAccess({
    required this.repository,
    required this.enter,
    required this.leave,
    this.pinSet = true,
    this.startConsent = false,
    this.exit,
  });

  final FamilyRepository repository;
  final Future<void> Function(Family) enter;
  final Future<void> Function(FamilyExit) leave;
  final bool startConsent;
  final FamilyExit? exit;
  bool pinSet;
}
