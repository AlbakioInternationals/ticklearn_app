# <p align="center"> ticklearn_app </p>

## <p align="center"> How the whole app thinks and moves data </p>
### <p align="center"> App Startup Flow (from power ON to showing first screen) </p>
1. App entry
    - File: lib/main.dart
    - Flow:
        ```text
        main.dart
        1) WidgetsFlutterBinding.ensureInitialized()
        2) await AppConfig.init()
        3) runApp(ProviderScope(child: MyApp()))
        ```
2. MyApp → ScreenUtil → App
    - File: lib/main.dart
        ```dart
        MyApp.build()
        ↓
        ScreenUtilInit( child: App() )
        ↓
        App()
        ```
3. App → MaterialApp.router
    - File: lib/app/app.dart
        ```dart
        App (ConsumerWidget)
        ↓ watches
        appRouterProvider  (from lib/app/router/app_router.dart)
        ↓
        builds MaterialApp.router(
            title: AppConfig.instance.appName,
            theme: lightTheme,
            routerConfig: router
        )
        ```
    - App is using **GoRouter** and starts from `initialLocation: '/splash',`
4. Config loaded once
    - File: `lib/config/app_config.dart`
    - Used in:
        - main.dart → `AppConfig.init()`
        - app.dart → `AppConfig.instance.appName`
        - auth_provider.dart (via Dio) → `AppConfig.instance.baseUrl`

## <p align="center"> Splash Screen Logic (Auto-login, Roles, Offline) </p>

### File: `lib/features/authentication/splash/presentation/splash_screen.dart`
- The Splash Screen is the **brain at startup**.  
- It decides:
    - Should this user go to **Login**?
    - Or to **User Home**?
    - Or to **Admin Home**?
    - What if internet is **OFF**?
    - What if backend **changed roles**?
--- 
1. When Splash runs
    - Called automatically when the app starts because:
    - Inside SplashScreen:
        ```dart
        @override
        void initState() {
        super.initState();
        _handleStartup();
        }
        ```
    - So `_handleStartup()` runs every time app opens.
2. Full startup flow (step-by-step)
    ```txt
    SplashScreen.initState()
            ↓
    _handleStartup()
            ↓
    read saved AuthUser from TokenStorage
            ↓
    NO user saved?      → go to /login
    YES user saved?     → try to refresh from server
    ```
