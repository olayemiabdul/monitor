// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'msal_auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$msalAuthProviderHash() => r'50e89d0234226a94928cb57c325c30ac5b918910';

/// See also [msalAuthProvider].
@ProviderFor(msalAuthProvider)
final msalAuthProviderProvider =
    AutoDisposeProvider<AsyncValue<app_user.User?>>.internal(
      msalAuthProvider,
      name: r'msalAuthProviderProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$msalAuthProviderHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MsalAuthProviderRef =
    AutoDisposeProviderRef<AsyncValue<app_user.User?>>;
String _$msalAuthNotifierHash() => r'f41727606e96d6c787c009adeadda177d0c8bdd6';

/// See also [MsalAuthNotifier].
@ProviderFor(MsalAuthNotifier)
final msalAuthNotifierProvider =
    AutoDisposeNotifierProvider<
      MsalAuthNotifier,
      AsyncValue<app_user.User?>
    >.internal(
      MsalAuthNotifier.new,
      name: r'msalAuthNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$msalAuthNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$MsalAuthNotifier = AutoDisposeNotifier<AsyncValue<app_user.User?>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
