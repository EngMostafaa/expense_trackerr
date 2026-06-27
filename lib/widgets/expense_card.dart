// lib/widgets/expense_card.dart

import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../utils/helpers.dart';

class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelectMode;
  final bool isSelected;

  const ExpenseCard({
    super.key,
    required this.expense,
    this.onTap,
    this.onLongPress,
    this.isSelectMode = false,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: isSelectMode
            ? Checkbox(
                value: isSelected,
                onChanged: (_) => onTap?.call(),
                activeColor: expense.category.color,
              )
            : CircleAvatar(
                backgroundColor: expense.category.color.withOpacity(0.2),
                child: Icon(
                  expense.category.icon,
                  color: expense.category.color,
                ),
              ),
        title: Text(
          expense.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isSelected ? expense.category.color : null,
          ),
        ),
        subtitle: Text(
          '${expense.category.displayName} • ${Helpers.formatDate(expense.date)}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: Text(
          Helpers.formatCurrency(expense.amount),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: expense.amount > 0 ? Colors.red : Colors.green,
          ),
        ),
        selected: isSelected,
        selectedTileColor: expense.category.color.withOpacity(0.1),
      ),
    );
  }
}
