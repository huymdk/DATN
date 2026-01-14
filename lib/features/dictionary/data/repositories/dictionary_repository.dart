// Vị trí: lib/features/dictionary/data/repositories/dictionary_repository.dart

import 'dart:convert';

// SỬA LỖI 1: Thêm import này
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../models/word_definition_model.dart';

class DictionaryRepository {
  final String _baseUrl = 'https://api.dictionaryapi.dev/api/v2/entries/en/';

  // SỬA LỖI 2: Khôi phục lại toàn bộ thân hàm này
  Future<WordDefinition> getWordDefinition(String word) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl$word'));

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse.isNotEmpty) {
          return WordDefinition.fromJson(jsonResponse[0]);
        } else {
          throw Exception('Không tìm thấy từ này.');
        }
      } else {
        throw Exception('Không tìm thấy từ này.');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  // Hàm lấy nghĩa tiếng Việt của bạn (đã đúng)
  Future<String?> getVietnameseMeaning(String word) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection('translations')
              .where('word_en', isEqualTo: word.toLowerCase())
              .limit(1)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.data()['meaning_vi'];
      }

      return null;
    } catch (e) {
      print("Lỗi khi lấy nghĩa tiếng Việt: $e");
      return null;
    }
  }
}
