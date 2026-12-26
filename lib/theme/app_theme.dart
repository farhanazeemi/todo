import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

abstract final class AppTheme {
  static final light = _build(
    Brightness.light,
    primary: const Color(0xFF0F9D76),
    secondary: const Color(0xFFD926A9),
    background: const Color(0xFFF2FBF7),
    surface: Colors.white,
  );

  static final dark = _build(
    Brightness.dark,
    primary: const Color(0xFF4CE0B3),
    secondary: const Color(0xFFFF66C4),
    background: const Color(0xFF0A120F),
    surface: const Color(0xFF12201B),
  );

  static ThemeData _build(
    Brightness brightness, {
    required Color primary,
    required Color secondary,
    required Color background,
    required Color surface,
  }) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        primary: primary,
        secondary: secondary,
        surface: surface,
      ),
      scaffoldBackgroundColor: background,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: surface),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: surface),
    );
  }
}

extension TaskCategoryColor on TaskCategory {
  Color color(ColorScheme scheme) => switch (this) {
        TaskCategory.business => scheme.secondary,
        TaskCategory.personal => scheme.primary,
      };
}
