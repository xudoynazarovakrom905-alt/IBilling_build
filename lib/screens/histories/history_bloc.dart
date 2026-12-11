import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ibilling/filter/app_filter.dart';
import 'package:ibilling/filter/filter_config.dart';
import 'package:ibilling/filter/filter_result.dart';
import 'package:ibilling/services/api_service.dart';

import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final ApiService apiService = ApiService();

  List<Map<String, dynamic>> _allHistory = [];

  List<String> _selectedStatuses = [];
  DateTime? _fromDate;
  DateTime? _toDate;

  static const FilterConfig _filterConfig = FilterConfig(
    statuses: ['Paid', 'In process', 'Rejected by IQ', 'Rejected by Payme'],
  );

  HistoryBloc() : super(HistoryInitial()) {
    on<LoadHistory>(_loadHistory);
    on<ChangeHistoryFilter>(_changeHistoryFilter);
  }

  // HISTORY MA'LUMOTLARINI YUKLASH
  Future<void> _loadHistory(
    LoadHistory event,
    Emitter<HistoryState> emit,
  ) async {
    emit(HistoryLoading());

    try {
      final results = await Future.wait([
        apiService.getContracts(),
        apiService.getInvoices(),
      ]);

      final contracts = results[0];
      final invoices = results[1];

      _allHistory = contracts.map((contract) {
        final contractData = Map<String, dynamic>.from(contract);

        final contractNumber = contractData['number'];

        final relatedInvoice = invoices.firstWhere(
          (invoice) =>
              invoice['contractNumber']?.toString() ==
              contractNumber?.toString(),
          orElse: () => <String, dynamic>{},
        );

        return {
          'number': contractData['number'] ?? '',
          'status': contractData['status'] ?? '',
          'fish': contractData['fish'] ?? '',
          'amount': contractData['amount'] ?? '',
          'invoice': relatedInvoice['number'] ?? '',
          'invoices': contractData['invoices'] ?? 0,
          'date': contractData['date'] ?? '',
        };
      }).toList();

      _applyFilters(emit);
    } catch (e) {
      emit(HistoryError(e.toString(), message: e.toString()));
    }
  }

  // FILTER NATIJASINI QABUL QILISH
  void _changeHistoryFilter(
    ChangeHistoryFilter event,
    Emitter<HistoryState> emit,
  ) {
    _selectedStatuses = List<String>.from(event.statuses);
    _fromDate = event.fromDate;
    _toDate = event.toDate;

    _applyFilters(emit);
  }

  // FILTERLARNI KARTALARGA QO'LLASH
  void _applyFilters(Emitter<HistoryState> emit) {
    final result = FilterResult(
      statuses: _selectedStatuses,
      fromDate: _fromDate,
      toDate: _toDate,
    );

    final filteredHistory = AppFilter.apply(
      data: _allHistory,
      config: _filterConfig,
      result: result,
      statusKey: 'status',
      dateKey: 'date',
    );

    emit(
      HistoryLoaded(
        allHistory: List<Map<String, dynamic>>.from(_allHistory),
        filteredHistory: filteredHistory,
        selectedStatuses: List<String>.from(_selectedStatuses),
        fromDate: _fromDate,
        toDate: _toDate,
      ),
    );
  }
}
