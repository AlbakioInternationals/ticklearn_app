import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/connectivity/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(() => service.dispose());
  return service;
});

final connectivityProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.connectionStream;
});

// Synchronous provider for accessing connectivity status in repositories
// Defaults to true if stream is not ready yet to prevent blocking initialization
final isOnlineProvider = Provider<bool>((ref) {
  final asyncValue = ref.watch(connectivityProvider);
  return asyncValue.value ?? true;
});
