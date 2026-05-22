import 'package:flutter/material.dart';
import 'package:lotus/presentation/theme/lotus-colors.dart';

class LotusTheme {

  static final lightTheme = ThemeData(
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: LotusColors.backgroundLight,
      unselectedItemColor: LotusColors.tertiaryLight,
      selectedItemColor: LotusColors.primaryLight
    )
  );

  static final darkTheme = ThemeData(
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: LotusColors.backgroundDark,
          unselectedItemColor: LotusColors.tertiaryDark,
          selectedItemColor: LotusColors.primaryDark
      )
  );

}