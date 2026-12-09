abstract class HistoryState {}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<Map<String, dynamic>> allHistory;
  final List<Map<String, dynamic>> filteredHistory;

  final List<String> selectedStatuses;
  final DateTime? fromDate;
  final DateTime? toDate;

  HistoryLoaded({
    required this.allHistory,
    required this.filteredHistory,
    required this.selectedStatuses,
    this.fromDate,
    this.toDate,
  });
}

class HistoryError extends HistoryState {
  final String message;

  HistoryError(String string, {required this.message});
}
