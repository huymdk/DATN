// Vị trí: lib/features/learning/data/repositories/learning_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LearningRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  /// Lấy danh sách Chủ đề Ngữ pháp
  Future<List<QueryDocumentSnapshot>> getGrammarTopics() async {
    try {
      final querySnapshot =
          await _firestore.collection('grammar_topics').orderBy('order').get();
      return querySnapshot.docs;
    } catch (e) {
      print("Lỗi lấy chủ đề ngữ pháp: $e");
      return [];
    }
  }

  /// Lấy danh sách Bài học Ngữ pháp theo Topic ID
  Future<List<QueryDocumentSnapshot>> getGrammarLessons(String topicId) async {
    try {
      final querySnapshot = await _firestore
          .collection('grammar_lessons')
          .where('topic_id', isEqualTo: topicId)
          .orderBy('order')
          .get();
      return querySnapshot.docs;
    } catch (e) {
      print("Lỗi lấy bài học ngữ pháp: $e");
      return [];
    }
  }
  // ==========================================================
  // === HÀM LẤY DỮ LIỆU CƠ BẢN ===
  // ==========================================================

  /// Lấy danh sách chủ đề TỪ VỰNG
  Future<List<QueryDocumentSnapshot>> getTopics() async {
    try {
      final querySnapshot =
          await _firestore.collection('topics').orderBy('order').get();
      return querySnapshot.docs;
    } catch (e) {
      print("Lỗi khi lấy danh sách chủ đề: $e");
      return [];
    }
  }

  /// Lấy từ vựng theo chủ đề
  Future<List<QueryDocumentSnapshot>> getVocabulariesForTopic(
    String topicId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('vocabularies')
          .where('topic_id', isEqualTo: topicId)
          .get();
      return querySnapshot.docs;
    } catch (e) {
      print("Lỗi khi lấy từ vựng cho chủ đề $topicId: $e");
      return [];
    }
  }

  // --- CÁC HÀM CHO PHẦN LUYỆN NGHE (ĐÃ CẬP NHẬT) ---

  /// 1. Lấy danh sách các CHỦ ĐỀ NGHE (Sửa lỗi 2)
  Future<List<QueryDocumentSnapshot>> getListeningTopics() async {
    try {
      final querySnapshot = await _firestore
          .collection('listening_topics')
          .orderBy('order')
          .get();
      return querySnapshot.docs;
    } catch (e) {
      print("Lỗi khi lấy chủ đề nghe: $e");
      return [];
    }
  }

  /// 2. Lấy danh sách BÀI HỌC theo TOPIC_ID (Sửa lỗi 1)
  Future<List<QueryDocumentSnapshot>> getListeningLessons(
      String topicId) async {
    try {
      final querySnapshot = await _firestore
          .collection('listening_lessons')
          .where('topic_id', isEqualTo: topicId) // Lọc theo chủ đề
          .orderBy('order')
          .get();
      return querySnapshot.docs;
    } catch (e) {
      print("Lỗi khi lấy bài học nghe: $e");
      return [];
    }
  }

  /// Lấy bảng xếp hạng
  Future<List<QueryDocumentSnapshot>> getLeaderboard({int limit = 10}) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .orderBy('points', descending: true)
          .limit(limit)
          .get();
      return querySnapshot.docs;
    } catch (e) {
      print("Lỗi khi lấy dữ liệu bảng xếp hạng: $e");
      return [];
    }
  }

  // ==========================================================
  // === HÀM QUẢN LÝ USER & GAME HÓA ===
  // ==========================================================

  Future<void> checkAndCreateUserDocument() async {
    if (_userId == null) return;
    final userDocRef = _firestore.collection('users').doc(_userId);
    final doc = await userDocRef.get();

    if (!doc.exists) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await userDocRef.set({
          'uid': user.uid,
          'email': user.email,
          'display_name':
              user.displayName ?? user.email?.split('@')[0] ?? 'New User',
          'created_at': Timestamp.now(),
          'points': 0,
          'streak': 0,
          'last_login': Timestamp.now(),
          'photo_url': user.photoURL ?? '',
        });
      }
    }
  }

  Future<void> updateVocabProgress({
    required String vocabId,
    required bool isCorrect,
  }) async {
    if (_userId == null) return;

    final docRef = _firestore
        .collection('users')
        .doc(_userId)
        .collection('user_vocab_progress')
        .doc(vocabId);

    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data()!;
      int repetitions = data['repetitions'];
      double easinessFactor = data['easiness_factor'];
      int interval = data['interval'];

      if (isCorrect) {
        repetitions++;
        if (repetitions == 1)
          interval = 1;
        else if (repetitions == 2)
          interval = 6;
        else
          interval = (interval * easinessFactor).round();
      } else {
        repetitions = 0;
        interval = 1;
      }

      final nextReviewDate = DateTime.now().add(Duration(days: interval));
      await docRef.update({
        'repetitions': repetitions,
        'interval': interval,
        'next_review_date': Timestamp.fromDate(nextReviewDate),
      });
    } else {
      int interval = isCorrect ? 1 : 0;
      final nextReviewDate = DateTime.now().add(Duration(days: interval));
      await docRef.set({
        'word_id': vocabId,
        'easiness_factor': 2.5,
        'repetitions': isCorrect ? 1 : 0,
        'interval': interval,
        'next_review_date': Timestamp.fromDate(nextReviewDate),
      });
    }
  }

  Future<List<Map<String, dynamic>>> getReviewVocabularies() async {
    if (_userId == null) return [];

    final progressQuery = await _firestore
        .collection('users')
        .doc(_userId)
        .collection('user_vocab_progress')
        .where('next_review_date', isLessThanOrEqualTo: Timestamp.now())
        .get();

    if (progressQuery.docs.isEmpty) return [];

    final vocabIds = progressQuery.docs.map((doc) => doc.id).toList();
    if (vocabIds.isEmpty) return [];

    final vocabQuery = await _firestore
        .collection('vocabularies')
        .where(FieldPath.documentId, whereIn: vocabIds)
        .get();

    final List<Map<String, dynamic>> vocabList = [];
    for (var doc in vocabQuery.docs) {
      if (doc.exists) {
        final data = doc.data();
        vocabList.add({
          'id': doc.id,
          'word': data['word'] as String? ?? 'N/A',
          'meaning': data['meaning'] as String? ?? 'N/A',
        });
      }
    }
    return vocabList;
  }

  Future<void> updateUserPoints(int pointsToAdd) async {
    if (_userId == null || pointsToAdd == 0) return;
    await _firestore.collection('users').doc(_userId).update({
      'points': FieldValue.increment(pointsToAdd),
    });
  }

  Future<void> updateUserStreak() async {
    if (_userId == null) return;
    final userDocRef = _firestore.collection('users').doc(_userId);
    final doc = await userDocRef.get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final lastLoginTimestamp = data['last_login'] as Timestamp?;

      if (lastLoginTimestamp == null) {
        await userDocRef.update({'streak': 1, 'last_login': Timestamp.now()});
        return;
      }

      final lastLoginDate = lastLoginTimestamp.toDate();
      final now = DateTime.now();

      final yesterday = now.subtract(const Duration(days: 1));
      final isYesterday = lastLoginDate.year == yesterday.year &&
          lastLoginDate.month == yesterday.month &&
          lastLoginDate.day == yesterday.day;
      final isToday = lastLoginDate.year == now.year &&
          lastLoginDate.month == now.month &&
          lastLoginDate.day == now.day;

      int currentStreak = data['streak'] ?? 0;

      if (isToday)
        return;
      else if (isYesterday)
        currentStreak++;
      else
        currentStreak = 1;

      await userDocRef.update({
        'streak': currentStreak,
        'last_login': Timestamp.now(),
      });
    }
  }
}
