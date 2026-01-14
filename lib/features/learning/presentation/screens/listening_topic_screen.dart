// Vị trí: lib/features/learning/presentation/screens/listening_topic_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/learning_repository.dart';
import 'listening_list_screen.dart';

class ListeningTopicScreen extends StatefulWidget {
  const ListeningTopicScreen({super.key});

  @override
  State<ListeningTopicScreen> createState() => _ListeningTopicScreenState();
}

class _ListeningTopicScreenState extends State<ListeningTopicScreen> {
  final LearningRepository _repository = LearningRepository();
  late Future<List<QueryDocumentSnapshot>> _topicsFuture;

  @override
  void initState() {
    super.initState();
    _topicsFuture = _repository.getListeningTopics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Listening Practice Topic')),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _topicsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No topic has been chosen yet.'));
          }

          final topics = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: topics.length,
            itemBuilder: (context, index) {
              final topicData = topics[index].data() as Map<String, dynamic>;
              final topicId = topics[index].id;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade100,
                    child: Icon(Icons.headphones, color: Colors.teal.shade700),
                  ),
                  title: Text(
                    topicData['name'] ?? 'Topic',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: const Text("Click to view the lessons"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    // Khi bấm vào chủ đề, chuyển sang màn hình danh sách bài học
                    // và truyền ID của chủ đề đó qua
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ListeningListScreen(
                          topicId: topicId,
                          topicName: topicData['name'],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
