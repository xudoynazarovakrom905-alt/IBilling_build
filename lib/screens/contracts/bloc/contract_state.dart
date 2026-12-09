abstract class ContractsState {}

class ContractsInitial extends ContractsState {}

class ContractsLoading extends ContractsState {}

class ContractsLoaded extends ContractsState {
  final List<Map<String, dynamic>> contracts;
  final List<Map<String, dynamic>> invoices;
  final int selectedTab;
  final bool isLoadingMore;
  final bool hasMore;

  ContractsLoaded({
    required this.contracts,
    required this.invoices,
    required this.selectedTab,
    this.isLoadingMore = false,
    this.hasMore = true,
  });

  ContractsLoaded copyWith({
    List<Map<String, dynamic>>? contracts,
    List<Map<String, dynamic>>? invoices,
    int? selectedTab,
    bool? isLoadingMore,
    bool? hasMore,
  }) {
    return ContractsLoaded(
      contracts: contracts ?? this.contracts,
      invoices: invoices ?? this.invoices,
      selectedTab: selectedTab ?? this.selectedTab,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class ContractsError extends ContractsState {
  final String message;

  ContractsError(this.message);
}
