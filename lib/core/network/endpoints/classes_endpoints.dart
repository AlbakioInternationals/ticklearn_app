//  . suffixe of every api comments show it's used in the app
class ClassesEndpoints {
  // -------------- 2. Classes API ---------------
  // 1. Get All Classes (GET)
  static const String getAllClasses = '/ClassesApi';
  // 2. Get Class by ID (GET)
  static String getClassById(String classId) => '/ClassesApi/$classId';
  // 3/4. Create Class (POST) (No Logo / With Logo both use same endpoint)
  static const String createClass = '/ClassesApi';
  // 5. Update Class (PUT)
  static String updateClass(String classId) => '/ClassesApi/$classId';
  // 6. Delete Class (DELETE)
  static String deleteClass(String classId) => '/ClassesApi/$classId';
}