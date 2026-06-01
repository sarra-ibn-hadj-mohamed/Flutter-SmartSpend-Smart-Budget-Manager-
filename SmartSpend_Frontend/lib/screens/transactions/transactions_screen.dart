import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';
import 'edit_transaction_screen.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        ref.read(transactionProvider.notifier).loadTransactions());
  }

  void _openEdit(TransactionModel tx) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditTransactionScreen(transaction: tx)),
    ).then((_) => ref.read(transactionProvider.notifier).loadTransactions());
  }

  Future<void> _confirmDelete(TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text('Supprimer "${tx.label}" (${tx.amount.toStringAsFixed(1)} TND) ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error, minimumSize: const Size(80, 36)),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(transactionProvider.notifier).deleteTransaction(tx.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('🗑️ Transaction supprimée'),
              backgroundColor: AppTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(transactionProvider.notifier).loadTransactions(),
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.transactions.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: () =>
                      ref.read(transactionProvider.notifier).loadTransactions(),
                  child: ListView.builder(
                    itemCount: state.transactions.length,
                    itemBuilder: (ctx, i) =>
                        _buildCard(state.transactions[i]),
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-transaction'),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildCard(TransactionModel tx) {
    final emoji = AppConstants.categoryEmoji[tx.category] ?? '📦';
    final isExpense = tx.isExpense;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Avatar emoji
            CircleAvatar(
              backgroundColor: isExpense
                  ? AppTheme.error.withValues(alpha: 0.1)
                  : AppTheme.secondary.withValues(alpha: 0.1),
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),

            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(tx.label,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (tx.isAnomaly)
                        const Text('⚠️', style: TextStyle(fontSize: 14)),
                    ],
                  ),
                  Text('${tx.category}  •  ${tx.date}',
                      style: const TextStyle(
                          color: AppTheme.textGrey, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Montant
            Text(
              '${isExpense ? '-' : '+'}${tx.amount.toStringAsFixed(1)} TND',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isExpense ? AppTheme.error : AppTheme.secondary,
              ),
            ),
            const SizedBox(width: 4),

            // Boutons modifier + supprimer
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ✏️ Modifier
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      size: 18, color: AppTheme.primary),
                  onPressed: () => _openEdit(tx),
                  tooltip: 'Modifier',
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                // 🗑️ Supprimer
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      size: 18, color: AppTheme.error),
                  onPressed: () => _confirmDelete(tx),
                  tooltip: 'Supprimer',
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 80, color: AppTheme.textGrey),
          SizedBox(height: 16),
          Text('Aucune transaction',
              style: TextStyle(fontSize: 18, color: AppTheme.textGrey)),
          SizedBox(height: 8),
          Text('Appuyez sur + pour ajouter votre première dépense',
              style: TextStyle(color: AppTheme.textGrey),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
