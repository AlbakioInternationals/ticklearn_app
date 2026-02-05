import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

// connectivity_plus: tells you network type (wifi/mobile/none)
// internet_connection_checker_plus: confirms real internet
class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
    InternetConnection? internetConnection,
  }) : _connectivity = connectivity ?? Connectivity(),
       _internet = internetConnection ?? InternetConnection();

  final Connectivity _connectivity;
  final InternetConnection _internet;

  // True means --> device has network AND can reach internet
  Future<bool> isOnline() async {
    final result = await _connectivity.checkConnectivity();

    // If no network, instantly offline
    // ignore: unrelated_type_equality_checks
    if (result == ConnectivityResult.none) return false;
    final hasInternet = await _internet.hasInternetAccess;
    return hasInternet;
  }

  // Stream of "online/offline" changes.
  Stream<bool> get onStatusChange async* {
    // Emit initial state
    yield await isOnline();

    // Emit whenever connectivity changes
    await for (final _ in _connectivity.onConnectivityChanged) {
      yield await isOnline();
    }
  }
}
