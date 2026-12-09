import 'package:flutter_bloc/flutter_bloc.dart';

import 'history_event.dart';
import 'history_state.dart';
import 'package:ibilling/services/api_service.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final ApiService apiService = ApiService();

  HistoryBloc() : super(HistoryInitial()) {
    on<LoadHistory>(_loadHistory);
    on<ChangeHistoryFilter>(_changeHistoryFilter);
  }

  List<Map<String, dynamic>> _allHistory = [];

  // Tanlangan filterlar
  List<String> _selectedStatuses = [];
  DateTime? _fromDate;
  DateTime? _toDate;

  // HISTORY API'DAN YUKLASH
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

        // Contractga tegishli invoice topish
        final relatedInvoice = invoices.firstWhere(
          (invoice) =>
              invoice['number'].toString() ==
              contractData['contractNumber'].toString(),
          orElse: () => <String, dynamic>{},
        );

        return {
          'number': contractData['contractNumber'] ?? '',
          'status': contractData['status'] ?? '',
          'fish': relatedInvoice['fish'] ?? '',
          'amount': contractData['amount'] ?? '',
          'invoice': contractData['number'] ?? '',
          'invoices': relatedInvoice['invoices'] ?? 0,
          'date': contractData['date'] ?? '',
        };
      }).toList();

      _applyFilters(emit);
    } catch (e) {
      emit(HistoryError(e.toString(), message: ''));
    }
  }

  // FILTER O'ZGARISHI
  void _changeHistoryFilter(
    ChangeHistoryFilter event,
    Emitter<HistoryState> emit,
  ) {
    _selectedStatuses = event.statuses;
    _fromDate = event.fromDate;
    _toDate = event.toDate;

    _applyFilters(emit);
  }

  // FILTER LOGIKASI
  void _applyFilters(Emitter<HistoryState> emit) {
    final filteredHistory = _allHistory.where((item) {
      final status = item['status']?.toString() ?? '';

      // STATUS FILTER
      if (_selectedStatuses.isNotEmpty && !_selectedStatuses.contains(status)) {
        return false;
      }

      // DATE FILTER
      final date = _parseDate(item['date']?.toString() ?? '');

      if (date == null) return false;

      if (_fromDate != null) {
        final start = DateTime(
          _fromDate!.year,
          _fromDate!.month,
          _fromDate!.day,
        );

        if (date.isBefore(start)) return false;
      }

      if (_toDate != null) {
        final end = DateTime(
          _toDate!.year,
          _toDate!.month,
          _toDate!.day,
          23,
          59,
          59,
        );

        if (date.isAfter(end)) return false;
      }

      return true;
    }).toList();

    emit(
      HistoryLoaded(
        allHistory: _allHistory,
        filteredHistory: filteredHistory,
        selectedStatuses: List.from(_selectedStatuses),
        fromDate: _fromDate,
        toDate: _toDate,
      ),
    );
  }

  // SANANI O'QISH
  DateTime? _parseDate(String value) {
    try {
      if (value.contains('.')) {
        final parts = value.split('.');

        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }

      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }
}
