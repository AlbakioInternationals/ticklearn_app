// redirect() only runs when GoRouter thinks something changed
// GoRouter does not know Riverpod state changed
// So we need to tell GoRouter:
//    Hey, auth state changed — re-evaluate redirects now.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';

//-------------------------------------------------------------
// Provider for RouterRefreshNotifier
final routerRefreshNotifierProvider = Provider<RouterRefreshNotifier>((ref) {
  final notifier = RouterRefreshNotifier(ref);
  // It means:
  // Hey Riverpod, when YOU decide to destroy this provider, then call notifier.dispose().
  // This is just registering a cleanup callback.
  ref.onDispose(notifier.dispose);
  return notifier;
});

//-------------------------------------------------------------
// This class is a bridge between:
//    - Riverpod (authProvider)
//    - GoRouter (refreshListenable)
//      Riverpod state change
//          ↓
//      ChangeNotifier event
//          ↓
//      GoRouter refresh
// Notifies GoRouter whenever auth state changes.
// This makes redirect() re-run instantly after login/logout/setUser.
//-------------------------------------------------
// ChangeNotifier is a Flutter primitive
// GoRouter understands ChangeNotifier
// Riverpod providers are not ChangeNotifiers
// So we convert Riverpod → ChangeNotifier
//-------------------------------------------------
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    // Allows listening to other providers
    _sub = ref.listen<AuthState>(
      // Whenever authProvider changes, run this callback.
      authProvider,
      (_, __) =>
          notifyListeners(), // I don’t care what changed just notify GoRouter
    );
  }

  // Keeps the Riverpod listener alive
  // Ensures auth changes keep notifying router
  late final ProviderSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
