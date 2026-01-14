// Vị trí: lib/features/dictionary/presentation/screens/dictionary_screen.dart

import 'package:flutter/material.dart';
// Import package TTS sẽ thêm ở phần 2
import 'package:flutter_tts/flutter_tts.dart';

import '../../data/models/word_definition_model.dart';
import '../../data/repositories/dictionary_repository.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  _DictionaryScreenState createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final _searchController = TextEditingController();
  final _dictionaryRepository = DictionaryRepository();
  final FlutterTts _flutterTts = FlutterTts(); // Khởi tạo TTS
  String? _vietnameseMeaning;
  Future<WordDefinition>? _wordDefinitionFuture;

  void _searchWord() {
    if (_searchController.text.isNotEmpty) {
      final wordToSearch = _searchController.text.trim();
      setState(() {
        // Gọi API lấy định nghĩa tiếng Anh
        _wordDefinitionFuture = _dictionaryRepository.getWordDefinition(
          wordToSearch,
        );

        // Reset nghĩa tiếng Việt cũ và gọi hàm lấy nghĩa tiếng Việt mới
        _vietnameseMeaning = null; // Xóa nghĩa cũ
        _dictionaryRepository.getVietnameseMeaning(wordToSearch).then((
          meaning,
        ) {
          // Khi có kết quả, cập nhật lại giao diện
          if (mounted) {
            setState(() {
              _vietnameseMeaning = meaning;
            });
          }
        });
      });
    }
  }

  void _pronounceWord(String word) async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.speak(word);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tra từ điển')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Nhập từ cần tra...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _searchWord,
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _searchWord(),
            ),
            const SizedBox(height: 20),
            Expanded(
              // FutureBuilder là widget hoàn hảo để hiển thị dữ liệu từ API
              child: FutureBuilder<WordDefinition>(
                future: _wordDefinitionFuture,
                builder: (context, snapshot) {
                  // Trạng thái đang tải
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  // Trạng thái có lỗi
                  if (snapshot.hasError) {
                    return Center(child: Text('${snapshot.error}'));
                  }
                  // Trạng thái không có dữ liệu (lần đầu mở app)
                  if (!snapshot.hasData) {
                    return const Center(
                      child: Text('Nhập một từ để bắt đầu tra cứu.'),
                    );
                  }

                  // Trạng thái có dữ liệu, hiển thị kết quả
                  final wordDef = snapshot.data!;
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          wordDef.word,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        if (_vietnameseMeaning != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              _vietnameseMeaning!,
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            Text(
                              wordDef.phonetic ?? '',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            IconButton(
                              icon: const Icon(Icons.volume_up),
                              onPressed: () => _pronounceWord(wordDef.word),
                            ),
                          ],
                        ),
                        const Divider(),
                        ...wordDef.meanings.map((meaning) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meaning.partOfSpeech,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              ...meaning.definitions.map((def) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8.0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('• ${def.definition}'),
                                      if (def.example != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 16.0,
                                          ),
                                          child: Text(
                                            'e.g. "${def.example}"',
                                            style: const TextStyle(
                                              color: Colors.blueGrey,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              const SizedBox(height: 10),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
