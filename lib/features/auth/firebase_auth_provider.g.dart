// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_auth_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$authProviderHash() => r'218d51735d75906b8afbacf46b237be0e1814647';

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
String _$firebaseAuthNotifierHash() =>
    r'f621eb453048ed7edfe94dfcecdee7932715b040';

/// See also [FirebaseAuthNotifier].
@ProviderFor(FirebaseAuthNotifier)
final firebaseAuthNotifierProvider =
    AutoDisposeNotifierProvider<
      FirebaseAuthNotifier,
      AsyncValue<app_user.User?>
    >.internal(
      FirebaseAuthNotifier.new,
      name: r'firebaseAuthNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$firebaseAuthNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FirebaseAuthNotifier =
    AutoDisposeNotifier<AsyncValue<app_user.User?>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
