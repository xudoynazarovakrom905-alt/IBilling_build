
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../services/api_service.dart';
import '../../../services/deleted_sms_storage.dart';
import 'contract_event.dart';
import 'contract_state.dart';

class ContractsBloc extends Bloc<ContractsEvent, ContractsState> {
  final ApiService apiService = ApiService();

  List<Map<String, dynamic>> _allContracts = [];
  List<Map<String, dynamic>> _allInvoices = [];

  static const int pageSize = 3;

  ContractsBloc() : super(ContractsInitial()) {
    on<LoadContracts>(_onLoadContracts);
    on<LoadMoreContracts>(_onLoadMoreContracts);
    on<ChangeContractsTab>(_onChangeTab);

    on<CreateContract>(_onCreateContract);
    on<CreateInvoice>(_onCreateInvoice);
    on<DeleteContract>(_onDeleteContract);
  }

  // MA'LUMOTLARNI API DAN OLISH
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
      debugPrint('API CONTRACTS: $results');
      // Lokal xotiradan o'chirilgan ID larni olish
      final deletedIds = await DeletedSmsStorage.getDeletedIds();

      // O'chirilmagan contractlarni qoldirish
      _allContracts = results[0].map((e) => Map<String, dynamic>.from(e)).where(
        (item) {
          return !deletedIds.contains(item['id'].toString());
        },
      ).toList();

      // O'chirilmagan invoicelarni qoldirish
      _allInvoices = results[1].map((e) => Map<String, dynamic>.from(e)).where((
        item,
      ) {
        return !deletedIds.contains(item['id'].toString());
      }).toList();

      emit(
        ContractsLoaded(
          contracts: _allContracts.take(pageSize).toList(),
          invoices: _allInvoices.take(pageSize).toList(),
          selectedTab: 0,
          hasMore: _allContracts.length > pageSize,
        ),
      );
    } catch (e) {
      emit(ContractsError(e.toString()));
    }
  }

  // CONTRACT YARATISH
  Future<void> _onCreateContract(
    CreateContract event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      final createdContract = await apiService.createContract(event.contract);

      _allContracts.insert(0, createdContract);

      final current = state;

      if (current is ContractsLoaded) {
        emit(
          current.copyWith(
            contracts: _allContracts.take(pageSize).toList(),
            hasMore: _allContracts.length > pageSize,
          ),
        );
      } else {
        emit(
          ContractsLoaded(
            contracts: _allContracts.take(pageSize).toList(),
            invoices: _allInvoices.take(pageSize).toList(),
            selectedTab: 0,
            hasMore: _allContracts.length > pageSize,
          ),
        );
      }

      event.completer.complete(createdContract);
    } catch (e, stackTrace) {
      event.completer.completeError(e, stackTrace);

      if (state is ContractsLoaded) {
        return;
      }

      emit(ContractsError(e.toString()));
    }
  }

  // INVOICE YARATISH
  Future<void> _onCreateInvoice(
    CreateInvoice event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      final createdInvoice = await apiService.createInvoice(event.invoice);

      _allInvoices.insert(0, createdInvoice);

      final current = state;

      if (current is ContractsLoaded) {
        emit(
          current.copyWith(
            invoices: _allInvoices.take(pageSize).toList(),
            selectedTab: current.selectedTab,
            hasMore: current.selectedTab == 1
                ? _allInvoices.length > pageSize
                : current.hasMore,
          ),
        );
      } else {
        emit(
          ContractsLoaded(
            contracts: _allContracts.take(pageSize).toList(),
            invoices: _allInvoices.take(pageSize).toList(),
            selectedTab: 1,
            hasMore: _allInvoices.length > pageSize,
          ),
        );
      }

      event.completer.complete(createdInvoice);
    } catch (e, stackTrace) {
      event.completer.completeError(e, stackTrace);

      if (state is! ContractsLoaded) {
        emit(ContractsError(e.toString()));
      }
    }
  }

  // LOAD MORE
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

      final allItems = current.selectedTab == 0 ? _allContracts : _allInvoices;

      final currentItems = current.selectedTab == 0
          ? current.contracts
          : current.invoices;

      // Load More bosilganda qolgan barcha yozuvlarni bir martada ko'rsatish.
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
    }
  }

  // TAB ALMASHTIRISH
  void _onChangeTab(ChangeContractsTab event, Emitter<ContractsState> emit) {
    final current = state;

    if (current is! ContractsLoaded) return;

    final items = event.tabIndex == 0 ? _allContracts : _allInvoices;

    final currentItems = items.take(pageSize).toList();

    emit(
      current.copyWith(
        selectedTab: event.tabIndex,
        contracts: event.tabIndex == 0 ? currentItems : current.contracts,
        invoices: event.tabIndex == 1 ? currentItems : current.invoices,
        isLoadingMore: false,
        hasMore: currentItems.length < items.length,
      ),
    );
  }

  // CONTRACTNI ILOVADAN YASHIRISH
  Future<void> _onDeleteContract(
    DeleteContract event,
    Emitter<ContractsState> emit,
  ) async {
    try {
      // ID ni telefonda saqlash
      await DeletedSmsStorage.deleteSms(event.id);

      // Umumiy ro'yxatdan olib tashlash
      _allContracts.removeWhere(
        (item) => item['id'].toString() == event.id.toString(),
      );

      final current = state;

      if (current is ContractsLoaded) {
        emit(
          current.copyWith(
            contracts: _allContracts.take(current.contracts.length).toList(),
            hasMore: _allContracts.length > current.contracts.length,
          ),
        );
      }
    } catch (e) {
      // Xatolik yuz bersa, ro'yxat o'zgarmaydi
    }
  }
}
