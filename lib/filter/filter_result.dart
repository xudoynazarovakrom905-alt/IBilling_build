class FilterResult {
  final List<String> statuses;
  final DateTime? fromDate;
  final DateTime? toDate;

  const FilterResult({this.statuses = const [], this.fromDate, this.toDate});

  bool get hasDateFilter => fromDate != null || toDate != null;

  bool get hasStatusFilter => statuses.isNotEmpty;
}
