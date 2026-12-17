import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/progress/domain/rewards.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';

void main() {
  test('offline days cross midnight in WIB, tolerate late sync and keep the best after a gap', () {
    final before = quizDay(DateTime.utc(2026, 1, 31, 16, 59));
    final after = quizDay(DateTime.utc(2026, 1, 31, 17));
    expect(after, before + 1);
    final days = [after, before, after, after + 8];
    expect(streak(days, after), (current: 2, best: 2));
    expect(streak(days, after + 1), (current: 2, best: 2));
    expect(streak(days, after + 2), (current: 0, best: 2));
    expect(streak([...days, after + 3], after + 3), (current: 1, best: 2));
    expect(streak([], after), (current: 0, best: 0));
  });
}
