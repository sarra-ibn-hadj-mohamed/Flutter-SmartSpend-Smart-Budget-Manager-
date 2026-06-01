import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_theme.dart';

// Carte de progression du budget par catégorie
class BudgetProgressCard extends StatelessWidget {
  final BudgetCategoryModel category;

  const BudgetProgressCard({super.key, required this.category});

  // Couleur selon le % consommé
  Color get _color {
    if (category.isExceeded) return AppTheme.error;
    if (category.isWarning)  return AppTheme.warning;
    return AppTheme.secondary;
  }

  @override
  Widget build(BuildContext context) {
    final emoji = AppConstants.categoryEmoji[category.category] ?? '📦';
    final progress = (category.percentage / 100).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre + montants
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$emoji ${category.category}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  '${category.spent.toStringAsFixed(0)} / ${category.limitAmount.toStringAsFixed(0)} TND',
                  style: TextStyle(
                    color: _color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Barre de progression colorée
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(_color),
              ),
            ),
            const SizedBox(height: 6),

            // % affiché
            Text(
              '${category.percentage.toStringAsFixed(1)}% consommé',
              style: TextStyle(color: _color, fontSize: 12),
            ),

            // Message d'alerte si dépassement
            if (category.isExceeded)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '🚨 Budget dépassé !',
                  style: TextStyle(color: AppTheme.error, fontSize: 12),
                ),
              ),
            if (category.isWarning && !category.isExceeded)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '⚠️ Approche de la limite',
                  style: TextStyle(color: AppTheme.warning, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
