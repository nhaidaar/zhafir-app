import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/study_path.dart';

typedef Purchase = ({String item, int price});

class Rewards {
  const Rewards({
    this.balance = 0,
    this.days = const {},
    this.prices = const {'bow': 10, 'hat': 20, 'crown': 30},
    this.owned = const {},
  });

  final int balance;
  final Set<int> days;
  final Map<String, int> prices;
  final Set<String> owned;
}

({int current, int best}) streak(Iterable<int> days, int today) {
  final ordered = days.where((day) => day <= today).toSet().toList()..sort();
  int? last;
  var current = 0, best = 0;
  for (final day in ordered) {
    current = last == day - 1 ? current + 1 : 1;
    if (current > best) best = current;
    last = day;
  }
  if (last != null && last < today - 1) current = 0;
  return (current: current, best: best);
}

Rewards childRewards(
  Rewards saved,
  QuizHistory history, {
  required bool preview,
}) {
  final days = {...saved.days};
  final credits = <LevelKey, int>{};
  for (final entry in history) {
    if (entry.localOnly) continue;
    if (preview) {
      credits.putIfAbsent(
        entry.key,
        () => entry.path.levels[entry.level - 1].coins,
      );
    }
    if (preview || entry.pendingId != null) {
      if (entry.completedDay case final day?) days.add(day);
    }
  }
  final balance = preview
      ? credits.values.fold<int>(0, (sum, amount) => sum + amount) -
            saved.owned.fold<int>(0, (sum, item) => sum + saved.prices[item]!)
      : saved.balance;
  return Rewards(
    balance: balance,
    days: days,
    owned: saved.owned,
    prices: saved.prices,
  );
}
