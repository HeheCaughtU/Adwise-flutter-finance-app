import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageHelper {
  static const String historyKey = 'sip_history';

  static Future<void> saveHistory(List<Map<String, dynamic>> history) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String historyData = json.encode(history);
    await prefs.setString(historyKey, historyData);
  }

  static Future<List<Map<String, dynamic>>> loadHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? historyData = prefs.getString(historyKey);

    if (historyData != null) {
      return List<Map<String, dynamic>>.from(json.decode(historyData));
    } else {
      return [];
    }
  }

  static Future<void> clearHistory() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(historyKey);
  }
}
