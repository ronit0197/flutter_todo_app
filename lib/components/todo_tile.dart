import 'package:flutter/material.dart';

class TodoTile extends StatelessWidget {
  final String title;
  final String todaysDate;
  final bool isDone;
  final Function(bool?)? onChanged;

  const TodoTile({
    super.key,
    required this.title,
    required this.todaysDate,
    required this.isDone,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.orange[300],
        borderRadius: BorderRadius.circular(8.0),
      ),
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 5.0),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            decoration: isDone ? TextDecoration.lineThrough : null,
            color: isDone ? Colors.grey[600] : Colors.black,
          ),
        ),
        subtitle: Row(
          children: [
            const Icon(Icons.calendar_today, size: 14, color: Colors.white70),
            const SizedBox(width: 4),
            Text(
              todaysDate,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        trailing: Checkbox(
          value: isDone,
          onChanged: onChanged,
          activeColor: Colors.orange[500],
          checkColor: Colors.white,
        ),
      ),
    );
  }
}
