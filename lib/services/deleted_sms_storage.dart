
import 'package:shared_preferences/shared_preferences.dart';

class DeletedSmsStorage {
  static const String _key = 'deleted_sms_ids';

  static Future<Set<String>> getDeletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? []).toSet();
  }

  static Future<void> deleteSms(dynamic id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_key) ?? [];

    final smsId = id.toString();

    if (!ids.contains(smsId)) {
      ids.add(smsId);
      await prefs.setStringList(_key, ids);
    }
  }
}
