import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../filter/app_filter.dart';
import '../../../filter/filter_config.dart';
import '../../../filter/filter_result.dart';
import '../../../services/api_service.dart';
import 'contract_event.dart';
import 'contract_state.dart';

class ContractsBloc extends Bloc<ContractsEvent, ContractsState> {
  final ApiService apiService = ApiService();

  List<Map<String, dynamic>> _allContracts = [];
  List<Map<String, dynamic>> _allInvoices = [];

  static const int pageSize = 3;

  List<Map<String, dynamic>> get availableContracts =>
      List.unmodifiable(_allContracts);

  FilterResult get contractFilterResult => _contractFilter;

  FilterResult get invoiceFilterResult => _invoiceFilter;

  FilterResult _contractFilter = const FilterResult();
  FilterResult _invoiceFilter = const FilterResult();

  static const FilterConfig _filterConfig = FilterConfig(
    statuses: ['Paid', 'In process', 'Rejected by IQ', 'Rejected by Payme'],
  );

  ContractsBloc() : super(ContractsInitial()) {
    on<LoadContracts>(_onLoadContracts);
    on<LoadMoreContracts>(_onLoadMoreContracts);
    on<ChangeContractsTab>(_onChangeTab);
    on<ApplyContractsFilter>(_onApplyFilter);
    on<CreateContract>(_onCreateContract);
    on<CreateInvoice>(_onCreateInvoice);
    on<DeleteContract>(_onDeleteContract);
  }

  List<Map<String, dynamic>> _getFilteredContracts() {
    return AppFilter.apply(
      data: _allContracts,
      config: _filterConfig,
      result: _contractFilter,
      statusKey: 'status',
      dateKey: 'date',
    );
  }

  List<Map<String, dynamic>> _getFilteredInvoices() {
    return AppFilter.apply(
      data: _allInvoices,
      config: _filterConfig,
      result: _invoiceFilter,
      statusKey: 'status',
      dateKey: 'date',
    );
  }

  Future<void> _onLoadContracts(
    LoadContracts event,
    Emitter<ContractsState> emit,
  ) async {
    emit(ContractsLoading());

    try {
      final results = await Future.wait([
        apiService.getContracts(),
        apiService.getInvoices(),
      ]);

      _allContracts = results[0]
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      _allInvoices = results[1]
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      _contractFilter = const FilterResult();
      _invoiceFilter = const FilterResult();

      final contracts = _getFilteredContracts();
      final invoices = _getFilteredInvoices();

      emit(
        ContractsLoaded(
          contracts: contracts.take(pageSize).toList(),
          invoices: invoices.take(pageSize).toList(),
          selectedTab: 0,
          hasMore: contracts.length > pageSize,
        ),
      );
    } catch (e) {
      emit(ContractsError(e.toString()));
    }
  }

  void _onApplyFilter(
    ApplyContractsFilter event,
    Emitter<ContractsState> emit,
  ) {
    final current = state;
    if (current is! ContractsLoaded) return;

    if (current.selectedTab == 0) {
      _contractFilter = event.result;
    } else {
      _invoiceFilter = event.result;
    }

    final filteredItems = current.selectedTab == 0
        ? _getFilteredContracts()
        : _getFilteredInvoices();

    emit(
      current.copyWith(
        contracts: current.selectedTab == 0
            ? filteredItems.take(pageSize).toList()
            : current.contracts,
        invoices: current.selectedTab == 1
            ? filteredItems.take(pageSize).toList()
            : current.invoices,
        isLoadingMore: false,
        hasMore: filteredItems.length > pageSize,
      ),
    );
  }

  Future<void> _onLoadMoreContracts(
    LoadMoreContracts event,
    Emitter<ContractsState> emit,
  ) async {
    final current = state;

    if (current is! ContractsLoaded ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final allItems = current.selectedTab == 0
          ? _getFilteredContracts()
          : _getFilteredInvoices();

      final currentItems = current.selectedTab == 0
          ? current.contracts
          : current.invoices;

      final nextItems = allItems.skip(currentItems.length).toList();
      final updatedItems = [...currentItems, ...nextItems];

      emit(
        current.copyWith(
          contracts: current.selectedTab == 0
              ? updatedItems
              : current.contracts,
          invoices: current.selectedTab == 1 ? updatedItems : current.invoices,
          isLoadingMore: false,
          hasMore: updatedItems.length < allItems.length,
        ),
      );
    } catch (e) {
      emit(current.copyWith(isLoadingMore: false));
      debugPrint('Load more error: $e');
    }
  }

  void _onChangeTab(ChangeContractsTab event, Emitter<ContractsState> emit) {
    final current = state;
    if (current is! ContractsLoaded) return;

    if (event.tabIndex == current.selectedTab) return;

    final items = event.tabIndex == 0
        ? _getFilteredContracts()
        : _getFilteredInvoices();

    emit(
      current.copyWith(
        selectedTab: event.tabIndex,
        contracts: event.tabIndex == 0
            ? items.take(pageSize).toList()
            : current.contracts,
        invoices: event.tabIndex == 1
            ? items.take(pageSize).toList()
            : current.invoices,
        isLoadingMore: false,
        hasMore: items.length > pageSize,
      ),
    );
  }

  Future<void> _onCreateContract(
    CreateContract event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      final createdContract = await apiService.createContract(event.contract);

      _allContracts.insert(0, createdContract);

      final current = state;

      if (current is ContractsLoaded) {
        final filtered = _getFilteredContracts();

        emit(
          current.copyWith(
            contracts: current.selectedTab == 0
                ? filtered.take(pageSize).toList()
                : current.contracts,
            hasMore: current.selectedTab == 0
                ? filtered.length > pageSize
                : current.hasMore,
          ),
        );
      }

      if (!event.completer.isCompleted) {
        event.completer.complete(createdContract);
      }
    } catch (e, stackTrace) {
      if (!event.completer.isCompleted) {
        event.completer.completeError(e, stackTrace);
      }

      debugPrint('Create contract error: $e');
    }
  }

  Future<void> _onCreateInvoice(
    CreateInvoice event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      final createdInvoice = await apiService.createInvoice(event.invoice);

      _allInvoices.insert(0, createdInvoice);

      final current = state;

      if (current is ContractsLoaded) {
        final filtered = _getFilteredInvoices();

        emit(
          current.copyWith(
            invoices: current.selectedTab == 1
                ? filtered.take(pageSize).toList()
                : current.invoices,
            hasMore: current.selectedTab == 1
                ? filtered.length > pageSize
                : current.hasMore,
          ),
        );
      }

      if (!event.completer.isCompleted) {
        event.completer.complete(createdInvoice);
      }
    } catch (e, stackTrace) {
      if (!event.completer.isCompleted) {
        event.completer.completeError(e, stackTrace);
      }

      debugPrint('Create invoice error: $e');
    }
  }

  Future<void> _onDeleteContract(
    DeleteContract event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      // Avval Supabase bazasidan o'chiramiz.
      await apiService.deleteContract(event.id);

      // Muvaffaqiyatli o'chirilgandan keyin lokal ro'yxatdan chiqaramiz.
      _allContracts.removeWhere(
        (item) => item['id'].toString() == event.id.toString(),
      );

      final current = state;

      if (current is ContractsLoaded) {
        final filtered = _getFilteredContracts();

        emit(
          current.copyWith(
            contracts: filtered.take(current.contracts.length).toList(),
            hasMore: filtered.length > current.contracts.length,
          ),
        );
      }
    } catch (e) {
      debugPrint('Supabase delete contract error: $e');
    }
  }
}
