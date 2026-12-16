// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profiles_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProfilesController)
final profilesControllerProvider = ProfilesControllerProvider._();

final class ProfilesControllerProvider
    extends $NotifierProvider<ProfilesController, ProfilesState> {
  ProfilesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profilesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profilesControllerHash();

  @$internal
  @override
  ProfilesController create() => ProfilesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfilesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfilesState>(value),
    );
  }
}

String _$profilesControllerHash() =>
    r'14a5b9eaf35f5a925a7b418edcd2aa31d0e0118a';

abstract class _$ProfilesController extends $Notifier<ProfilesState> {
  ProfilesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProfilesState, ProfilesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProfilesState, ProfilesState>,
              ProfilesState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
