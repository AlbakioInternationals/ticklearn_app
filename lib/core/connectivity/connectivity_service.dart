import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();

  Stream<bool> get connectionStream => _connectionController.stream;
  bool _isOnline = true;

  ConnectivityService() {
    _init();
  }

  void _init() {
    _connectivity.onConnectivityChanged.listen((results) {
      _updateConnectionStatus(results);
    });

    // Check initial status
    _connectivity.checkConnectivity().then(_updateConnectionStatus);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    _isOnline = !results.contains(ConnectivityResult.none);
    _connectionController.add(_isOnline);
  }

  bool get isOnline => _isOnline;

  void dispose() {
    _connectionController.close();
  }
}
