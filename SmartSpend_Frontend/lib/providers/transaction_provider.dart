import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';
import 'notification_provider.dart';
import 'budget_provider.dart';

class TransactionState {
  final List<TransactionModel> transactions;
  final bool isLoading;
  final String? error;

  const TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
  });

  TransactionState copyWith({
    List<TransactionModel>? transactions,
    bool? isLoading,
    String? error,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading:    isLoading    ?? this.isLoading,
      error:        error,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  final Ref _ref;
  TransactionNotifier(this._ref) : super(const TransactionState());

  Future<void> loadTransactions({String? month}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await ApiService.getTransactions(month: month);
      final list = data.map((e) => TransactionModel.fromJson(e)).toList();
      state = state.copyWith(isLoading: false, transactions: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Erreur de chargement');
    }
  }

  Future<bool> addTransaction({
    required String label,
    required double amount,
    required String type,
    required String date,
    String? category,
  }) async {
    try {
      final data = await ApiService.addTransaction(
        label: label, amount: amount, type: type, date: date, category: category,
      );
      final newTx = TransactionModel.fromJson(data['transaction']);
      state = state.copyWith(transactions: [newTx, ...state.transactions]);

      if (type == 'expense') {
        // Vérifier budget catégorie
        await _checkCategoryBudget(newTx.category, date.substring(0, 7));
        // Vérifier budget global
        await _checkGlobalBudget(date.substring(0, 7));
      }
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de l\'ajout');
      return false;
    }
  }

  Future<bool> updateTransaction({
    required int id,
    required String label,
    required double amount,
    required String type,
    required String category,
    required String date,
  }) async {
    try {
      final data = await ApiService.updateTransaction(
        id: id, label: label, amount: amount,
        type: type, category: category, date: date,
      );
      final updated = TransactionModel.fromJson(data);
      state = state.copyWith(
        transactions: state.transactions.map((t) => t.id == id ? updated : t).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la modification');
      return false;
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await ApiService.deleteTransaction(id);
      state = state.copyWith(
        transactions: state.transactions.where((t) => t.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la suppression');
    }
  }

  // Vérifier dépassement budget par catégorie (orange/rouge)
  Future<void> _checkCategoryBudget(String category, String month) async {
    try {
      final result = await ApiService.checkBudget(category, month);
      final isWarning  = result['is_warning']  ?? false;
      final isExceeded = result['is_exceeded'] ?? false;
      final spent      = (result['spent']      ?? 0).toDouble();
      final limit      = (result['limit']      ?? 0).toDouble();
      final percentage = (result['percentage'] ?? 0).toDouble();

      if (isWarning || isExceeded) {
        _ref.read(notificationProvider.notifier).addAlert(
          category: category, spent: spent, limit: limit,
          percentage: percentage, isExceeded: isExceeded,
        );
      }
    } catch (_) {}
  }

  // ✅ Vérifier si total dépenses > budget global (vert)
  Future<void> _checkGlobalBudget(String month) async {
    try {
      final status = await ApiService.getBudgetStatus(month: month);
      final totalSpent   = (status['total_spent']   ?? 0).toDouble();
      final globalBudget = (status['global_budget'] ?? 0).toDouble();

      if (globalBudget > 0 && totalSpent > globalBudget) {
        _ref.read(notificationProvider.notifier).addGlobalBudgetAlert(
          totalSpent:    totalSpent,
          globalBudget:  globalBudget,
        );
        // Recharger le budget provider
        _ref.read(budgetProvider.notifier).loadBudgetStatus(month: month);
      }
    } catch (_) {}
  }

  Future<Map<String, dynamic>> classify(String label) async {
    try {
      return await ApiService.classifyTransaction(label);
    } catch (e) {
      return {'category': 'Divers', 'confidence': 0.5};
    }
  }
}

final transactionProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>(
  (ref) => TransactionNotifier(ref),
);
