import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/budget_provider.dart';
import '../../widgets/budget_progress_card.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_theme.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  final _globalCtrl = TextEditingController();
  final Map<String, TextEditingController> _catCtrls = {};
  bool _fieldsPopulated = false; // éviter de réécrire à chaque rebuild

  String get _currentMonth => DateTime.now().toString().substring(0, 7);

  @override
  void initState() {
    super.initState();
    for (final cat in AppConstants.categories) {
      _catCtrls[cat] = TextEditingController();
    }
    // Charger le budget depuis le backend
    Future.microtask(() async {
      await ref.read(budgetProvider.notifier).loadBudgetStatus();
      _populateFields(); // remplir les champs avec les valeurs existantes
    });
  }

  // ✅ Remplir les champs avec les données existantes de la base
  void _populateFields() {
    if (_fieldsPopulated) return;
    final status = ref.read(budgetProvider).status;
    if (status == null) return;

    // Budget global
    if (status.globalBudget > 0) {
      _globalCtrl.text = status.globalBudget.toStringAsFixed(0);
    }

    // Budgets par catégorie
    for (final cat in status.categories) {
      if (_catCtrls.containsKey(cat.category) && cat.limitAmount > 0) {
        _catCtrls[cat.category]!.text = cat.limitAmount.toStringAsFixed(0);
      }
    }

    _fieldsPopulated = true;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _globalCtrl.dispose();
    for (final c in _catCtrls.values) c.dispose();
    super.dispose();
  }

  Future<void> _saveGlobal() async {
    final amount = double.tryParse(_globalCtrl.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Montant invalide')));
      return;
    }
    final ok = await ref
        .read(budgetProvider.notifier)
        .setGlobalBudget(amount, _currentMonth);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✅ Budget global sauvegardé'),
          backgroundColor: AppTheme.secondary));
    }
  }

  Future<void> _saveCategories() async {
    final categories = <Map<String, dynamic>>[];
    for (final entry in _catCtrls.entries) {
      final amount = double.tryParse(entry.value.text);
      if (amount != null && amount > 0) {
        categories.add({'category': entry.key, 'limit_amount': amount});
      }
    }
    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entrez au moins un budget catégorie')));
      return;
    }
    final ok = await ref
        .read(budgetProvider.notifier)
        .setCategoryBudgets(categories, _currentMonth);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('✅ Budgets sauvegardés'),
          backgroundColor: AppTheme.secondary));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(budgetProvider);

    // Remplir les champs dès que le budget est chargé
    if (state.status != null && !_fieldsPopulated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _populateFields());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Budget — $_currentMonth'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              _fieldsPopulated = false;
              await ref.read(budgetProvider.notifier).loadBudgetStatus();
              _populateFields();
            },
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                _fieldsPopulated = false;
                await ref.read(budgetProvider.notifier).loadBudgetStatus();
                _populateFields();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Budget Global ──
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('💰 Budget Global du Mois',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            if (state.status != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _budgetChip('Budget',
                                      '${state.status!.globalBudget.toStringAsFixed(0)} TND',
                                      AppTheme.primary),
                                  _budgetChip('Dépensé',
                                      '${state.status!.totalSpent.toStringAsFixed(0)} TND',
                                      AppTheme.error),
                                  _budgetChip(
                                      'Restant',
                                      '${state.status!.remaining.toStringAsFixed(0)} TND',
                                      state.status!.remaining >= 0
                                          ? AppTheme.secondary
                                          : AppTheme.error),
                                ],
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _globalCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    decoration: InputDecoration(
                                      hintText: 'Nouveau budget global',
                                      suffixText: 'TND',
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: _saveGlobal,
                                  style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(70, 52)),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Budget par Catégorie ──
                    const Text('📊 Budget par Catégorie',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text(
                        'Définissez un plafond pour chaque catégorie',
                        style: TextStyle(
                            color: AppTheme.textGrey, fontSize: 13)),
                    const SizedBox(height: 12),

                    ...AppConstants.categories.map((cat) {
                      final emoji =
                          AppConstants.categoryEmoji[cat] ?? '📦';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 130,
                              child: Text('$emoji $cat',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500)),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _catCtrls[cat],
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                decoration: InputDecoration(
                                  hintText: '0',
                                  suffixText: 'TND',
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _saveCategories,
                      child: const Text(
                          'Sauvegarder les budgets par catégorie'),
                    ),
                    const SizedBox(height: 24),

                    // ── État actuel ──
                    if (state.status != null &&
                        state.status!.categories.isNotEmpty) ...[
                      const Text('📈 État actuel du mois',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...state.status!.categories
                          .map((cat) => BudgetProgressCard(category: cat)),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _budgetChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.textGrey, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
      ],
    );
  }
}
