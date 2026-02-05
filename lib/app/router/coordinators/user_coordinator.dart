import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ticklearn_app/services/local_db_service.dart';

class UserNavCoordinator {
  const UserNavCoordinator();

  int? _selectedClassId() => LocalDbService.getSelectedClassId();

  // if classId missing, force user to SelectClass
  void _goRequireClass(
    BuildContext context, {
    required String Function(int classId) pathBuilder,
  }) {
    final classId = _selectedClassId();
    if (classId == null) {
      context.go('/u/selectClass');
      return;
    }
    context.go(pathBuilder(classId));
  }

  // ---------------- pop ----------------
  void pop(BuildContext context) => context.pop();

  // ---------------- Tabs ----------------
  void goHome(BuildContext context) {
    _goRequireClass(context, pathBuilder: (id) => '/u/home/$id');
  }

  void goNotification(BuildContext context) {
    _goRequireClass(
      context,
      pathBuilder: (id) => '/u/notification', // later: '/u/notification/$id'
    );
  }

  void goOwnQuiz(BuildContext context) {
    _goRequireClass(
      context,
      pathBuilder: (id) => '/u/ownQuiz', // later: '/u/ownQuiz/$id'
    );
  }

  void goProfile(BuildContext context) => context.go('/u/profile');

  // ---------------- Drawer ----------------

  void goSummary(BuildContext context) => context.go('/u/summary');
  void pushSummary(BuildContext context) => context.push('/u/summary');

  void goSaved(BuildContext context) => context.go('/u/saved');
  void pushSaved(BuildContext context) => context.push('/u/saved');

  void goAlarms(BuildContext context) => context.go('/u/alarms');
  void pushAlarms(BuildContext context) => context.push('/u/alarms');

  void goChangePassword(BuildContext context) => context.go('/u/chgPassword');
  void pushChangePassword(BuildContext context) =>
      context.push('/u/chgPassword');

  // ---------------- Quiz Navigation ----------------
  void pushOwnQuiz(BuildContext context) => context.push('/u/ownQuiz');

  void pushQuickTest(BuildContext context) => context.push('/u/quickTest');

  void pushTopicSelect(BuildContext context, {
    required List<int> chapterIds,
    required String subjectName,
    required Color subjectColor,
    required int subjectId,
  }) {
    context.push(
      '/u/topicSelect',
      extra: {
        'chapterIds': chapterIds,
        'subjectName': subjectName,
        'subjectColor': subjectColor,
        'subjectId': subjectId,
      },
    );
  }

  void pushMcqViewer(BuildContext context, {
    required List<int> topicIds,
    required String subject,
    required int subjectId,
    required int mcqs,
    required int shortQs,
    required int longQs,
    required bool auto,
    required String time,
  }) {
    context.push(
      '/u/mcqViewer',
      extra: {
        'topicIds': topicIds,
        'subject': subject,
        'subjectId': subjectId,
        'mcqs': mcqs,
        'shortQs': shortQs,
        'longQs': longQs,
        'auto': auto,
        'time': time,
      },
    );
  }

  void pushQuizResult(BuildContext context, {
    required List answers,
    required int score,
    required int totalQuestions,
    required String timeTaken,
    required String subjectName,
  }) {
    context.push(
      '/u/quizResult',
      extra: {
        'answers': answers,
        'score': score,
        'totalQuestions': totalQuestions,
        'timeTaken': timeTaken,
        'subjectName': subjectName,
      },
    );
  }
}