3. `_handleStartup()` detailed logic
    ```dart
    Future<void> _handleStartup() async {
    final authService  = ref.read(authServiceProvider); // --------------(A-100)
    final authNotifier = ref.read(authProvider.notifier); // --------------(A-101)

    // 1) Load saved user snapshot from secure storage
    final AuthUser? storedUser = await authService.getSavedAuthUser(); // --------------(A-102)

    if (!mounted) return;

    // 2) If no previous session → go to /login
    if (storedUser == null) {
        context.go('/login');
        return;
    }

    try {
        // 3) Ask server for fresh user info (roles, etc.)
        final refreshedUser =
            await authService.refreshUserFromServer(storedUser); // --------------(A-103)

        // 4) Compare roles between local and server
        final localRolesSorted  = List<String>.from(storedUser.roles)..sort();
        final serverRolesSorted = List<String>.from(refreshedUser.roles)..sort();
        final bool rolesChanged =
            !listEquals(localRolesSorted, serverRolesSorted);

        if (rolesChanged) {
        // Backend changed roles (User ⇄ Admin)
        // → clear session and force re-login
        await authNotifier.logout();
        if (!mounted) return;
        context.go('/login');
        return;
        }

        // 5) Roles are the same → accept refreshed user and continue
        authNotifier.setUser(refreshedUser);

        if (!mounted) return;
        _goToHomeForRoles(refreshedUser.roles);
    } on AppException catch (e) {
        // 6) OFFLINE MODE (NetworkError / Timeout)
        if (e is NetworkException || e is TimeoutAppException) {
        // Trust last saved session. DO NOT logout.
        authNotifier.setUser(storedUser);

        if (!mounted) return;
        _goToHomeForRoles(storedUser.roles);
        return;
        }

        // 7) Other auth-related error (Unauthorized, etc.)
        await authNotifier.logout();
        if (!mounted) return;
        context.go('/login');
    } catch (_) {
        // 8) Any unexpected error → safe fallback
        await authNotifier.logout();
        if (!mounted) return;
        context.go('/login');
    }
    }
    ```
    1. ------------------------ (A-100) ------------------------
        ```dart
        // Provides a single AuthService instance that uses Dio + TokenStorage.
        final authServiceProvider = Provider<AuthService>((ref) {
        final dio = ref.read(dioProvider); ------------------------ (A-104)
        final storage = ref.read(tokenStorageProvider); ------------------------ (A-105)
        return AuthService(dio: dio, tokenStorage: storage); ------------------------ (A-106)
        });
        ```
        1. ------------------------ (A-104) ------------------------
            - Global Dio instance configured with base URL + auth headers. 
        2. ------------------------ (A-105) ------------------------
            - `tokenStorageProvider` fetch and store the authuser & session
        3. ------------------------ (A-106) ------------------------
            - Handles all authentication API calls (login, logout)
            - `AuthService(dio: dio, tokenStorage: storage)`
    2. ------------------------ (A-101) ------------------------
        - Main auth provider: widgets watch this to react to login/logout.
            ```dart
            final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
            final service = ref.read(authServiceProvider);
            return AuthNotifier(service);
            });
            ```
    3. ------------------------ (A-102) ------------------------
        - Used for auto-login on app start
        - using authService (A-100) to invoke
            ```dart
            Future<AuthUser?> getSavedAuthUser() {
                return _tokenStorage.readAuthUser();
            }
            ```
    4. ------------------------ (A-103) ------------------------
        - using authService (A-100) to invoke
        - Fetch fresh user details from server, especially roles.
        - Return the updated `AuthUser`
            ```dart
            Future<AuthUser> refreshUserFromServer(AuthUser localUser) async {
                try {
                final response = await _dio.get(Endpoints.details(localUser.email));
                final data = response.data as Map<String, dynamic>;

                final rolesJson = data['roles'] as List<dynamic>?;

                final refreshedRoles = rolesJson != null
                    ? rolesJson.map((e) => e.toString()).toList()
                    : localUser.roles;

                return AuthUser(
                    email: localUser.email,
                    username: localUser.username,
                    roles: refreshedRoles,
                    sessionToken: localUser.sessionToken,
                );
                } on DioException catch (e) {
                throw mapDioError(e);
                } catch (_) {
                throw const UnknownAppException(
                    'Failed to refresh user info. Please try again.',
                );
                }
            }
            ```
4. How `_goToHomeForRoles` decides screen
    - So final behavior:
        - Admin roles → /a/home
        - User roles → /u/home
        - No known role → /login
5. Summary in simple words
    - App opens → /splash
    - Splash checks local storage:
        - No saved user → go to Login
        - Saved user exists → try to refresh roles from server
    - If roles changed on backend → logout + Login
    - If offline / timeout → use last saved user, go to home (User/Admin)
    - If something weird → logout for safety and go to Login
### File: `lib/app/router/router_refresh_notifier.dart`
#### Add RouterRefreshNotifier (the GoRouter `trigger`)
- When authProvider changes (login/logout/setUser), GoRouter must re-run redirect automatically.
    - This is done by refreshListenable.
        ```dart
        Provider created (authProvider)
                ↓
        RouterRefreshNotifier constructed
                ↓
        Listener attached to authProvider
                ↓
        notifier returned to GoRouter
                ↓
        App runs normally
                ↓
        (auth changes → notifyListeners → redirect works)
                ↓
        Provider destroyed (later)
                ↓
        ref.onDispose triggers
                ↓
        notifier.dispose() called
                ↓
        listener closed safely
        ```
## <p align="center"> Auth & API Flow (Login) with full chain </p>
```dart
1) authentication/login/login_screen.dart (UI)
            ↓
2) core/auth/auth_provider.dart 
            ↓
3) core/auth/auth_service.dart (AuthService.login)
            ↓
4) core/network/endpoints.dart (Endpoints.login)
            ↓
5) Dio.post(...) → Backend API
            ↓
6) models/auth_user.dart (AuthUser.fromJson)
            ↓
7) core/auth/token_storage.dart (TokenStorage.saveSessionToken)
            ↓
8) core/auth/auth_provider.dart (AuthState updated: user, roles, loading=false)
```
1. calls AuthNotifier
    1. User taps Login button
        - File (future): lib/authentication/login/presentation/login_screen.dart
        - In build():
            ```dart
            final authState = ref.watch(authProvider);          // --------------(100)
            final authNotifier = ref.read(authProvider.notifier);

            ElevatedButton(
            onPressed: authState.isLoading
                ? null
                : () {
                    authNotifier.login(
                        _emailController.text,
                        _passwordController.text,
                    );
                    },
            ...
            );
            ```
            SO, 
            ```dart
            LoginScreen (UI)
            ↓
            ref.read(authProvider.notifier).login(email, password)
            ```
