import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MathRushApp());
}

class MathRushApp extends StatelessWidget {
  const MathRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService.instance;
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) => MaterialApp(
        title: 'Math Rush',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: storage.themeMode,
        home: const HomeScreen(),
      ),
    );
  }
}
