import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ibilling/app_images.dart';
import 'package:ibilling/filter/filter_config.dart';
import 'package:ibilling/filter/filter_result.dart';
import 'package:ibilling/screens/contracts/home/the_most_top_design.dart';
import 'package:ibilling/screens/histories/history_bloc.dart';
import 'package:ibilling/screens/histories/history_event.dart';
import 'package:ibilling/screens/histories/history_state.dart';
import 'package:ibilling/utils/date_formatter.dart';
import 'package:ibilling/widgets/filter_widget.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final Color backgroundColor = const Color.fromRGBO(20, 20, 22, 1);
  final Color cardColor = const Color.fromRGBO(42, 42, 45, 1);
  final Color greyColor = const Color.fromRGBO(150, 150, 150, 1);

  String fromDate = '16.02.2021';
  String toDate = 'To';

  @override
  void initState() {
    super.initState();
    context.read<HistoryBloc>().add(LoadHistory());
  }

  // UNIVERSAL FILTER OYNASINI OCHISH

  Future<void> openFilter() async {
    final currentState = context.read<HistoryBloc>().state;

    final initialResult = currentState is HistoryLoaded
        ? FilterResult(
            statuses: currentState.selectedStatuses,
            fromDate: currentState.fromDate,
            toDate: currentState.toDate,
          )
        : null;

    final result = await Navigator.of(context).push<FilterResult>(
      MaterialPageRoute(
        builder: (_) => FilterWidget(
          config: const FilterConfig(
            statuses: [
              'Paid',
              'In process',
              'Rejected by IQ',
              'Rejected by Payme',
            ],
          ),
          initialResult: initialResult,
        ),
      ),
    );

    if (!mounted || result == null) return;

    context.read<HistoryBloc>().add(
      ChangeHistoryFilter(
        statuses: result.statuses,
        fromDate: result.fromDate,
        toDate: result.toDate,
      ),
    );
  }

  // SANA TANLASH
  Future<void> selectDate(bool isFrom) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2021, 2, 16),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(data: ThemeData.dark(), child: child!);
      },
    );

    if (selectedDate != null) {
      final formattedDate =
          '${selectedDate.day.toString().padLeft(2, '0')}.'
          '${selectedDate.month.toString().padLeft(2, '0')}.'
          '${selectedDate.year}';

      setState(() {
        if (isFrom) {
          fromDate = formattedDate;
        } else {
          toDate = formattedDate;
        }
      });

      final currentState = context.read<HistoryBloc>().state;

      final statuses = currentState is HistoryLoaded
          ? currentState.selectedStatuses
          : <String>[];

      DateTime? parseDate(String value) {
        if (value == 'To') return null;

        final parts = value.split('.');

        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }

      context.read<HistoryBloc>().add(
        ChangeHistoryFilter(
          statuses: statuses,
          fromDate: parseDate(fromDate),
          toDate: parseDate(toDate),
        ),
      );
    }
  }

  // STATUS RANGI
  Color getStatusColor(String status) {
    if (status == 'Paid') {
      return const Color.fromRGBO(22, 127, 112, 1);
    }

    if (status == 'In process') {
      return const Color.fromRGBO(253, 171, 42, 1);
    }

    return const Color.fromRGBO(248, 83, 121, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Column(
        children: [
          TheMostTopDesign(titles: 'History', onFilterTap: openFilter),

          // DATE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 7),
                Text('Date', style: TextStyle(color: greyColor, fontSize: 18)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: dateButton(fromDate, true)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7),
                      child: Text(
                        '-',
                        style: TextStyle(fontSize: 34, color: Colors.white),
                      ),
                    ),
                    Expanded(child: dateButton(toDate, false)),
                  ],
                ),
              ],
            ),
          ),

          // HISTORY LIST
          Expanded(
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) {
                if (state is HistoryLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color.fromRGBO(22, 127, 112, 1),
                    ),
                  );
                }

                if (state is HistoryError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                }

                if (state is HistoryLoaded) {
                  final history = state.filteredHistory;

                  if (history.isEmpty) {
                    return emptyHistory();
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 18,
                    ),
                    itemCount: history.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 16);
                    },
                    itemBuilder: (context, index) {
                      final item = history[index];

                      return historyCard({
                        'number': item['number']?.toString() ?? '',
                        'status': item['status']?.toString() ?? '',
                        'fish': item['fish']?.toString() ?? '',
                        'amount': item['amount']?.toString() ?? '',
                        'invoice': item['invoice']?.toString() ?? '',
                        'invoices': item['invoices']?.toString() ?? '',
                        'date': formatDate(item['date']),
                      });
                    },
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  // SANA TUGMASI
  Widget dateButton(String text, bool isFrom) {
    return GestureDetector(
      onTap: () => selectDate(isFrom),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: text == 'To' ? greyColor : Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
            SvgPicture.asset(AppImages.calendar, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // HISTORY CARD
  Widget historyCard(Map<String, dynamic> item) {
    final status = item['status']!;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.description,
                color: Color.fromRGBO(0, 167, 149, 1),
                size: 16,
              ),
              const SizedBox(width: 5),
              Text(
                '№ ${item['number']}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: getStatusColor(status).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: getStatusColor(status),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          detailRow('Fish:', item['fish']!),
          detailRow('Amount:', item['amount']!),
          detailRow('Last invoice:', '№ ${item['invoice']}'),

          Row(
            children: [
              const Text(
                'Number of invoices:',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(width: 4),
              Text(
                item['invoices']!,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const Spacer(),
              Text(
                item['date']!,
                style: TextStyle(color: greyColor, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CARD ICHIDAGI QATOR
  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color.fromRGBO(153, 153, 153, 1),
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // HISTORY BO'SH BO'LGANDA
  Widget emptyHistory() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.menu, color: Colors.grey, size: 24),
          ),
          const SizedBox(height: 10),
          Text(
            'No history for this period',
            style: TextStyle(color: greyColor, fontSize: 21),
          ),
        ],
      ),
    );
  }
}
