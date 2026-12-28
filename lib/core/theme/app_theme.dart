import 'package:flutter/material.dart';
import 'package:shimoa/core/constant/colors.dart';

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColor.candle,
    onPrimary: AppColor.colorBG,
    secondary: AppColor.name,
    onSecondary: AppColor.colorBG,
    secondaryContainer: AppColor.colorSec,
    onSecondaryContainer: AppColor.colorTex,
    surface: AppColor.colorBG,
    onSurface: AppColor.colorTex,
    onSurfaceVariant: AppColor.title,
    outline: AppColor.colorSec,
  );
  const button = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)));
  const label =
      TextStyle(fontFamily: "Rubik", fontSize: 16, fontWeight: FontWeight.w600);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: "Rubik",
    scaffoldBackgroundColor: AppColor.colorBG,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColor.colorBG,
      foregroundColor: AppColor.colorTex,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
          fontFamily: "Rubik",
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColor.colorTex),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52), shape: button, textStyle: label),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColor.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColor.candle,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? AppColor.colorBG
              : AppColor.title)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
          fontFamily: "Rubik",
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: s.contains(WidgetState.selected)
              ? AppColor.colorTex
              : AppColor.title)),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColor.surface,
      selectedColor: AppColor.candle,
      side: BorderSide.none,
      showCheckmark: false,
      shape: StadiumBorder(),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColor.surface,
      hintStyle: TextStyle(color: AppColor.title),
      prefixIconColor: AppColor.title,
      border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(14))),
    ),
  );
}
