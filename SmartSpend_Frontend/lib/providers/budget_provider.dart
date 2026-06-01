import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/budget_model.dart';
import '../services/api_service.dart';

class BudgetState {
  final BudgetStatusModel? status;
  final bool isLoading;
  final String? error;

  const BudgetState({this.status, this.isLoading = false, this.error});

  BudgetState copyWith({BudgetStatusModel? status, bool? isLoading, String? error}) {
    return BudgetState(
      status:    status    ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      error:     error,
    );
  }
}

class BudgetNotifier extends StateNotifier<BudgetState> {
  BudgetNotifier() : super(const BudgetState());

  Future<void> loadBudgetStatus({String? month}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await ApiService.getBudgetStatus(month: month);
      // S'assurer que global_budget existe toujours dans la réponse
      final safeData = {
        'month':        data['month'] ?? '',
        'global_budget': (data['global_budget'] ?? 0).toDouble(),
        'total_spent':   (data['total_spent']   ?? 0).toDouble(),
        'remaining':     (data['remaining']     ?? 0).toDouble(),
        'categories':    data['categories']     ?? [],
      };
      state = state.copyWith(
        isLoading: false,
        status: BudgetStatusModel.fromJson(safeData),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Erreur de chargement');
    }
  }

  Future<bool> setGlobalBudget(double amount, String month) async {
    try {
      await ApiService.setGlobalBudget(amount, month);
      await loadBudgetStatus(month: month);
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la sauvegarde');
      return false;
    }
  }

  Future<bool> setCategoryBudgets(List<Map<String, dynamic>> categories, String month) async {
    try {
      await ApiService.setCategoryBudgets(categories, month);
      await loadBudgetStatus(month: month);
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la sauvegarde');
      return false;
    }
  }
}

final budgetProvider = StateNotifierProvider<BudgetNotifier, BudgetState>(
  (ref) => BudgetNotifier(),
);
