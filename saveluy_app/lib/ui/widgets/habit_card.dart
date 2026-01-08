import 'package:flutter/material.dart';
import '../../models/habit.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;


  const HabitCard({
    super.key,
    required this.habit,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: _HabitThumb(habit: habit),
        title: Text(
          habit.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(habit.quickLogText),
            const SizedBox(height: 4),
            Text(
              habit.categoryName ?? habit.type.label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (value) {
            if (value == 'edit') onEdit?.call();
            if (value == 'delete') onDelete?.call();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 18),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 18, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitThumb extends StatelessWidget {
  final Habit habit;
  const _HabitThumb({required this.habit});

  String _imagePathForHabit(Habit h) {
    final name = h.name.toLowerCase();
    if (name.contains('coffee')) return 'assets/images/coffee.png';
    if (name.contains('home cooked') || name.contains('meal')) return 'assets/images/homeCookMeal.png';
    if (name.contains('online shopping')) return 'assets/images/onlineShopping.png';
    if (name.contains('saving')) return 'assets/images/pigBank.png';
    if (name.contains('snack')) return 'assets/images/snacks.png';
    return 'assets/images/categories/A_piggy_bank.png';
  }

  @override
  Widget build(BuildContext context) {
    final path = _imagePathForHabit(habit);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 40,
        height: 40,
        color: Colors.grey.shade100,
        child: Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
