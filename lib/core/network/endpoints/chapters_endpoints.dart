class ChaptersEndpoints {
  // -------------- Chapters API ---------------

  // 1. Get Chapters by Subject ID (GET)
  static String getChaptersBySubject(int subjectId) =>
      '/ChaptersApi/by-subject/$subjectId';

  // 2. Get Chapter by ID (GET)
  static String getChapterById(int chapterId) => '/ChaptersApi/$chapterId';

  // 3. Create Chapter (POST)
  static const String createChapter = '/ChaptersApi';

  // 4. Update Chapter (PUT)
  static String updateChapter(int chapterId) => '/ChaptersApi/$chapterId';

  // 5. Delete Chapter (DELETE)
  static String deleteChapter(int chapterId) => '/ChaptersApi/$chapterId';
}
