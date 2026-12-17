import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';

import '../../domain/rewards.dart';
import 'rewards_state.dart';

final todayProvider = Provider.autoDispose((ref) {
  final now = DateTime.now().toUtc();
  final today = quizDay(now);
  final midnight = DateTime.fromMillisecondsSinceEpoch(
    (today + 1) * Duration.millisecondsPerDay,
    isUtc: true,
  ).subtract(const Duration(hours: 7));
  final timer = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onCancel(timer.cancel);
  ref.onResume(
    () => scheduleMicrotask(() {
      if (ref.mounted) ref.invalidateSelf();
    }),
  );
  ref.onDispose(timer.cancel);
  return today;
});

final rewardsControllerProvider =
    NotifierProvider<RewardsController, RewardsState>(RewardsController.new);

class RewardsController extends Notifier<RewardsState> {
  @override
  RewardsState build() => const {};

  void restore(RewardsState saved) => state = saved;
  void removeChild(Object child) => state = {...state}..remove(child);

  void equip(Object child, String? item) {
    final rewards = state[child]?.rewards;
    if (rewards == null || (item != null && !rewards.owned.contains(item))) {
      return;
    }
    state = {...state, child: (rewards: rewards, equipped: item)};
  }

  Future<void> buy(Object child, Purchase purchase) async {
    final family = ref.read(familyAccessProvider);
    final current = childRewards(
      state[child]?.rewards ?? const Rewards(),
      ref.read(quizResultsControllerProvider).forChild(child),
      preview: family == null,
    );
    if (current.owned.contains(purchase.item)) return;
    if (current.balance < purchase.price ||
        current.prices[purchase.item] != purchase.price) {
      throw FamilyError.conflict;
    }
    if (family == null) {
      update(child, Rewards(owned: {...current.owned, purchase.item}));
      return;
    }
    if (ref.read(downloadsProvider).offline) throw FamilyError.offline;
    try {
      final result = await family.repository.rewards(
        child as String,
        purchase: purchase,
      );
      if (!ref.mounted || !state.containsKey(child)) return;
      update(child, result);
    } on FamilyError catch (error) {
      if (error == FamilyError.expired && ref.mounted) {
        await family.leave(FamilyExit.expired);
      }
      rethrow;
    }
  }

  void update(Object child, Rewards rewards) {
    // An earlier read may arrive after a purchase. Ownership is permanent.
    if (!rewards.owned.containsAll(
      state[child]?.rewards.owned ?? const <String>{},
    )) {
      return;
    }
    final item = state[child]?.equipped;
    state = {
      ...state,
      child: (
        rewards: rewards,
        equipped: rewards.owned.contains(item) ? item : null,
      ),
    };
  }
}

final rewardSyncProvider = FutureProvider.autoDispose.family<void, Object>((
  ref,
  child,
) async {
  final family = ref.watch(familyAccessProvider);
  if (family == null) return;
  if (ref.watch(downloadsProvider.select((s) => s.offline))) {
    throw FamilyError.offline;
  }
  final link = ref.keepAlive();
  try {
    final rewards = await family.repository.rewards(child as String);
    if (ref.mounted) {
      ref.read(rewardsControllerProvider.notifier).update(child, rewards);
    }
  } on FamilyError catch (error) {
    if (error == FamilyError.expired && ref.mounted) {
      await family.leave(FamilyExit.expired);
    }
    rethrow;
  } finally {
    link.close();
  }
}, retry: (_, _) => null);

final rewardsProvider = Provider.autoDispose.family<Rewards, Object>((
  ref,
  child,
) {
  final saved =
      ref.watch(rewardsControllerProvider)[child]?.rewards ?? const Rewards();
  final preview = ref.watch(familyAccessProvider) == null;
  return childRewards(
    saved,
    ref.watch(quizResultsControllerProvider).forChild(child),
    preview: preview,
  );
});
