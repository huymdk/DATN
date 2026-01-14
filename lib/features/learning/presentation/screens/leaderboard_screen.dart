// Vị trí: lib/features/learning/presentation/screens/leaderboard_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/learning_repository.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final LearningRepository _repository = LearningRepository();
  late Future<List<QueryDocumentSnapshot>> _leaderboardFuture;

  @override
  void initState() {
    super.initState();
    _leaderboardFuture = _repository.getLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rankings')),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _leaderboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load the leaderboard.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
                child: Text('No one is on the leaderboard yet.'));
          }

          final users = snapshot.data!;

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final userDoc = users[index];
              final userData = userDoc.data() as Map<String, dynamic>;
              final rank = index + 1;

              // Widget cho top 3
              if (rank <= 3) {
                return _buildTopRankerCard(userData, rank);
              }

              // Widget cho các thứ hạng còn lại
              return _buildRankerTile(userData, rank);
            },
          );
        },
      ),
    );
  }

  // Widget đặc biệt cho Top 1, 2, 3
  Widget _buildTopRankerCard(Map<String, dynamic> userData, int rank) {
    final colors = [Colors.amber, Colors.grey[400], Colors.brown[400]];
    final icons = [Icons.emoji_events, Icons.emoji_events, Icons.emoji_events];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: colors[rank - 1]?.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: colors[rank - 1]!, width: 2),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        leading: CircleAvatar(
          radius: 30,
          backgroundImage: (userData['photo_url'] != null &&
                  userData['photo_url'].isNotEmpty)
              ? NetworkImage(userData['photo_url'])
              : null,
          child:
              (userData['photo_url'] == null || userData['photo_url'].isEmpty)
                  ? Text(
                      userData['display_name']?[0].toUpperCase() ?? 'U',
                      style: const TextStyle(fontSize: 24),
                    )
                  : null,
        ),
        title: Text(
          userData['display_name'] ?? 'User',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Text(
          '${userData['points'] ?? 0} point',
          style: const TextStyle(fontSize: 16),
        ),
        trailing: Icon(icons[rank - 1], color: colors[rank - 1], size: 40),
      ),
    );
  }

  // Widget thông thường cho các thứ hạng từ 4 trở đi
  Widget _buildRankerTile(Map<String, dynamic> userData, int rank) {
    return ListTile(
      leading: CircleAvatar(child: Text('$rank')),
      title: Text(userData['display_name'] ?? 'User'),
      trailing: Text(
        '${userData['points'] ?? 0} point',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
