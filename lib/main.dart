import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_task/repositories/character_repository.dart';
import 'package:test_task/viewmodels/home_viewmodel.dart';
import 'package:test_task/viewmodels/favorites_viewmodel.dart';
import 'package:test_task/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('characters_cache');
  await Hive.openBox('favorites_cache');

  final prefs = await SharedPreferences.getInstance();
  final repository = CharacterRepository(
    hiveBox: Hive.box('characters_cache'),
    favoritesBox: Hive.box('favorites_cache'),
    prefs: prefs,
  );

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final CharacterRepository repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(repository)..loadMore(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesViewModel(repository)..loadFavorites(),
        ),
      ],
      child: MaterialApp(
        title: 'Rick and Morty',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const MainScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
