// Vị trí: lib/features/learning/presentation/screens/home_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
// Import các màn hình và repository cần thiết
import 'package:e_learning_app/features/learning/presentation/screens/grammar_topic_screen.dart'; // Mới thêm
import 'package:e_learning_app/features/learning/presentation/screens/leaderboard_screen.dart';
import 'package:e_learning_app/features/learning/presentation/screens/listening_topic_screen.dart';
import 'package:e_learning_app/features/learning/presentation/screens/profile_screen.dart';
import 'package:e_learning_app/features/learning/presentation/screens/review_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../dictionary/presentation/screens/dictionary_screen.dart';
import '../../data/repositories/learning_repository.dart';
import 'topic_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LearningRepository _repository = LearningRepository();
  final User? user = FirebaseAuth.instance.currentUser;
  late Stream<DocumentSnapshot> _userStream;

  @override
  void initState() {
    super.initState();
    _initializeUser();
    if (user != null) {
      _userStream = FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .snapshots();
    }
  }

  Future<void> _initializeUser() async {
    await _repository.checkAndCreateUserDocument();
    await _repository.updateUserStreak();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Màu nền sáng nhẹ
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('E-Learning',
            style:
                TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.black87),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (context) => const ProfileScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black87),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _userStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

          final userData = snapshot.hasData && snapshot.data!.exists
              ? snapshot.data!.data() as Map<String, dynamic>
              : null;

          return _buildBodyContent(context, userData);
        },
      ),
    );
  }

  Widget _buildBodyContent(
      BuildContext context, Map<String, dynamic>? userData) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Phần Chào mừng
          Text(
            'Hello, ${userData?['display_name'] ?? 'friend'}! 👋',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 20),

          // 2. Thống kê (Điểm & Streak)
          _buildStatsBar(userData),
          const SizedBox(height: 30),

          // 3. Tiêu đề mục Tính năng
          Text(
            'Discover',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 16),

          // 4. LƯỚI TÍNH NĂNG (GRID VIEW)
          AnimationLimiter(
            child: GridView.count(
              shrinkWrap:
                  true, // Quan trọng: để GridView nằm trong SingleChildScrollView
              physics:
                  const NeverScrollableScrollPhysics(), // Tắt cuộn của GridView
              crossAxisCount: 2, // 2 cột
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1, // Tỷ lệ chiều rộng/cao của thẻ
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: 375),
                childAnimationBuilder: (widget) => ScaleAnimation(
                  child: FadeInAnimation(child: widget),
                ),
                children: [
                  _buildGridCard(
                      context,
                      'Review',
                      Icons.published_with_changes,
                      [Colors.orange.shade300, Colors.orange.shade500],
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ReviewScreen()))),
                  _buildGridCard(
                      context,
                      'Vocabulary',
                      Icons.topic,
                      [Colors.blue.shade300, Colors.blue.shade500],
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const TopicScreen()))),
                  _buildGridCard(
                      context,
                      'Grammar',
                      Icons.menu_book_rounded,
                      [Colors.indigo.shade300, Colors.indigo.shade500],
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const GrammarTopicScreen()))),
                  _buildGridCard(
                      context,
                      'Listening practice',
                      Icons.headset,
                      [Colors.teal.shade300, Colors.teal.shade500],
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ListeningTopicScreen()))),
                  _buildGridCard(
                      context,
                      'Dictionary',
                      Icons.search,
                      [Colors.green.shade300, Colors.green.shade500],
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const DictionaryScreen()))),
                  _buildGridCard(
                      context,
                      'Ranking',
                      Icons.leaderboard,
                      [Colors.purple.shade300, Colors.purple.shade500],
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const LeaderboardScreen()))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget Thống kê (Giữ nguyên hoặc tinh chỉnh nhẹ)
  Widget _buildStatsBar(Map<String, dynamic>? userData) {
    int points = userData?['points'] ?? 0;
    int streak = userData?['streak'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
              Icons.star_rounded, points.toString(), 'Point', Colors.amber),
          Container(
              width: 1,
              height: 40,
              color: Colors.grey.shade200), // Đường kẻ dọc
          _buildStatItem(Icons.local_fire_department_rounded, streak.toString(),
              'Streak', Colors.redAccent),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 8),
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
          ],
        ),
        Text(label,
            style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      ],
    );
  }

  // Widget Card dạng Lưới (Mới)
  Widget _buildGridCard(BuildContext context, String title, IconData icon,
      List<Color> colors, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        boxShadow: [
          BoxShadow(
              color: colors.last.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle),
                child: Icon(icon, size: 32, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
