// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(QuizController)
final quizControllerProvider = QuizControllerFamily._();

final class QuizControllerProvider
    extends $NotifierProvider<QuizController, QuizState?> {
  QuizControllerProvider._({
    required QuizControllerFamily super.from,
    required LevelKey super.argument,
  }) : super(
         retry: null,
         name: r'quizControllerProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$quizControllerHash();

  @override
  String toString() {
    return r'quizControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  QuizController create() => QuizController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuizState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuizState?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is QuizControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$quizControllerHash() => r'ec1d5ddeb0e60cc76b9d19c45de549b63fff86d1';

final class QuizControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          QuizController,
          QuizState?,
          QuizState?,
          QuizState?,
          LevelKey
        > {
  QuizControllerFamily._()
    : super(
        retry: null,
        name: r'quizControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  QuizControllerProvider call(LevelKey key) =>
      QuizControllerProvider._(argument: key, from: this);

  @override
  String toString() => r'quizControllerProvider';
}

abstract class _$QuizController extends $Notifier<QuizState?> {
  late final _$args = ref.$arg as LevelKey;
  LevelKey get key => _$args;

  QuizState? build(LevelKey key);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<QuizState?, QuizState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<QuizState?, QuizState?>,
              QuizState?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
