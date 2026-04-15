import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_task/repositories/api_service.dart';
import 'package:test_task/models/character.dart';

class CharacterRepository {
  final Box hiveBox;
  final Box favoritesBox;
  final SharedPreferences prefs;
  static const String favoritesKey = 'favorites';

  CharacterRepository({
    required this.hiveBox,
    required this.favoritesBox,
    required this.prefs,
  });

  Set<int> _getFavorites() {
    return prefs.getStringList(favoritesKey)?.map(int.parse).toSet() ?? {};
  }

  Set<int> getFavoritesSet() => _getFavorites();

  Future<void> toggleFavorite(int id) async {
    final favorites = _getFavorites();
    if (favorites.contains(id)) {
      favorites.remove(id);
      await favoritesBox.delete(id.toString());
    } else {
      favorites.add(id);
      final existing = favoritesBox.get(id.toString());
      if (existing == null) {
        // Поиск персонажа в кеше страниц
        Character? character = _findCharacterInCache(id);
        if (character == null) {
          try {
            final fetched = await ApiService.getCharactersByIds([id]);
            if (fetched.isNotEmpty) character = fetched.first;
          } catch (e) {
            // Если ошибка не сохраняем в favoritesbox
          }
        }
        if (character != null) {
          await favoritesBox.put(id.toString(), character.toJson());
        }
      }
    }
    await prefs.setStringList(
      favoritesKey,
      favorites.map((e) => e.toString()).toList(),
    );
  }

  Character? _findCharacterInCache(int id) {
    final allKeys = hiveBox.keys.where(
      (k) => k is String && k.startsWith('characters_page_'),
    );
    for (var key in allKeys) {
      final pageData = hiveBox.get(key);
      if (pageData is List) {
        for (var item in pageData) {
          final c = Character.fromJson(Map<String, dynamic>.from(item));
          if (c.id == id) return c;
        }
      }
    }
    return null;
  }

  Future<(List<Character>, bool)> getCharactersWithHasNext(int page) async {
    final cachedList = hiveBox.get('characters_page_$page');
    if (cachedList != null) {
      final List<dynamic> list = cachedList;
      final characters = list
          .map((e) => Character.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      final hasNextDynamic = hiveBox.get('has_next_page_$page');
      final hasNext = hasNextDynamic is bool ? hasNextDynamic : false;
      final favorites = _getFavorites();
      for (var c in characters) {
        c.isFavorite = favorites.contains(c.id);
      }
      return (characters, hasNext);
    }

    try {
      final (characters, hasNext) = await ApiService.getCharacters(page);
      await hiveBox.put(
        'characters_page_$page',
        characters.map((c) => c.toJson()).toList(),
      );
      await hiveBox.put('has_next_page_$page', hasNext);
      final favorites = _getFavorites();
      for (var c in characters) {
        c.isFavorite = favorites.contains(c.id);
      }
      return (characters, hasNext);
    } catch (e) {
      final cachedList = hiveBox.get('characters_page_$page');
      if (cachedList != null) {
        final List<dynamic> list = cachedList;
        final characters = list
            .map((e) => Character.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        final hasNextDynamic = hiveBox.get('has_next_page_$page');
        final hasNext = hasNextDynamic is bool ? hasNextDynamic : false;
        final favorites = _getFavorites();
        for (var c in characters) {
          c.isFavorite = favorites.contains(c.id);
        }
        return (characters, hasNext);
      }
      rethrow;
    }
  }

  Future<List<Character>> getFavoriteCharacters() async {
    final favoritesIds = _getFavorites().toList();
    if (favoritesIds.isEmpty) return [];

    List<Character> cached = [];
    for (int id in favoritesIds) {
      final data = favoritesBox.get(id.toString());
      if (data != null) {
        cached.add(Character.fromJson(Map<String, dynamic>.from(data)));
      }
    }
    if (cached.length == favoritesIds.length) {
      for (var c in cached) {
        c.isFavorite = true;
      }
      return cached;
    }

    try {
      final missingIds = favoritesIds
          .where((id) => !cached.any((c) => c.id == id))
          .toList();
      final newChars = await ApiService.getCharactersByIds(missingIds);
      for (var c in newChars) {
        await favoritesBox.put(c.id.toString(), c.toJson());
        c.isFavorite = true;
      }
      final all = [...cached, ...newChars];
      all.sort((a, b) => a.id.compareTo(b.id));
      return all;
    } catch (e) {
      for (var c in cached) {
        c.isFavorite = true;
      }
      return cached;
    }
  }
}
