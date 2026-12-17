import '../domain/rewards.dart';

Rewards readRewards(Map<String, dynamic> data) {
  if (data
      case {
        'balance': final int balance,
        'days': final List days,
        'prices': final Map<String, dynamic> prices,
        'owned': final List owned,
      }
      when balance >= 0 &&
          days.every((day) => day is int && day >= 0) &&
          prices.isNotEmpty &&
          prices.values.every((price) => price is int && price >= 0) &&
          owned.every((item) => item is String && prices.containsKey(item))) {
    return Rewards(
      balance: balance,
      days: days.cast<int>().toSet(),
      prices: Map<String, int>.from(prices),
      owned: owned.cast<String>().toSet(),
    );
  }
  throw const FormatException('Invalid rewards');
}
