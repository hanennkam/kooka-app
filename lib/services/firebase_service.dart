// lib/services/firebase_service.dart
class MockFirebaseService {
  final String studentUid;
  MockFirebaseService({required this.studentUid});

  // Guna fungsi mock untuk simpan data performance adaptive quiz nanti
  Future<void> saveQuizResult(int score, int level) async {
    print("MockFirebase: Saved quiz score $score for level $level");
  }
}