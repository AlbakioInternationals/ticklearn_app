class TopicsEndpoints {
  // -------------- Topics API ---------------

  // 1. Get Topics by Chapters (POST)
  // Body: List of chapter IDs
  static const String getTopicsByChapters = '/TopicsApi/by-chapters';

  // 2. Get Topic by ID (GET)
  static String getTopicById(int topicId) => '/TopicsApi/$topicId';

  // 3. Create Topic (POST)
  static const String createTopic = '/TopicsApi';

  // 4. Update Topic (PUT)
  static String updateTopic(int topicId) => '/TopicsApi/$topicId';

  // 5. Delete Topic (DELETE)
  static String deleteTopic(int topicId) => '/TopicsApi/$topicId';
}
