import 'package:flutter/material.dart';

import 'data/pantry_repository.dart';
import 'data/pantry_store.dart';
import 'screens/list_screen.dart';

Future<void> main() async {
  // Needed because we use phone storage before runApp().
  WidgetsFlutterBinding.ensureInitialized();
  final store = PantryStore(PantryRepository());
  await store.load(); // read saved items from the phone
  runApp(PocketPantryApp(store: store));
}

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key, required this.store});

  final PantryStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: ListScreen(store: store),
    );
  }
}