import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/preferences_service.dart';
import 'providers/theme_provider.dart';
import 'providers/class_tracker_provider.dart';
import 'providers/groups_provider.dart';
import 'theme/app_theme.dart';
import 'screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set immersive edge-to-edge system navigation & status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  final prefsService = await PreferencesService.create();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(prefsService),
        ),
        ChangeNotifierProvider<ClassTrackerProvider>(
          create: (_) => ClassTrackerProvider(prefsService),
        ),
        ChangeNotifierProvider<GroupsProvider>(
          create: (_) => GroupsProvider(),
        ),
      ],
      child: const ClassTrackerApp(),
    ),
  );
}

class ClassTrackerApp extends StatelessWidget {
  const ClassTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: 'Class Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const MainNavigationScreen(),
    );
  }
}
