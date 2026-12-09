import 'package:flutter/material.dart';
import 'package:ibilling/filter/filter_config.dart';
import 'package:ibilling/filter/filter_result.dart';

class FilterWidget extends StatefulWidget {
  final FilterConfig config;
  final FilterResult? initialResult;

  const FilterWidget({super.key, required this.config, this.initialResult});

  @override
  State<FilterWidget> createState() => _FilterWidgetState();
}

class _FilterWidgetState extends State<FilterWidget> {
  late List<String> selectedStatuses;
  DateTime? fromDate;
  DateTime? toDate;

  static const Color accentColor = Color.fromRGBO(22, 127, 112, 1);

  @override
  void initState() {
    super.initState();

    selectedStatuses = List.from(widget.initialResult?.statuses ?? []);

    fromDate = widget.initialResult?.fromDate;
    toDate = widget.initialResult?.toDate;
  }

  Future<void> selectDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom
          ? (fromDate ?? DateTime.now())
          : (toDate ?? fromDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: accentColor,
              surface: Color.fromRGBO(30, 30, 30, 1),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          fromDate = picked;
        } else {
          toDate = picked;
        }
      });
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return '';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  Widget statusCheckbox(String title) {
    final selected = selectedStatuses.contains(title);

    return Row(
      children: [
        SizedBox(
          width: 18,
          height: 18,
          child: Checkbox(
            value: selected,
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  selectedStatuses.add(title);
                } else {
                  selectedStatuses.remove(title);
                }
              });
            },
            activeColor: accentColor,
            checkColor: Colors.white,
            side: const BorderSide(
              color: Color.fromRGBO(90, 90, 90, 1),
              width: 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: selected
                  ? Colors.white
                  : const Color.fromRGBO(120, 120, 120, 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget dateField(String title, DateTime? date, bool isFrom) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => selectDate(isFrom),
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(40, 40, 42, 1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      date == null ? '' : formatDate(date),
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_month,
                    color: Colors.white,
                    size: 12,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void applyFilters() {
    if (fromDate != null && toDate != null && fromDate!.isAfter(toDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("From sanasi To sanasidan keyin bo'lishi mumkin emas"),
        ),
      );
      return;
    }

    final result = FilterResult(
      statuses: List<String>.from(selectedStatuses),
      fromDate: fromDate,
      toDate: toDate,
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final statuses = widget.config.statuses;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Filters',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                ],
              ),
            ),

            if (widget.config.enableStatusFilter) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status',
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                    const SizedBox(height: 10),
                    for (int i = 0; i < statuses.length; i += 2) ...[
                      Row(
                        children: [
                          Expanded(child: statusCheckbox(statuses[i])),
                          if (i + 1 < statuses.length)
                            Expanded(child: statusCheckbox(statuses[i + 1])),
                        ],
                      ),
                      if (i + 2 < statuses.length) const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (widget.config.enableDateFilter)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Date',
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        dateField('From', fromDate, true),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            '-',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        dateField('To', toDate, false),
                      ],
                    ),
                  ],
                ),
              ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedStatuses.clear();
                            fromDate = null;
                            toDate = null;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(0, 55, 49, 1),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: accentColor, fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton(
                        onPressed: applyFilters,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        child: const Text(
                          'Apply Filters',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
