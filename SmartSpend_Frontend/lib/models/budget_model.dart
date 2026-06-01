class BudgetCategoryModel {
  final int id;
  final String category;
  final double limitAmount;
  double spent;
  double percentage;

  BudgetCategoryModel({
    required this.id,
    required this.category,
    required this.limitAmount,
    this.spent = 0,
    this.percentage = 0,
  });

  factory BudgetCategoryModel.fromJson(Map<String, dynamic> json) {
    return BudgetCategoryModel(
      id:          json['id']           ?? 0,
      category:    json['category']     ?? '',
      limitAmount: (json['limit_amount'] as num? ?? json['limit'] as num? ?? 0).toDouble(),
      spent:       (json['spent']        as num? ?? 0).toDouble(),
      percentage:  (json['percentage']   as num? ?? 0).toDouble(),
    );
  }

  bool get isWarning  => percentage >= 80 && percentage < 100;
  bool get isExceeded => percentage >= 100;
}

class BudgetModel {
  final int id;
  final double globalAmount;
  final String month;
  final List<BudgetCategoryModel> categories;

  BudgetModel({
    required this.id,
    required this.globalAmount,
    required this.month,
    required this.categories,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    final cats = (json['categories'] as List? ?? [])
        .map((c) => BudgetCategoryModel.fromJson(c))
        .toList();
    return BudgetModel(
      id:           json['id']            ?? 0,
      globalAmount: (json['global_amount'] as num? ?? 0).toDouble(),
      month:        json['month']          ?? '',
      categories:   cats,
    );
  }
}

class BudgetStatusModel {
  final String month;
  final double globalBudget;
  final double totalSpent;
  final double remaining;
  final List<BudgetCategoryModel> categories;

  BudgetStatusModel({
    required this.month,
    required this.globalBudget,
    required this.totalSpent,
    required this.remaining,
    required this.categories,
  });

  factory BudgetStatusModel.fromJson(Map<String, dynamic> json) {
    final cats = (json['categories'] as List? ?? [])
        .map((c) => BudgetCategoryModel.fromJson(c))
        .toList();
    return BudgetStatusModel(
      month:        json['month']          ?? '',
      globalBudget: (json['global_budget'] as num? ?? 0).toDouble(),
      totalSpent:   (json['total_spent']   as num? ?? 0).toDouble(),
      remaining:    (json['remaining']     as num? ?? 0).toDouble(),
      categories:   cats,
    );
  }
}
