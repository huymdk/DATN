// Vị trí: lib/features/learning/presentation/screens/topic_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/learning_repository.dart';
import 'vocabulary_list_screen.dart';

class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  final LearningRepository _repository = LearningRepository();
  late Future<List<QueryDocumentSnapshot>> _topicsFuture;

  // Icon map for various topics
  final Map<String, IconData> _iconMap = {
    'apple': Icons.apple,
    'pets': Icons.pets,
    'work': Icons.work,
    'food': Icons.restaurant_menu_rounded,
    'travel': Icons.flight_takeoff_rounded,
    'nature': Icons.eco_rounded,
    'science': Icons.science_rounded,
    'sport': Icons.sports_soccer_rounded,
    'default': Icons.topic_rounded, // Default icon
  };

  // Color map for icons
  final Map<String, Color> _colorMap = {
    'apple': Colors.red,
    'pets': Colors.teal,
    'work': Colors.indigo,
    'food': Colors.orange,
    'travel': Colors.blue,
    'nature': Colors.green,
    'science': Colors.purple,
    'sport': Colors.brown,
    'default': Colors.grey,
  };

  @override
  void initState() {
    super.initState();
    _topicsFuture = _repository.getTopics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        title: const Text(
          'Explore Topics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _topicsFuture,
        builder: (context, snapshot) {
          // --- STATE HANDLING ---
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _buildErrorState(context);
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState(context);
          }

          // --- MAIN UI (GRID) ---
          final topics = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // Display 2 columns
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 0.95, // Width/Height ratio
              ),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topicDoc = topics[index];
                final topicData = topicDoc.data() as Map<String, dynamic>;
                final topicId = topicDoc.id;
                final topicName = topicData['name'] ?? 'Unnamed Topic';
                final iconName = topicData['icon_name'] ?? 'default';

                return _buildTopicCard(
                  context,
                  topicId: topicId,
                  topicName: topicName,
                  iconName: iconName,
                );
              },
            ),
          );
        },
      ),
    );
  }

  // --- TOPIC CARD WIDGET ---
  Widget _buildTopicCard(
    BuildContext context, {
    required String topicId,
    required String topicName,
    required String iconName,
  }) {
    // Get corresponding Icon and Color
    final icon = _iconMap[iconName] ?? _iconMap['default']!;
    final color = _colorMap[iconName] ?? _colorMap['default']!;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VocabularyListScreen(
              topicId: topicId,
              topicName: topicName,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Large Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: 40,
                color: color,
              ),
            ),

            // Topic Name
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  topicName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                // Subtitle
                Text(
                  'Start learning now!',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            // Arrow Icon (CTA)
            Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- ERROR AND EMPTY STATE WIDGETS ---
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No topics added yet.',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Please create new topics in the system.',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.redAccent),
          const SizedBox(height: 16),
          const Text(
            'Connection or loading error!',
            style: TextStyle(fontSize: 18, color: Colors.redAccent),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _topicsFuture = _repository.getTopics();
              });
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
