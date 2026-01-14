// Vị trí: lib/features/learning/presentation/screens/grammar_topic_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/learning_repository.dart';
import 'grammar_list_screen.dart';

class GrammarTopicScreen extends StatefulWidget {
  const GrammarTopicScreen({super.key});
  @override
  State<GrammarTopicScreen> createState() => _GrammarTopicScreenState();
}

class _GrammarTopicScreenState extends State<GrammarTopicScreen> {
  final LearningRepository _repository = LearningRepository();
  late Future<List<QueryDocumentSnapshot>> _topicsFuture;

  @override
  void initState() {
    super.initState();
    _topicsFuture = _repository.getGrammarTopics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grammar')),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _topicsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return const Center(child: Text('No topic has been chosen yet.'));

          final topics = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: topics.length,
            itemBuilder: (context, index) {
              final topic = topics[index].data() as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.menu_book, color: Colors.indigo),
                  title: Text(topic['name'] ?? 'topic',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => GrammarListScreen(
                                topicId: topics[index].id,
                                topicName: topic['name'])));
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
