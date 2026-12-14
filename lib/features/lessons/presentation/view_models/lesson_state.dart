class LessonState {
  const LessonState({
    this.example = false,
    this.practice = false,
    this.counted = const {},
    this.choosing = false,
    this.retry = false,
    this.success = false,
  });

  final bool example;
  final bool practice;
  final Set<int> counted;
  final bool choosing;
  final bool retry;
  final bool success;
}
