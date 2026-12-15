import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import 'providers/workout_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/workout_planner_provider.dart';

import 'screens/auth_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WorkoutProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutPlannerProvider(),
        ),
      ],
      child: const FitTrackPro(),
    ),
  );
}

class FitTrackPro extends StatelessWidget {
  const FitTrackPro({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitTrack Pro',
      themeMode: themeProvider.themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const AuthGate(),
    );
  }
}
