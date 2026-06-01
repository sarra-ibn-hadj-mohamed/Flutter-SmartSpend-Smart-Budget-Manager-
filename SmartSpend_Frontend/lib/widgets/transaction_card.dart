import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_theme.dart';

// Carte d'une transaction dans la liste
class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onDelete;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.isExpense;
    final emoji = AppConstants.categoryEmoji[transaction.category] ?? '📦';

    return Dismissible(
      key: Key(transaction.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppTheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        // Dialog de confirmation avant suppression
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Supprimer ?'),
            content: Text('Supprimer "${transaction.label}" ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: AppTheme.error),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Card(
        child: ListTile(
          // Emoji de la catégorie
          leading: CircleAvatar(
            backgroundColor: isExpense
                ? AppTheme.error.withValues(alpha: 0.1)
                : AppTheme.secondary.withValues(alpha: 0.1),
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  transaction.label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Badge rouge si anomalie
              if (transaction.isAnomaly)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.error,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '⚠️ Anomalie',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
            ],
          ),
          subtitle: Text(
            '${transaction.category}  •  ${transaction.date}',
            style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
          ),
          trailing: Text(
            '${isExpense ? '-' : '+'}${transaction.amount.toStringAsFixed(1)} TND',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: isExpense ? AppTheme.error : AppTheme.secondary,
            ),
          ),
        ),
      ),
    );
  }
}
