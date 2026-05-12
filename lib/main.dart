import 'package:flutter/material.dart';
import 'package:wordcrush/theme/app_theme.dart';
import 'package:wordcrush/services/dictionary_service.dart';
import 'package:wordcrush/services/storage_service.dart';
import 'package:wordcrush/screens/welcome_screen.dart';
import 'package:wordcrush/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService().init();
  await DictionaryService().loadDictionary();
  runApp(const WordCrushApp());
}

class WordCrushApp extends StatelessWidget {
  const WordCrushApp({super.key});

  @override
  Widget build(BuildContext context) {
    final hasUsername = StorageService().hasUsername();
    return MaterialApp(
      title: 'Word Crush',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: hasUsername ? const HomeScreen() : const WelcomeScreen(),
    );
  }
}
