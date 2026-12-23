import 'package:flutter/material.dart';

/// Tema escuro "futurista" do DAVIMAG.
class DavimagTheme {
  static const Color bg = Color(0xFF0A0E14);
  static const Color surface = Color(0xFF131A24);
  static const Color accent = Color(0xFF22D3EE); // ciano
  static const Color accent2 = Color(0xFFA855F7); // roxo
  static const Color text = Color(0xFFE6EDF3);
  static const Color textDim = Color(0xFF7D8DA1);

  static ThemeData build() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        surface: surface,
        primary: accent,
        secondary: accent2,
        onPrimary: Color(0xFF00141A),
      ),
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
    );
  }
}
