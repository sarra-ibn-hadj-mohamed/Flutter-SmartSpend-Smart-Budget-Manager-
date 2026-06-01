import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'budget_provider.dart';
import 'stats_provider.dart';
import 'transaction_provider.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isLoggedIn => user != null;

  AuthState copyWith({UserModel? user, bool? isLoading, String? error}) {
    return AuthState(
      user:      user      ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error:     error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;
  AuthNotifier(this._ref) : super(const AuthState());

  // Recharger toutes les données après connexion
  void _reloadAllData() {
    _ref.read(budgetProvider.notifier).loadBudgetStatus();
    _ref.read(statsProvider.notifier).loadAll();
    _ref.read(transactionProvider.notifier).loadTransactions();
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await ApiService.register(name, email, password);
      await StorageService.saveToken(data['access_token']);
      state = state.copyWith(
        isLoading: false,
        user: UserModel.fromJson(data['user']),
      );
      _reloadAllData();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _extractError(e));
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await ApiService.login(email, password);
      await StorageService.saveToken(data['access_token']);
      state = state.copyWith(
        isLoading: false,
        user: UserModel.fromJson(data['user']),
      );
      // ✅ Recharger toutes les données depuis la base SQLite
      _reloadAllData();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _extractError(e));
      return false;
    }
  }

  Future<void> logout() async {
    await StorageService.deleteToken();
    state = const AuthState();
  }

  String _extractError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('email')) return 'Email déjà utilisé ou invalide.';
    if (msg.contains('401')) return 'Email ou mot de passe incorrect.';
    if (msg.contains('409')) return 'Email déjà utilisé.';
    return 'Erreur de connexion. Vérifiez votre réseau.';
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);
