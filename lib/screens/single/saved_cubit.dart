import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedCubit extends Cubit<List<Map<String, dynamic>>> {
  static const String _key = 'saved_contracts';

  late final Future<void> _loadFuture;

  SavedCubit() : super([]) {
    _loadFuture = _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_key);

      if (data != null) {
        final decoded = jsonDecode(data) as List;

        emit(decoded.map((item) => Map<String, dynamic>.from(item)).toList());
      }
    } catch (e) {
      print('Saved loading error: $e');
    }
  }

  String _recordKey(Map<String, dynamic> item) {
    return '${item['id'] ?? item['number']}_${item['fish'] ?? ''}';
  }

  Future<void> toggleSaved(Map<String, dynamic> contract) async {
    await _loadFuture;

    final updatedList = List<Map<String, dynamic>>.from(state);

    final key = _recordKey(contract);

    final index = updatedList.indexWhere((item) => _recordKey(item) == key);

    if (index != -1) {
      updatedList.removeAt(index);
    } else {
      updatedList.add(Map<String, dynamic>.from(contract));
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_key, jsonEncode(updatedList));

    emit(updatedList);
  }

  Future<void> removeSaved(Map<String, dynamic> contract) async {
    await _loadFuture;

    final updatedList = List<Map<String, dynamic>>.from(state);

    updatedList.removeWhere((item) => _recordKey(item) == _recordKey(contract));

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_key, jsonEncode(updatedList));

    emit(updatedList);
  }
}
