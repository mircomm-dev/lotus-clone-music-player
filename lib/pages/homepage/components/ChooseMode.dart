import 'package:flutter/material.dart';

class ChooseMode extends StatelessWidget {

  final ValueNotifier<ThemeMode> notifier;

  ChooseMode({ super.key, required this.notifier });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(onPressed: () => notifier.value = _getThemeMode(mode), child: Text("Change theme")),
      )
    );
  }

  final _getThemeMode = (mode) => mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
}