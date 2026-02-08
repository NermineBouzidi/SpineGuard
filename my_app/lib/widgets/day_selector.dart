import 'package:flutter/material.dart';

class DaySelector extends StatelessWidget {
  const DaySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;

    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final isToday = today == index + 1;

        return Container(
          width: 42,
          height: 60,
          decoration: BoxDecoration(
            color: isToday ? const Color(0xFF8B5CF6) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(14),
            boxShadow: isToday
                ? [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              days[index],
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isToday ? Colors.white : Colors.grey.shade700,
              ),
            ),
          ),
        );
      }),
    );
  }
}
