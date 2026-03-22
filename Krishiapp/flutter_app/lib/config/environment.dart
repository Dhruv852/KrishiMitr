class Environment {
  static String get apiBaseUrl {
    // Check if running on web platform
    const bool kIsWeb = bool.fromEnvironment('dart.library.js_util');
    
    if (kIsWeb) {
      // For web, use localhost
      return 'http://localhost:8000/api';
    } else {
      // For Android emulator
      return 'http://10.0.2.2:8000/api';
    }
  }
}