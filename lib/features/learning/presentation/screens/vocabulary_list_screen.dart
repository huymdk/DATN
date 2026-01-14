// Vị trí: lib/features/learning/presentation/screens/vocabulary_list_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

// Project imports
import '../../data/repositories/learning_repository.dart';
import 'flashcard_screen.dart';
import 'quiz_screen.dart';

class VocabularyListScreen extends StatefulWidget {
  final String topicId;
  final String topicName;

  const VocabularyListScreen({
    super.key,
    required this.topicId,
    required this.topicName,
  });

  @override
  State<VocabularyListScreen> createState() => _VocabularyListScreenState();
}

class _VocabularyListScreenState extends State<VocabularyListScreen> {
  final LearningRepository _repository = LearningRepository();
  final FlutterTts _flutterTts = FlutterTts();
  late Future<List<Map<String, dynamic>>> _vocabulariesFuture;

  @override
  void initState() {
    super.initState();
    _vocabulariesFuture = _loadVocabularies();
  }

  // Load data from Repository
  Future<List<Map<String, dynamic>>> _loadVocabularies() async {
    final docs = await _repository.getVocabulariesForTopic(widget.topicId);
    final List<Map<String, dynamic>> vocabList = [];

    for (var doc in docs) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        if (data != null) {
          vocabList.add({
            'id': doc.id,
            'word': data['word'] as String? ?? 'Unknown Word',
            'meaning': data['meaning'] as String? ?? 'Unknown Meaning',
          });
        }
      }
    }
    return vocabList;
  }

  // Pronunciation function
  void _pronounceWord(String word) async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.speak(word);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.topicName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _vocabulariesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _buildErrorState();
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          final vocabularies = snapshot.data!;

          // Scroll optimization: Use SingleChildScrollView wrapping the Column
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // 1. HEADER SECTION (Stats & Buttons)
                _buildHeader(primaryColor, vocabularies),

                // 2. VOCABULARY LIST
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.separated(
                    shrinkWrap:
                        true, // Prevent ListView from taking infinite height
                    physics:
                        const NeverScrollableScrollPhysics(), // Disable internal scroll
                    itemCount: vocabularies.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final vocab = vocabularies[index];
                      return _buildVocabularyItem(vocab, index);
                    },
                  ),
                ),

                // Bottom padding for clear view
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  // Header widget containing word count and practice buttons
  Widget _buildHeader(
      Color primaryColor, List<Map<String, dynamic>> vocabularies) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.list_alt, color: primaryColor),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Vocabulary List',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                  Text('${vocabularies.length} words',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildPracticeButtons(vocabularies),
        ],
      ),
    );
  }

  // Individual Vocabulary Item Widget
  Widget _buildVocabularyItem(Map<String, dynamic> vocab, int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _pronounceWord(vocab['word']!),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: index % 2 == 0
                        ? Colors.blueAccent
                        : Colors.orangeAccent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vocab['word']!,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vocab['meaning']!,
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.volume_up_rounded,
                    color: Colors.blueAccent, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Buttons for Flashcard and Quiz
  Widget _buildPracticeButtons(List<Map<String, dynamic>> vocabularies) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            label: 'Flashcard',
            icon: Icons.style_outlined,
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FlashcardScreen(
                        topicName: widget.topicName,
                        vocabularies: vocabularies),
                  ));
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            label: 'Quiz',
            icon: Icons.quiz_outlined,
            color: Colors.indigo,
            isDisabled: vocabularies.length < 4,
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuizScreen(
                        topicName: widget.topicName,
                        vocabularies: vocabularies),
                  ));
            },
          ),
        ),
      ],
    );
  }

  // Custom Helper Button
  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isDisabled = false,
  }) {
    return ElevatedButton(
      onPressed: isDisabled ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isDisabled ? Colors.grey[300] : color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No vocabulary items found.',
              style: TextStyle(fontSize: 18, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const Text('Error loading data.'),
          TextButton(
              onPressed: () => setState(() {}), child: const Text("Retry")),
        ],
      ),
    );
  }
}
