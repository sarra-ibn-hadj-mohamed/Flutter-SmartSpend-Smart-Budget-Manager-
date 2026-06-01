import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/stats_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _loadAll() {
    ref.read(statsProvider.notifier).loadAll();
    ref.read(budgetProvider.notifier).loadBudgetStatus();
  }

  @override
  Widget build(BuildContext context) {
    final stats      = ref.watch(statsProvider);
    final budget     = ref.watch(budgetProvider);
    final auth       = ref.watch(authProvider);
    final notifCount = ref.watch(notificationProvider
        .select((n) => n.where((x) => !x.isRead).length));

    final income       = (stats.summary['income']   ?? 0).toDouble();
    final expenses     = (stats.summary['expenses'] ?? 0).toDouble();
    final globalBudget = budget.status?.globalBudget ?? 0.0;
    final balance      = globalBudget + income - expenses;

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour, ${auth.user?.name ?? ''} 👋'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  notifCount > 0 ? Icons.notifications : Icons.notifications_outlined,
                  color: notifCount > 0 ? AppTheme.warning : Colors.white,
                ),
                onPressed: () => context.push('/notifications'),
              ),
              if (notifCount > 0)
                Positioned(
                  right: 6, top: 6,
                  child: Container(
                    width: 18, height: 18,
                    decoration: const BoxDecoration(
                        color: AppTheme.error, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text('$notifCount',
                        style: const TextStyle(color: Colors.white,
                            fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadAll),
        ],
      ),
      body: (stats.isLoading || budget.isLoading)
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async => _loadAll(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMainCard(balance, globalBudget, income, expenses),
                    const SizedBox(height: 16),
                    if (budget.status != null) _buildBudgetAlerts(budget),
                    if (stats.byCategory.isNotEmpty) ...[
                      const Text('Dépenses par catégorie',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      _buildDonutChart(stats.byCategory),
                      const SizedBox(height: 16),
                    ],
                    if (budget.status != null && budget.status!.categories.isNotEmpty) ...[
                      const Text('Budget vs Dépenses par catégorie',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      _buildBudgetVsExpenses(budget),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMainCard(double balance, double globalBudget, double income, double expenses) {
    final isNegative = balance < 0;
    return Card(
      color: AppTheme.primary,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Solde du mois',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 6),
            Text(
              '${balance >= 0 ? '+' : ''}${balance.toStringAsFixed(2)} TND',
              style: TextStyle(
                color: isNegative ? Colors.red.shade200 : Colors.white,
                fontSize: 34, fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text('Budget + Revenus − Dépenses',
                style: TextStyle(color: Colors.white38, fontSize: 11)),
            const SizedBox(height: 16),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 16),
            Row(
              children: [
                _statBox(icon: Icons.account_balance_outlined,
                    label: 'Budget', value: '${globalBudget.toStringAsFixed(0)} TND',
                    color: const Color(0xFF90CAF9)),
                _verticalDivider(),
                _statBox(icon: Icons.arrow_upward,
                    label: 'Revenus', value: '${income.toStringAsFixed(0)} TND',
                    color: const Color(0xFFA5D6A7)),
                _verticalDivider(),
                _statBox(icon: Icons.arrow_downward,
                    label: 'Dépenses', value: '${expenses.toStringAsFixed(0)} TND',
                    color: const Color(0xFFEF9A9A)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox({required IconData icon, required String label,
      required String value, required Color color}) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
              textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _verticalDivider() => Container(
      height: 50, width: 1, color: Colors.white24,
      margin: const EdgeInsets.symmetric(horizontal: 8));

  Widget _buildBudgetAlerts(budgetState) {
    final alerts = budgetState.status!.categories
        .where((c) => c.isWarning || c.isExceeded).toList();
    if (alerts.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('⚠️ Alertes Budget',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...alerts.map((cat) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cat.isExceeded
                ? AppTheme.error.withValues(alpha: 0.1)
                : AppTheme.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cat.isExceeded ? AppTheme.error : AppTheme.warning),
          ),
          child: Row(
            children: [
              Text(cat.isExceeded ? '🚨' : '⚠️', style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cat.category, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      cat.isExceeded
                          ? 'Dépassé ! ${cat.spent.toStringAsFixed(0)} / ${cat.limitAmount.toStringAsFixed(0)} TND'
                          : '${cat.percentage.toStringAsFixed(0)}% — ${(cat.limitAmount - cat.spent).toStringAsFixed(0)} TND restants',
                      style: TextStyle(
                          color: cat.isExceeded ? AppTheme.error : AppTheme.warning,
                          fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text('${cat.percentage.toStringAsFixed(0)}%',
                  style: TextStyle(
                      color: cat.isExceeded ? AppTheme.error : AppTheme.warning,
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
        )),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDonutChart(List<Map<String, dynamic>> data) {
    final colors = [
      AppTheme.primary, AppTheme.secondary, AppTheme.warning, AppTheme.error,
      const Color(0xFF9B59B6), const Color(0xFF1ABC9C),
      const Color(0xFF3498DB), const Color(0xFFE67E22),
    ];
    final total = data.fold<double>(0, (s, e) => s + (e['total'] as num).toDouble());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(PieChartData(
                sections: data.asMap().entries.map((entry) {
                  final i = entry.key;
                  final val = (entry.value['total'] as num).toDouble();
                  final pct = total > 0 ? (val / total * 100) : 0;
                  return PieChartSectionData(
                    value: val, color: colors[i % colors.length],
                    title: '${pct.toStringAsFixed(0)}%',
                    titleStyle: const TextStyle(color: Colors.white,
                        fontSize: 11, fontWeight: FontWeight.bold),
                    radius: 65,
                  );
                }).toList(),
                centerSpaceRadius: 45,
              )),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 6,
              children: data.asMap().entries.map((entry) {
                final i = entry.key;
                final cat = entry.value;
                final emoji = AppConstants.categoryEmoji[cat['category']] ?? '📦';
                return Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 12, height: 12,
                      decoration: BoxDecoration(color: colors[i % colors.length],
                          borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 4),
                  Text('$emoji ${cat['category']}', style: const TextStyle(fontSize: 11)),
                ]);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetVsExpenses(budgetState) {
    final categories = budgetState.status!.categories as List;
    if (categories.isEmpty) return const SizedBox();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              _legendDot(AppTheme.primary.withValues(alpha: 0.2), 'Budget alloué'),
              const SizedBox(width: 16),
              _legendDot(AppTheme.secondary, 'Dépensé (ok)'),
              const SizedBox(width: 16),
              _legendDot(AppTheme.error, 'Dépassé'),
            ]),
            const SizedBox(height: 16),
            ...categories.map((cat) {
              final limit = cat.limitAmount as double;
              final spent = cat.spent as double;
              final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.2) : 0.0;
              final emoji = AppConstants.categoryEmoji[cat.category] ?? '📦';
              final color = cat.isExceeded ? AppTheme.error
                  : cat.isWarning ? AppTheme.warning : AppTheme.secondary;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$emoji ${cat.category}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        Text('${spent.toStringAsFixed(0)} / ${limit.toStringAsFixed(0)} TND',
                            style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Stack(children: [
                      Container(height: 14,
                          decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(7))),
                      FractionallySizedBox(
                        widthFactor: ratio.clamp(0.0, 1.0),
                        child: Container(height: 14,
                            decoration: BoxDecoration(
                                color: color, borderRadius: BorderRadius.circular(7))),
                      ),
                    ]),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 12, height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(fontSize: 11)),
    ]);
  }
}
