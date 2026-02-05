import 'package:ticklearn_app/features/user/own_quiz/data/own_quiz_local_data_source.dart';

class OwnQuizRepository {
  OwnQuizRepository({
    required OwnQuizLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  final OwnQuizLocalDataSource _localDataSource;

  // For own_quiz, data comes from home controller and chapters provider
  // This repository is mainly for caching custom quiz configurations
  Future<void> saveQuizConfig(Map<String, dynamic> config) async {
    // Can be extended to save user's custom quiz preferences
  }
}
