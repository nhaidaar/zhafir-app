// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(FamilySettingsController)
final familySettingsControllerProvider = FamilySettingsControllerProvider._();

final class FamilySettingsControllerProvider
    extends $NotifierProvider<FamilySettingsController, FamilySettingsState> {
  FamilySettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'familySettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$familySettingsControllerHash();

  @$internal
  @override
  FamilySettingsController create() => FamilySettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FamilySettingsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FamilySettingsState>(value),
    );
  }
}

String _$familySettingsControllerHash() =>
    r'123c6448f6313f979157326cbf32f987895f9a48';

abstract class _$FamilySettingsController
    extends $Notifier<FamilySettingsState> {
  FamilySettingsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FamilySettingsState, FamilySettingsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FamilySettingsState, FamilySettingsState>,
              FamilySettingsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
