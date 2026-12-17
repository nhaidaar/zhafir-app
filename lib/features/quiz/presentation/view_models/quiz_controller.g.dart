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

String _$quizControllerHash() => r'29f9b2a6e89c933a0d9a9cc23db7896da4e06a61';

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

@ProviderFor(QuizResultsController)
final quizResultsControllerProvider = QuizResultsControllerProvider._();

final class QuizResultsControllerProvider
    extends $NotifierProvider<QuizResultsController, QuizHistory> {
  QuizResultsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quizResultsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quizResultsControllerHash();

  @$internal
  @override
  QuizResultsController create() => QuizResultsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuizHistory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuizHistory>(value),
    );
  }
}

String _$quizResultsControllerHash() =>
    r'0dbc727e695d9126a3a521a4812242e5232b3d96';

abstract class _$QuizResultsController extends $Notifier<QuizHistory> {
  QuizHistory build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<QuizHistory, QuizHistory>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<QuizHistory, QuizHistory>,
              QuizHistory,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
