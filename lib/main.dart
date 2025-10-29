import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:memorama/screens/home_screen.dart';
import 'package:memorama/screens/intro_screen.dart';
import 'package:memorama/screens/settings_screen.dart';
import 'package:memorama/state/theme_state.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ThemeState>(
      create: (_) => ThemeState(),
      child: Consumer<ThemeState>(builder: (context, theme, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Memorama - Doro',
          themeMode: theme.mode,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          home: const IntroScreen(),
          routes: {
            '/settings': (_) => SettingsScreen(),
          },
        );
      }),
    );
  }
}
