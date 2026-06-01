import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';

// État des statistiques
class StatsState {
  final Map<String, dynamic> summary;
  final List<Map<String, dynamic>> byCategory;
  final List<Map<String, dynamic>> monthly;
  final bool isLoading;

  const StatsState({
    this.summary    = const {},
    this.byCategory = const [],
    this.monthly    = const [],
    this.isLoading  = false,
  });

  StatsState copyWith({
    Map<String, dynamic>? summary,
    List<Map<String, dynamic>>? byCategory,
    List<Map<String, dynamic>>? monthly,
    bool? isLoading,
  }) {
    return StatsState(
      summary:    summary    ?? this.summary,
      byCategory: byCategory ?? this.byCategory,
      monthly:    monthly    ?? this.monthly,
      isLoading:  isLoading  ?? this.isLoading,
    );
  }
}

class StatsNotifier extends StateNotifier<StatsState> {
  StatsNotifier() : super(const StatsState());

  Future<void> loadAll({String? month}) async {
    state = state.copyWith(isLoading: true);
    try {
      final summary    = await ApiService.getSummary(month: month);
      final byCategory = await ApiService.getStatsByCategory(month: month);
      final monthly    = await ApiService.getMonthlyStats();

      state = state.copyWith(
        isLoading:  false,
        summary:    summary,
        byCategory: byCategory.cast<Map<String, dynamic>>(),
        monthly:    monthly.cast<Map<String, dynamic>>(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final statsProvider = StateNotifierProvider<StatsNotifier, StatsState>(
  (ref) => StatsNotifier(),
);
