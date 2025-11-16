import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const MaterialColor primaryColor = const MaterialColor(
    0xFF19192d,
    const <int, Color>{
      50: const Color(0x8019192d),
      100: const Color(0x8C19192d),
      200: const Color(0x9919192d),
      300: const Color(0xA619192d),
      400: const Color(0xB319192d),
      500: const Color(0xBF19192d),
      600: const Color(0xCC19192d),
      700: const Color(0xD919192d),
      800: const Color(0xE619192d),
      900: const Color(0xF219192d),
    },
  );

  static const MaterialColor darkColor = const MaterialColor(
    0xFF1c1c1c,
    const <int, Color>{
      50: const Color(0x801c1c1c),
      100: const Color(0x8C1c1c1c),
      200: const Color(0x991c1c1c),
      300: const Color(0xA61c1c1c),
      400: const Color(0xB31c1c1c),
      500: const Color(0xBF1c1c1c),
      600: const Color(0xCC1c1c1c),
      700: const Color(0xD91c1c1c),
      800: const Color(0xE61c1c1c),
      900: const Color(0xFF1c1c1c),
    },
  );

  static const MaterialColor lightColor = const MaterialColor(
    0xFFF1F1F1,
    const <int, Color>{
      50: const Color(0x80F1F1F1),
      100: const Color(0x8CF1F1F1),
      200: const Color(0x99F1F1F1),
      300: const Color(0xA6F1F1F1),
      400: const Color(0xB3F1F1F1),
      500: const Color(0xBFF1F1F1),
      600: const Color(0xCCF1F1F1),
      700: const Color(0xD9F1F1F1),
      800: const Color(0xE6F1F1F1),
      900: const Color(0xFFF1F1F1),
    },
  );

  static final ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme.dark(),
    selectedRowColor: primaryColor,
    focusColor: primaryColor,
    appBarTheme: AppBarTheme(
      color: primaryColor,
      iconTheme: IconThemeData(
        color: lightColor.shade900,
      ),
    ),
    primarySwatch: primaryColor,
    backgroundColor: primaryColor,
    primaryColor: primaryColor,
    primaryColorLight: lightColor,
    iconTheme: IconThemeData(color: primaryColor),
    textTheme: TextTheme(
      button: TextStyle(color: lightColor),
      bodyText1: TextStyle(color: lightColor),
      bodyText2: TextStyle(
          // Joke text
          color: lightColor,
          fontSize: 23.0,
          fontWeight: FontWeight.normal),
      subtitle1:
          TextStyle(color: lightColor, fontSize: 54.0),
      subtitle2: TextStyle(
          color: lightColor, fontSize: 30.0),
      headline1: TextStyle(color: lightColor, fontSize: 32.0),
      headline2: TextStyle(color: lightColor, fontSize: 28.0),
      headline3: TextStyle(
          color: lightColor,
          fontSize: 20.0), // Error status messages
      headline4: TextStyle(
          color: lightColor, fontSize: 18.0),
      headline5: TextStyle(
          color: lightColor, fontSize: 15.0), // Joke category tag
      headline6: TextStyle(
          color: lightColor, fontSize: 12.0), // Action button title
    ),
  );
}
