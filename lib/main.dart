import 'package:flutter/material.dart';
import 'package:lotus/pages/homepage/HomePage.dart';
import 'package:lotus/theme/LotusTheme.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {

  final ValueNotifier<ThemeMode> _notifier = ValueNotifier(ThemeMode.light);

  final _getThemeMode = (mode) => mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
        valueListenable: _notifier,
        builder: (_, mode, _) {
          return MaterialApp(
            title: 'Flutter Demo',
            theme: LotusTheme.lightTheme,
            darkTheme: LotusTheme.lightTheme,
            themeMode: _getThemeMode(mode),
            home: HomePage(),
          );
        }
    );


  }
}