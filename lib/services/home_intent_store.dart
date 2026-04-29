import 'package:shared_preferences/shared_preferences.dart';

class HomeIntentStore {
  static const _searchKey = 'home_search';
  static const _moodKey = 'home_mood';

  /// Save search text
  static Future<void> saveSearch(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_searchKey, value);
  }

  /// Save selected mood
  static Future<void> saveMood(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_moodKey, value);
  }

  /// Load saved search
  static Future<String> loadSearch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_searchKey) ?? '';
  }

  /// Load saved mood
  static Future<String?> loadMood() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_moodKey);
  }

  /// Clear intent (optional)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_searchKey);
    await prefs.remove(_moodKey);
  }
}