2. auth/auth_provider.dart 
    1. -------------- (100) --------------------------------
        ```dart
        final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
        final service = ref.read(authServiceProvider);   //------------------(103)
        return AuthNotifier(service);                    // ------------------(104)
        });
        ```
        1. ------------------ (103) ------------------
            ```dart
            final authServiceProvider = Provider<AuthService>((ref) {
            final dio = ref.read(dioProvider);  // ------------------(105)
            final storage = ref.read(tokenStorageProvider); // ------------------(106)
            return AuthService(dio: dio, tokenStorage: storage); // ------------------(107)
            });
            ```
            1. ------------------ (105) -------------------
                ```dart
                final dioProvider = Provider<Dio>((ref) {
                final dio = Dio(
                    BaseOptions(
                    baseUrl: AppConfig.instance.baseUrl,
                    connectTimeout: const Duration(seconds: 10),
                    receiveTimeout: const Duration(seconds: 10),
                    ),
                );
                // TODO: later add interceptors here (logging, auth header, etc.)
                return dio;
                });
                ```
            2. ------------------ (106) -----------------------
                ```dart
                final tokenStorageProvider = Provider<TokenStorage>((ref) {
                return TokenStorage();    // ------------------(108)
                });
                ```
                1. ------------------ (108) ----------------------
                    - `core/auth/token_storage.dart`
                    - Save token after login
                    - Read token for auto-login or API calls
                    - Clear token on logout
            3. ------------------ (107) ------------------------
                - `core/auth/auth_service.dart`
                - Handles all authentication API calls (login, logout)
                - uses `endpoints.dart`
                - uses model `models/auth_user.dart`
                    ```dart
                    AuthService.login()
                    1) Calls Dio.post(Endpoints.login, {email, password})
                    2) Gets JSON response from backend
                    3) Converts JSON → AuthUser.fromJson(...)
                    4) Saves user.sessionToken using TokenStorage
                    5) Returns AuthUser to AuthNotifier
                    ```
        2. -------------------- (104) --------------------
            - Received the the AuthService as argument
                ```dart
                class AuthNotifier extends StateNotifier<AuthState> {
                final AuthService _authService;

                AuthNotifier(this._authService) 
                        : super(AuthState.initial()); //------------------ (109)

                // Called when presses "Login" button.
                Future<AuthUser> login({
                    required String email,
                    required String password,
                }) async {
                    try {
                    final response = await _dio.post(
                        Endpoints.login,
                        data: {'email': email, 'password': password},
                    );

                    final data = response.data as Map<String, dynamic>;
                    final user = AuthUser.fromJson(data);
                    // full user snapshot
                    await _tokenStorage.saveAuthUser(user);
                    return user;
                    } on DioException catch (e) {
                    // Convert DioException -> AppException
                    throw mapDioError(e);
                    } catch (_) {
                    throw const UnknownAppException(
                        'Unexpected error during login. Please try again.',
                    );
                    }
                }

                Future<void> logout() async {
                    state = state.copyWith(isLoading: true, errorMessage: null);

                    await _authService.logout();

                    // Clear user from memory
                    state = AuthState.initial();
                }
                }
                ```
                1. ------------------ (109) ----------------------
                    - Check the user (or Null) and it's Role 
                    - Set the `isLoading`, `user`, `errorMessage`
                
---
## <p align="center">App has multiple `zones`</p>    
1. Zone A — `Public (no shell)`
    - `/splash`
    - `/login`
    - `/signup`, etc.
2. Zone B — `Onboarding (still no shell)`
    - `/edit-profile`
    - `/select-class`
3. Zone C — `Main App (shell)`
    - **User:**
        - `/u/home`
        - `/u/profile`
        - `/u/settings`, etc.
    - **admin:**
        - `/a/home`
        - `/a/users`
        - `/a/progress`, etc.

---

## <p align="center">APP workflow (mapped to routes)</p>

**On app open (Splash):**
1. Check: do we have a saved session?
    - No → go Login
    - Yes → continue
2. Call backend: “Is profile complete?”
    - If complete → go “select class 9th/10th” → then go dashboard
    - If incomplete → go Edit Profile
3. On Edit Profile:
    - If save success → backend sets profileComplete=true → go select class
    - If user presses skip/cross → go select class, but don’t mark complete
    - Next app open → if backend still says incomplete → show EditProfile again