// Vị trí: lib/features/dictionary/data/models/word_definition_model.dart

class WordDefinition {
  final String word;
  final String? phonetic; // Có thể null
  final String? audioUrl; // Có thể null
  final List<Meaning> meanings;

  WordDefinition({
    required this.word,
    this.phonetic,
    this.audioUrl,
    required this.meanings,
  });

  // Factory constructor để parse JSON thành object WordDefinition
  factory WordDefinition.fromJson(Map<String, dynamic> json) {
    String? audioUrl;

    // Kiểm tra xem 'phonetics' có tồn tại và không rỗng
    if (json['phonetics'] != null && (json['phonetics'] as List).isNotEmpty) {
      for (var phoneticData in json['phonetics']) {
        if (phoneticData['audio'] != null &&
            phoneticData['audio'].toString().isNotEmpty &&
            phoneticData['audio'].toString().endsWith('.mp3')) {
          audioUrl = phoneticData['audio'];
          break; // Tìm thấy rồi thì thoát vòng lặp
        }
      }
    }

    return WordDefinition(
      word: json['word'] ?? '',
      phonetic: json['phonetic'],
      audioUrl: audioUrl,
      meanings:
          (json['meanings'] as List)
              .map((meaningJson) => Meaning.fromJson(meaningJson))
              .toList(),
    );
  }
}

class Meaning {
  final String partOfSpeech;
  final List<Definition> definitions;

  Meaning({required this.partOfSpeech, required this.definitions});

  factory Meaning.fromJson(Map<String, dynamic> json) {
    return Meaning(
      partOfSpeech: json['partOfSpeech'] ?? '',
      definitions:
          (json['definitions'] as List)
              .map((defJson) => Definition.fromJson(defJson))
              .toList(),
    );
  }
}

class Definition {
  final String definition;
  final String? example; // Có thể null

  Definition({required this.definition, this.example});

  factory Definition.fromJson(Map<String, dynamic> json) {
    return Definition(
      definition: json['definition'] ?? '',
      example: json['example'],
    );
  }
}
