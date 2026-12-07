enum AppThemeMode {
  dark,
  light,
  girly;

  static AppThemeMode fromDb(String? value) {
    switch (value) {
      case 'light':
        return AppThemeMode.light;
      case 'girly':
        return AppThemeMode.girly;
      default:
        return AppThemeMode.dark;
    }
  }

  String toDb() {
    switch (this) {
      case AppThemeMode.light:
        return 'light';
      case AppThemeMode.girly:
        return 'girly';
      case AppThemeMode.dark:
        return 'dark';
    }
  }
}
