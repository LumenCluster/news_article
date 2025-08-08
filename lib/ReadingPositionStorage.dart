import 'package:shared_preferences/shared_preferences.dart';

class ReadingPositionStorage {
  static Future<void> savePosition(String articleId, int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tts_position_$articleId', index);
  }

  static Future<int> getPosition(String articleId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('tts_position_$articleId') ?? 0;
  }
}
