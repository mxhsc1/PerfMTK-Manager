import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:manager/core/providers/daemon_providers.dart';
import 'package:manager/features/network/data/network_tweaks_repository.dart';

final networkTweaksRepositoryProvider = Provider<NetworkTweaksRepository>((
  ref,
) {
  return NetworkTweaksRepositoryImpl(gateway: ref.watch(daemonGatewayProvider));
});

/// Current state of the network optimisation switch (optimistic updates).
class NetworkTweaksNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.read(networkTweaksRepositoryProvider).isEnabled();

  /// Applies [enabled]; on failure the previous value is restored and the
  /// error is rethrown so the UI can tell the user.
  Future<void> setEnabled(bool enabled) async {
    final previous = state.value ?? false;
    if (previous == enabled && state.hasValue) return;
    state = AsyncData(enabled);
    try {
      await ref.read(networkTweaksRepositoryProvider).setEnabled(enabled);
    } on Exception {
      if (ref.mounted) state = AsyncData(previous);
      rethrow;
    }
  }
}

final networkTweaksProvider =
    AsyncNotifierProvider<NetworkTweaksNotifier, bool>(
      NetworkTweaksNotifier.new,
    );
