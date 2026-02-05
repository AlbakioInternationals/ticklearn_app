import 'package:ticklearn_app/features/user/quiz_result/data/quiz_result_local_data_source.dart';

class QuizResultRepository {
  QuizResultRepository({
    required QuizResultLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  final QuizResultLocalDataSource _localDataSource;

  Future<void> saveResult(String quizId, Map<String, dynamic> result) async {
    await _localDataSource.saveQuizResult(quizId, result);
  }

  Map<String, dynamic>? getResult(String quizId) {
    return _localDataSource.getQuizResult(quizId);
  }

  List<Map<String, dynamic>> getAllResults() {
    return _localDataSource.getAllQuizResults();
  }
}
