class FilterConfig {
  final List<String> statuses;
  final bool enableStatusFilter;
  final bool enableDateFilter;

  const FilterConfig({
    this.statuses = const [],
    this.enableStatusFilter = true,
    this.enableDateFilter = true,
  });
}
