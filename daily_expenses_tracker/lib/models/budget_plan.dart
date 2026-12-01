enum BudgetPeriod { daily, monthly }

class BudgetPlan {
  const BudgetPlan({this.daily = 0, this.monthly = 0});

  final double daily;
  final double monthly;

  double amountFor(BudgetPeriod period) => period == BudgetPeriod.daily ? daily : monthly;

  BudgetPlan copyWith({double? daily, double? monthly}) => BudgetPlan(
    daily: daily ?? this.daily,
    monthly: monthly ?? this.monthly,
  );
}