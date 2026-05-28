import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/presentation/notifiers/theme.notifier.dart';
import 'package:lotus/presentation/pages/main-screen.dart';
import 'package:lotus/presentation/theme/lotus-theme.dart';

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
        title: 'Tulip music player',
        theme: LotusTheme.lightTheme,
        darkTheme: LotusTheme.darkTheme,
        themeMode: themMode,
        home: MainScreen(),
    );
  }
}