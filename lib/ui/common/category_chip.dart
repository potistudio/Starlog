import 'package:flutter/material.dart';
import '../../data/database.dart';

/// カテゴリ選択用チップウィジェット
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  final ReviewType type;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? _getTypeColor(type).withAlpha(51)
              : Colors.grey.withAlpha(38),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _getTypeColor(type) : Colors.grey.withAlpha(76),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(type.icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              type.displayName,
              style: TextStyle(
                color: isSelected ? _getTypeColor(type) : Colors.grey[400],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(ReviewType type) {
    switch (type) {
      case ReviewType.overall:
        return Colors.amber;
      case ReviewType.event:
        return Colors.blue;
      case ReviewType.health:
        return Colors.green;
      case ReviewType.mental:
        return Colors.purple;
      case ReviewType.custom:
        return Colors.grey;
    }
  }
}
