import 'dart:math';

import 'package:flutter/material.dart';
import 'package:note_app/constants/colors.dart';

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFF121212), // Color de fondo principal
  primaryColor: const Color(0xFF000000), // Color principal
  hintColor: Colors.grey,
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: Color.fromARGB(255, 191, 191, 191), // Color del cursor
    selectionColor:
        Color.fromARGB(255, 96, 96, 96), // Color de selección de texto
    selectionHandleColor: Color(0xFF427dde), // Color de la manija de selección
  ),
  canvasColor: const Color(0xFF121212), // Color del lienzo
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF000000), // Color principal
    onPrimary: Color(0xFFFFFFFF), // Color de texto en el color principal
    secondary: Color(0xFF121212), // Color secundario
    onSecondary: Color.fromARGB(
        255, 191, 191, 191), // Color de texto en el color secundario
    error: Colors.red,
    onError: Color(0xFF000000), // Color de texto en caso de error
    background: Color(0xFF121212), // Color de fondo
    onBackground:
        Color.fromARGB(255, 191, 191, 191), // Color de texto en el fondo
    surface: Color(0xFF000000), // Color de superficie
    onSurface: Colors.white, // Color de texto en la superficie
  ),
  iconTheme: const IconThemeData(color: Color(0xFF404040)),
  fontFamily: 'Roboto',
);

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFFe6e6e6), // Color de fondo principal
  primaryColor: const Color(0xFFFFFFFF), // Color principal
  hintColor: const Color(0xFFACACAD),
  iconTheme: const IconThemeData(color: Color(0xFF404040)),
  fontFamily: 'Poppins',
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: Color(0xFF404040), // Color del cursor
    selectionColor: Color(0xFF9f9f9f), // Color de selección de texto
    selectionHandleColor: Color(0xFF2272F3), // Color de la manija de selección
  ),
  canvasColor: const Color(0xFFe6e6e6), // Color del lienzo
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFFFFFFF), // Color principal
    onPrimary: Color(0xFF303333), // Color de texto en el color principal
    secondary: Color(0xFFe6e6e6), // Color secundario
    onSecondary: Color(0xFF404040), // Color de texto en el color secundario
    error: Colors.red,
    onError: Color(0xFFFFFFFF), // Color de texto en caso de error
    background: Color(0xFFe6e6e6), // Color de fondo
    onBackground: Color(0xFF404040), // Color de texto en el fondo
    surface: Color(0xFF000000), // Color de superficie
    onSurface: Color(0xFF000000), // Color de texto en la superficie
  ),
);
