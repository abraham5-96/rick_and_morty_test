import 'dart:async';
import 'package:flutter/material.dart';
import 'package:test_task/models/character.dart';
import 'package:test_task/repositories/character_repository.dart';

enum SortStatus { none, alive, dead, unknown }

class HomeViewModel extends ChangeNotifier {
  final CharacterRepository _repository;

  final List<Character> _allCharacters = [];
  List<Character> _filteredCharacters = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String _searchQuery = '';
  SortStatus _sortStatus = SortStatus.none;
  String? _errorMessage;

  Timer? _debounceTimer;
  static const _debounceDuration = Duration(milliseconds: 500);

  HomeViewModel(this._repository);

  List<Character> get filteredCharacters => _filteredCharacters;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  bool get isEmpty => _allCharacters.isEmpty && !_isLoading;
  SortStatus get sortStatus => _sortStatus;
  String? get errorMessage => _errorMessage;

  void setSearchQuery(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      _searchQuery = query.toLowerCase();
      _applyFilter();
      notifyListeners();
    });
  }

  void setSortStatus(SortStatus status) {
    _sortStatus = status;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    List<Character> temp = _searchQuery.isEmpty
        ? List.from(_allCharacters)
        : _allCharacters
              .where((c) => c.name.toLowerCase().contains(_searchQuery))
              .toList();

    switch (_sortStatus) {
      case SortStatus.alive:
        temp = temp.where((c) => c.status.toLowerCase() == 'alive').toList();
        break;
      case SortStatus.dead:
        temp = temp.where((c) => c.status.toLowerCase() == 'dead').toList();
        break;
      case SortStatus.unknown:
        temp = temp.where((c) => c.status.toLowerCase() == 'unknown').toList();
        break;
      case SortStatus.none:
        break;
    }

    _filteredCharacters = temp;
  }

  Future<void> loadMore() async {
    if (_isLoading || !_hasMore) return;
    _isLoading = true;
    _errorMessage = null; // сбрасывается ошибка при новой попытке
    notifyListeners();

    try {
      final (newCharacters, hasNext) = await _repository
          .getCharactersWithHasNext(_currentPage);
      _allCharacters.addAll(newCharacters);
      _currentPage++;
      _hasMore = hasNext;
      _applyFilter();
    } catch (e) {
      _errorMessage = 'Ошибка загрузки данных. Проверьте интернет-соединение.';
      debugPrint('Ошибка загрузки: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    _currentPage = 1;
    _hasMore = true;
    _allCharacters.clear();
    _errorMessage = null;
    await loadMore();
  }

  Future<void> toggleFavorite(int id) async {
    await _repository.toggleFavorite(id);
    final index = _allCharacters.indexWhere((c) => c.id == id);
    if (index != -1) {
      _allCharacters[index].isFavorite = !_allCharacters[index].isFavorite;
      _applyFilter();
      notifyListeners();
    }
  }

  void syncFavorites() {
    final favorites = _repository.getFavoritesSet();
    bool changed = false;
    for (var c in _allCharacters) {
      final shouldBeFavorite = favorites.contains(c.id);
      if (c.isFavorite != shouldBeFavorite) {
        c.isFavorite = shouldBeFavorite;
        changed = true;
      }
    }
    if (changed) {
      _applyFilter();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
