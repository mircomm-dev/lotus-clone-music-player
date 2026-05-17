import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lotus/notifiers/ThemeNotifier.dart';
import 'package:lotus/pages/MainScreen.dart';
import 'package:lotus/pages/homepage/HomePage.dart';
import 'package:lotus/theme/LotusTheme.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {

  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final themMode = ref.watch(themeProvider); // watch for theme state

    return MaterialApp(
        title: 'Flutter Demo',
        theme: LotusTheme.lightTheme,
        darkTheme: LotusTheme.darkTheme,
        themeMode: themMode,
        home: MainScreen(),
    );
  }
}