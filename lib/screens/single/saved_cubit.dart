import 'package:flutter_bloc/flutter_bloc.dart';

class SavedCubit extends Cubit<List<Map<String, dynamic>>> {
  SavedCubit() : super([]);

  void toggleSaved(Map<String, dynamic> contract) {
    final updatedList = List<Map<String, dynamic>>.from(state);

    final index = updatedList.indexWhere(
      (item) => item['number'] == contract['number'],
    );

    if (index != -1) {
      updatedList.removeAt(index);
    } else {
      updatedList.add(contract);
    }

    emit(updatedList);
  }
}
