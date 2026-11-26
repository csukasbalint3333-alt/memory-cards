import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

import 'utils/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Required before async setup
  await NotificationService.instance.init();
  runApp(const MemoryCardsApp());
}

class MemoryCardsApp extends StatelessWidget {
  const MemoryCardsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Cards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Change this seed color to give the whole app a new color scheme.
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 129, 2, 172), // soft purple
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
