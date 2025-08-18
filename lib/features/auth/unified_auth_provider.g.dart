// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unified_auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$authProviderHash() => r'bd25036e75a61e8f6e3945e3a4d4a561a33d0884';

/// See also [authProvider].
@ProviderFor(authProvider)
final authProviderProvider =
    AutoDisposeProvider<AsyncValue<app_user.User?>>.internal(
      authProvider,
      name: r'authProviderProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$authProviderHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AuthProviderRef = AutoDisposeProviderRef<AsyncValue<app_user.User?>>;
String _$unifiedAuthNotifierHash() =>
    r'004a67680925b4f18c6acfc09764a5b3655b7dec';

/// See also [UnifiedAuthNotifier].
@ProviderFor(UnifiedAuthNotifier)
final unifiedAuthNotifierProvider =
    AutoDisposeNotifierProvider<
      UnifiedAuthNotifier,
      AsyncValue<app_user.User?>
    >.internal(
      UnifiedAuthNotifier.new,
      name: r'unifiedAuthNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$unifiedAuthNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$UnifiedAuthNotifier = AutoDisposeNotifier<AsyncValue<app_user.User?>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
