import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:test_task/viewmodels/favorites_viewmodel.dart';
import 'package:test_task/viewmodels/home_viewmodel.dart';

import 'home_screen.dart';
import 'favorites_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [HomeScreen(), FavoritesScreen()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 1) {
            context.read<FavoritesViewModel>().refresh();
          }
          // При возврате на главную синхронизируется состояние избранного
          if (index == 0) {
            context.read<HomeViewModel>().syncFavorites();
          }
        },
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.white70,
        backgroundColor: const Color(0xFF0B3B5E),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Персонажи'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Избранное'),
        ],
      ),
    );
  }
}
