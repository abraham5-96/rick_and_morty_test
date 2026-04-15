import 'dart:async';
import 'package:flutter/material.dart';
import 'package:test_task/models/character.dart';
import 'package:test_task/repositories/character_repository.dart';

class FavoritesViewModel extends ChangeNotifier {
  final CharacterRepository _repository;

  List<Character> _allFavorites = [];
  List<Character> _filteredFavorites = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _errorMessage;

  Timer? _debounceTimer;
  static const _debounceDuration = Duration(milliseconds: 500);

  FavoritesViewModel(this._repository);

  List<Character> get filteredFavorites => _filteredFavorites;
  bool get isLoading => _isLoading;
  bool get isEmpty => _allFavorites.isEmpty && !_isLoading;
  String? get errorMessage => _errorMessage;

  void setSearchQuery(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      _searchQuery = query.toLowerCase();
      _applyFilter();
      notifyListeners();
    });
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredFavorites = List.from(_allFavorites);
    } else {
      _filteredFavorites = _allFavorites
          .where((c) => c.name.toLowerCase().contains(_searchQuery))
          .toList();
    }
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _allFavorites = await _repository.getFavoriteCharacters();
      _applyFilter();
    } catch (e) {
      _errorMessage = 'Не удалось загрузить избранное. Проверьте соединение.';
      debugPrint('Ошибка загрузки избранного: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeFromFavorites(Character character) async {
    await _repository.toggleFavorite(character.id);
    _allFavorites.removeWhere((c) => c.id == character.id);
    _applyFilter();
    notifyListeners();
  }

  Future<void> refresh() => loadFavorites();

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
