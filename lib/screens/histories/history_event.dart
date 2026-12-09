abstract class HistoryEvent {}

class LoadHistory extends HistoryEvent {}

class ChangeHistoryFilter extends HistoryEvent {
  final List<String> statuses;
  final DateTime? fromDate;
  final DateTime? toDate;

  ChangeHistoryFilter({required this.statuses, this.fromDate, this.toDate});
}
