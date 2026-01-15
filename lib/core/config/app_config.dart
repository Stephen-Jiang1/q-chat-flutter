enum AppEnvironment { dev, uat, prod }

class AppConfig {
  static AppEnvironment current = AppEnvironment.dev;

  static Uri get baseApiUri {
    switch (current) {
      case AppEnvironment.dev:
        return Uri.parse('https://dev.quantphemes.com/api');
      case AppEnvironment.uat:
        return Uri.parse('https://uat.quantphemes.com/api');
      case AppEnvironment.prod:
        return Uri.parse('https://www.quantphemes.com/api');
    }
  }

  static Duration get requestTimeout => const Duration(seconds: 60);
}
