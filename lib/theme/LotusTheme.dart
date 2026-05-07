import 'package:flutter/material.dart';
import 'package:lotus/theme/LotusColors.dart';

class LotusTheme {

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,

      primary: LotusColors.primaryLight,
      onPrimary: LotusColors.onPrimaryLight,
      primaryContainer: LotusColors.primaryContainerLight,
      onPrimaryContainer: LotusColors.onPrimaryContainerLight,

      secondary: LotusColors.secondaryLight,
      onSecondary: LotusColors.onSecondaryLight,
      secondaryContainer: LotusColors.secondaryContainerLight,
      onSecondaryContainer: LotusColors.onSecondaryContainerLight,

      tertiary: LotusColors.tertiaryLight,
      onTertiary: LotusColors.onTertiaryLight,
      tertiaryContainer: LotusColors.tertiaryContainerLight,
      onTertiaryContainer: LotusColors.onTertiaryContainerLight,

      error: LotusColors.errorLight,
      onError: LotusColors.onErrorLight,
      errorContainer: LotusColors.errorContainerLight,
      onErrorContainer: LotusColors.onErrorContainerLight,

      background: LotusColors.backgroundLight,
      onBackground: LotusColors.onBackgroundLight,

      surface: LotusColors.surfaceLight,
      onSurface: LotusColors.onSurfaceLight,

      surfaceVariant: LotusColors.surfaceVariantLight,
      onSurfaceVariant: LotusColors.onSurfaceVariantLight,

      outline: LotusColors.outlineLight,
      outlineVariant: LotusColors.outlineVariantLight,

      shadow: Colors.black,
      scrim: LotusColors.scrimLight,

      inverseSurface: LotusColors.inverseSurfaceLight,
      onInverseSurface: LotusColors.inverseOnSurfaceLight,
      inversePrimary: LotusColors.inversePrimaryLight,
    ),

    scaffoldBackgroundColor: LotusColors.backgroundLight,
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,

      primary: LotusColors.primaryDark,
      onPrimary: LotusColors.onPrimaryDark,
      primaryContainer: LotusColors.primaryContainerDark,
      onPrimaryContainer: LotusColors.onPrimaryContainerDark,

      secondary: LotusColors.secondaryDark,
      onSecondary: LotusColors.onSecondaryDark,
      secondaryContainer: LotusColors.secondaryContainerDark,
      onSecondaryContainer: LotusColors.onSecondaryContainerDark,

      tertiary: LotusColors.tertiaryDark,
      onTertiary: LotusColors.onTertiaryDark,
      tertiaryContainer: LotusColors.tertiaryContainerDark,
      onTertiaryContainer: LotusColors.onTertiaryContainerDark,

      error: LotusColors.errorDark,
      onError: LotusColors.onErrorDark,
      errorContainer: LotusColors.errorContainerDark,
      onErrorContainer: LotusColors.onErrorContainerDark,

      background: LotusColors.backgroundDark,
      onBackground: LotusColors.onBackgroundDark,

      surface: LotusColors.surfaceDark,
      onSurface: LotusColors.onSurfaceDark,

      surfaceVariant: LotusColors.surfaceVariantDark,
      onSurfaceVariant: LotusColors.onSurfaceVariantDark,

      outline: LotusColors.outlineDark,
      outlineVariant: LotusColors.outlineVariantDark,

      shadow: Colors.black,
      scrim: LotusColors.scrimDark,

      inverseSurface: LotusColors.inverseSurfaceDark,
      onInverseSurface: LotusColors.inverseOnSurfaceDark,
      inversePrimary: LotusColors.inversePrimaryDark,
    ),

    scaffoldBackgroundColor: LotusColors.backgroundDark,
  );
}