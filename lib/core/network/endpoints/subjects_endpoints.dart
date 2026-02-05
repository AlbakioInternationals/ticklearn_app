//  . suffixe of every api comments show it's used in the app
class SubjectsEndpoints {
  // -------------- 4. Subjects API ---------------
  // 1. Get All Subjects (GET)
  static const String getAllSubjects = '/SubjectsApi';
  // 2. Get Subjects by ClassId (GET)
  // NOTE: email is a query param (queryParameters) in request, not in path.
  static String getSubjectsByClass(int classId) =>
      '/SubjectsApi/by-class/$classId';
  // 3. Get Subject by ID (GET)
  // NOTE: email is a query param in request, not in path.
  static String getSubjectById(String subjectId) => '/SubjectsApi/$subjectId';
  // 4/5. Create Subject (POST) (No Logo / With Logo)
  static const String createSubject = '/SubjectsApi';
  // 6. Update Subject (PUT)
  static String updateSubject(String subjectId) => '/SubjectsApi/$subjectId';
  // 7. Upload/Update Subject Logo (POST)
  static String uploadSubjectLogo(String subjectId) =>
      '/SubjectsApi/upload-logo/$subjectId';
  // 8. Unlock Subject with Token (POST)
  static const String unlockSubject = '/SubjectsApi/unlock';
  // 9. Toggle Lock Status (Admin) (POST)
  static String toggleSubjectLock(String subjectId) =>
      '/SubjectsApi/$subjectId/toggle-lock';
  // 10. Lock Subject (Admin) (POST)
  static String lockSubject(String subjectId) => '/SubjectsApi/lock/$subjectId';
  // 11. Delete Subject (DELETE)
  static String deleteSubject(String subjectId) => '/SubjectsApi/$subjectId';
}
