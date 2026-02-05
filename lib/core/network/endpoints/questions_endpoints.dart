class QuestionsEndpoints {
  // -------------- Questions API ---------------

  // 1. Get Question Counts by Topics (POST)
  // Body: { TopicIds: [1, 2, 3] }
  // Response: { mcqs: 10, shortQs: 5 }
  static const String getQuestionCounts = '/questionsapi/get-question-counts';

  // 2. Get MCQ Questions by Topics (POST)
  // Body: { TopicIds: [1, 2, 3] }
  static const String getMCQsByTopics = '/questionsapi/by-topics/type/mcq';

  // 3. Get MCQ Questions by Chapter (GET)
  static String getMCQsByChapter(int chapterId) =>
      '/questionsapi/by-chapter/$chapterId/type/mcq';

  // 4. Get Question by ID (GET)
  static String getQuestionById(int questionId) => '/questionsapi/$questionId';

  // 5. Create Question (POST)
  static const String createQuestion = '/questionsapi';

  // 6. Update Question (PUT)
  static String updateQuestion(int questionId) => '/questionsapi/$questionId';

  // 7. Delete Question (DELETE)
  static String deleteQuestion(int questionId) => '/questionsapi/$questionId';
}
