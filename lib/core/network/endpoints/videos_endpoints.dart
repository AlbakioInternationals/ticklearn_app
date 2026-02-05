class VideosEndpoints {
  // Get videos by chapter ID
  // Note: This endpoint needs to be created on the backend
  // For now, we'll use the topics endpoint which exists
  static String getVideosByChapter(int chapterId) => '/topicsapi/videos/by-chapter/$chapterId';
}
