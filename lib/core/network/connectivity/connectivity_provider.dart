import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'connectivity_service.dart';

// Service provider
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

// Live online/offline stream provider
final isOnlineProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onStatusChange;
});

// one-shot online check (useful in controllers)
final isOnlineOnceProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(connectivityServiceProvider);
  return service.isOnline();
});
