import 'filter_config.dart';
import 'filter_result.dart';

class AppFilter {
  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim();
    if (text.isEmpty) return null;

    // dd.MM.yyyy format
    final parts = text.split('.');
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        return DateTime.tryParse(
          '${year.toString().padLeft(4, '0')}-'
          '${month.toString().padLeft(2, '0')}-'
          '${day.toString().padLeft(2, '0')}',
        );
      }
    }

    // ISO format
    return DateTime.tryParse(text);
  }

  static List<Map<String, dynamic>> apply({
    required List<Map<String, dynamic>> data,
    required FilterConfig config,
    required FilterResult result,
    required String statusKey,
    required String dateKey,
  }) {
    return data.where((item) {
      // STATUS FILTER
      if (config.enableStatusFilter && result.hasStatusFilter) {
        final itemStatus = item[statusKey]?.toString().trim().toLowerCase();

        final selectedStatuses = result.statuses
            .map((status) => status.trim().toLowerCase())
            .toList();

        if (!selectedStatuses.contains(itemStatus)) {
          return false;
        }
      }

      // DATE FILTER
      if (config.enableDateFilter && result.hasDateFilter) {
        final itemDate = _parseDate(item[dateKey]);

        if (itemDate == null) return false;

        final date = DateTime(itemDate.year, itemDate.month, itemDate.day);

        if (result.fromDate != null) {
          final from = DateTime(
            result.fromDate!.year,
            result.fromDate!.month,
            result.fromDate!.day,
          );

          if (date.isBefore(from)) return false;
        }

        if (result.toDate != null) {
          final to = DateTime(
            result.toDate!.year,
            result.toDate!.month,
            result.toDate!.day,
          );

          if (date.isAfter(to)) return false;
        }
      }

      return true;
    }).toList();
  }

  static List<Map<String, dynamic>> filterByStatuses({
    required List<Map<String, dynamic>> data,
    required String statusKey,
    required List<String> selectedStatuses,
  }) {
    return data.where((item) {
      return selectedStatuses.contains(item[statusKey]?.toString());
    }).toList();
  }
}
