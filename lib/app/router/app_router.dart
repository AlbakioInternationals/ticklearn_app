import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ticklearn_app/app/router/guards/auth_guard.dart';
import 'package:ticklearn_app/app/router/router_refresh_notifier.dart';
import 'package:ticklearn_app/app/router/shells/user_shell.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';

// authentication
import 'package:ticklearn_app/features/authentication/splash/presentation/splash_screen.dart';
import 'package:ticklearn_app/features/authentication/Login/presentation/login_screen.dart';
import 'package:ticklearn_app/features/authentication/signup/presentation/singn_up_screen.dart';
import 'package:ticklearn_app/features/authentication/forgot/presentation/forgot_screen.dart';
// user_onboarding
import 'package:ticklearn_app/features/user/user_onboarding/edit_profile/presentation/edit_profile_screen.dart';
// user
import 'package:ticklearn_app/features/user/select_class/presentation/select_class.dart';
import 'package:ticklearn_app/features/user/home/presentation/home_screen.dart';
import 'package:ticklearn_app/features/user/notification/presentation/notification_screen.dart';
import 'package:ticklearn_app/features/user/own_quiz/presentation/own_quiz_screen.dart';
import 'package:ticklearn_app/features/user/profile/presentation/profile_screen.dart';
import 'package:ticklearn_app/features/user/summary/presentation/summary_screen.dart';
import 'package:ticklearn_app/features/user/change_password/presentation/change_password_screen.dart';
import 'package:ticklearn_app/features/user/saved/presentation/saved_screen.dart';
import 'package:ticklearn_app/features/user/alarms/presentation/alarms_screen.dart';
import 'package:ticklearn_app/features/user/subjects/presentation/subject_screen.dart';
// quiz screens
import 'package:ticklearn_app/features/user/topic_select/presentation/topic_select_screen.dart';
import 'package:ticklearn_app/features/user/mcq_viewer/presentation/mcq_viewer_screen.dart';
import 'package:ticklearn_app/features/user/quiz_result/presentation/quiz_result_screen.dart';
import 'package:ticklearn_app/features/user/quick_test/presentation/quick_test_screen.dart';
import 'package:ticklearn_app/features/user/chapters/presentation/chapters_screen.dart';
import 'package:ticklearn_app/features/user/video_player/presentation/video_player_screen.dart';
// admin
import 'package:ticklearn_app/features/admin/home/presentation/home_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  bool debug = false;
  assert(debug = true); // true only in debug mode
  debugPrint('GoRouter provider created');

  final refreshNotifier = ref.watch(routerRefreshNotifierProvider);
  return GoRouter(
    debugLogDiagnostics: debug,
    initialLocation: '/splash',
    // router refreshes whenever authProvider changes
    refreshListenable: refreshNotifier,

    redirect: (context, state) {
      final authState = ref.read(authProvider);
      return authGuard(authState: authState, state: state);
    },

    routes: [
      // Authentication
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SingnUpScreen()),
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/forgot', builder: (_, __) => ForgotScreen()),

      // user_onboarding
      GoRoute(
        path: '/u/editProfile',
        builder: (_, __) => const EditProfileScreen(),
      ),
      //Select-class
      GoRoute(
        path: '/u/selectClass',
        builder: (_, __) => const SelectClassScreen(),
      ),

      // ---------------- USER SHELL  ----------------
      ShellRoute(
        builder: (context, state, child) {
          return UserShell(
            matchedLocation: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/u/home/:classId',

            builder: (context, state) {
              final classIdStr = state.pathParameters['classId'];
              final classId = int.tryParse(classIdStr ?? '');

              // if URL is broken, send to select class
              if (classId == null) return const SelectClassScreen();

              return UserHomeScreen(classId: classId);
            },
          ),

          GoRoute(
            path: '/u/notification',
            builder: (_, __) => const NotificationScreen(),
          ),
          GoRoute(
            path: '/u/ownQuiz',
            builder: (_, __) => const OwnQuizScreen(),
          ),
          GoRoute(
            path: '/u/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),

      GoRoute(path: '/u/summary', builder: (_, __) => const SummaryScreen()),
      GoRoute(path: '/u/alarms', builder: (_, __) => const AlarmsScreen()),
      GoRoute(
        path: '/u/chgPassword',
        builder: (_, __) => const ChangePasswordScreen(),
      ),
      GoRoute(path: '/u/saved', builder: (_, __) => const SavedScreen()),
      GoRoute(path: '/u/subject', builder: (_, __) => const SubjectScreen()),

      // Quiz Routes
      GoRoute(
        path: '/u/topicSelect',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return TopicSelectScreen(
            chapterIds: extra['chapterIds'] as List<int>,
            subjectName: extra['subjectName'] as String,
            subjectColor: extra['subjectColor'] as Color,
            subjectId: extra['subjectId'] as int,
          );
        },
      ),

      GoRoute(
        path: '/u/mcqViewer',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return MCQViewerScreen(
            topicIds: extra['topicIds'] as List<int>,
            subject: extra['subject'] as String,
            subjectId: extra['subjectId'] as int,
            mcqs: extra['mcqs'] as int,
            shortQs: extra['shortQs'] as int,
            longQs: extra['longQs'] as int,
            auto: extra['auto'] as bool,
            time: extra['time'] as String,
          );
        },
      ),

      GoRoute(
        path: '/u/quizResult',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return QuizResultScreen(
            answers: extra['answers'] as List,
            score: extra['score'] as int,
            totalQuestions: extra['totalQuestions'] as int,
            timeTaken: extra['timeTaken'] as String,
            subjectName: extra['subjectName'] as String,
          );
        },
      ),

      GoRoute(
        path: '/u/quickTest',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return QuickTestScreen(
            topicId: extra?['topicId'] as int?,
            topicName: extra?['topicName'] as String?,
            selectedTopics: extra?['selectedTopics'] as List<int>?,
          );
        },
      ),

      GoRoute(
        path: '/u/chapters',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return ChaptersScreen(
            subjectId: extra['subjectId'] as int,
            subjectName: extra['subjectName'] as String,
            logoUrl: extra['logoUrl'] as String?,
            subjectColor: extra['subjectColor'] as Color?,
          );
        },
      ),

      GoRoute(
        path: '/u/videoPlayer',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return VideoPlayerScreen(
            chapterId: extra['chapterId'] as int,
            chapterName: extra['chapterName'] as String,
            videoUrl: extra['videoUrl'] as String?,
          );
        },
      ),

      // Admin Home
      GoRoute(path: '/a/home', builder: (_, __) => const AdminHomeScreen()),
    ],
  );
});
