import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:test_task/models/character.dart';

class ApiService {
  static const String baseUrl = 'https://rickandmortyapi.com/api/character';

  static Future<(List<Character>, bool)> getCharacters(int page) async {
    final url = '$baseUrl?page=$page';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List results = json['results'];
      final bool hasNext = json['info']['next'] != null;
      final characters = results
          .map((item) => Character.fromJson(item))
          .toList();
      return (characters, hasNext);
    } else {
      throw Exception('Failed to load characters');
    }
  }

  static Future<List<Character>> getCharactersByIds(List<int> ids) async {
    if (ids.isEmpty) return [];
    final idsString = ids.join(',');
    final url = '$baseUrl/$idsString';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json is List) {
        return json.map((item) => Character.fromJson(item)).toList();
      } else {
        return [Character.fromJson(json)];
      }
    } else {
      throw Exception('Failed to load favorite characters');
    }
  }
}
