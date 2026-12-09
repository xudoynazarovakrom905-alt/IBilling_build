import 'filter_config.dart';
import 'filter_result.dart';

class AppFilter {
  // STATUS VA SANA BO'YICHA UMUMIY FILTRLASH
  static List<Map<String, dynamic>> apply({
    required List<Map<String, dynamic>> data,
    required FilterConfig config,
    required FilterResult result,
    required String statusKey,
    required String dateKey,
  }) {
    return data.where((item) {
      // STATUS BO'YICHA
      if (config.enableStatusFilter && result.hasStatusFilter) {
        final itemStatus = item[statusKey]?.toString();

        if (!result.statuses.contains(itemStatus)) {
          return false;
        }
      }

      // SANA BO'YICHA
      if (config.enableDateFilter && result.hasDateFilter) {
        final itemDateValue = item[dateKey];

        if (itemDateValue == null) return false;

        final itemDate = DateTime.tryParse(itemDateValue.toString());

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

  // BIR NECHTA STATUS BO'YICHA FILTRLASH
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
