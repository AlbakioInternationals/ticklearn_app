import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticklearn_app/core/auth/auth_provider.dart';
import 'package:ticklearn_app/features/user/quiz/data/chapters_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/topics_remote_data_source.dart';
import 'package:ticklearn_app/features/user/quiz/data/questions_remote_data_source.dart';

// Chapters Data Source Provider
final chaptersDataSourceProvider = Provider<ChaptersRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return ChaptersRemoteDataSource(dio);
});

// Topics Data Source Provider
final topicsDataSourceProvider = Provider<TopicsRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return TopicsRemoteDataSource(dio);
});

// Questions Data Source Provider
final questionsDataSourceProvider = Provider<QuestionsRemoteDataSource>((ref) {
  final dio = ref.read(dioProvider);
  return QuestionsRemoteDataSource(dio);
});
