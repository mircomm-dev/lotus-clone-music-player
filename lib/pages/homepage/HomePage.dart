import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotus/notifiers/ThemeNotifier.dart';

class HomePage extends ConsumerWidget {

  const HomePage({ super.key });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      body: Center(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
                icon: Icon(themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode),
                label: const Text("Toggle Theme"),
              ),
            ],
          ),
        )
      )
    );
  }
}