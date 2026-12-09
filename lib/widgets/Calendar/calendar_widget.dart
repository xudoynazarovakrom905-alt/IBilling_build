import 'package:flutter/material.dart';

class CalendarWidget extends StatefulWidget {
  const CalendarWidget({super.key});

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  DateTime selectedDate = DateTime.now();

  final List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final List<String> weekDays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

  void previousMonth() {
    setState(() {
      final newMonth = DateTime(selectedDate.year, selectedDate.month - 1, 1);

      final lastDay = DateTime(newMonth.year, newMonth.month + 1, 0).day;

      selectedDate = DateTime(
        newMonth.year,
        newMonth.month,
        selectedDate.day > lastDay ? lastDay : selectedDate.day,
      );
    });
  }

  void nextMonth() {
    setState(() {
      final newMonth = DateTime(selectedDate.year, selectedDate.month + 1, 1);

      final lastDay = DateTime(newMonth.year, newMonth.month + 1, 0).day;

      selectedDate = DateTime(
        newMonth.year,
        newMonth.month,
        selectedDate.day > lastDay ? lastDay : selectedDate.day,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final weekStart = selectedDate.subtract(
      Duration(days: selectedDate.weekday - 1),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color.fromRGBO(32, 32, 35, 1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${months[selectedDate.month - 1]}, ${selectedDate.year}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: previousMonth,
                    icon: const Icon(
                      Icons.chevron_left,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    onPressed: nextMonth,
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: List.generate(6, (index) {
              final date = weekStart.add(Duration(days: index));

              final isSelected =
                  date.year == selectedDate.year &&
                  date.month == selectedDate.month &&
                  date.day == selectedDate.day;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedDate = date;
                    });
                  },
                  child: Container(
                    height: 72,
                   margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color.fromRGBO(0, 179, 164, 1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          weekDays[index],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color.fromRGBO(133, 133, 138, 1),
                          ),
                        ),

                        const SizedBox(height: 7),

                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : const Color.fromRGBO(160, 160, 165, 1),
                          ),
                        ),

                        const SizedBox(height: 5),

                        Container(
                          width: 17,
                          height: 2,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : const Color.fromRGBO(119, 119, 124, 1),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
