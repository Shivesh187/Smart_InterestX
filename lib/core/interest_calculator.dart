class InterestCalculator {
  static double calculateSimpleInterest({
    required double principal,
    required double annualRatePercent,
    required DateTime startDate,
    required DateTime endDate,
    bool isMonthlyRate = false,
  }) {
    if (endDate.isBefore(startDate)) return 0.0;

    final days = endDate.difference(startDate).inDays;
    final years = days / 365.0;

    final effectiveAnnualRate = isMonthlyRate
        ? annualRatePercent * 12
        : annualRatePercent;

    final interest = principal * (effectiveAnnualRate / 100) * years;
    return double.parse(interest.toStringAsFixed(2));
  }

  static double totalPayable({
    required double principal,
    required double interest,
  }) {
    return double.parse((principal + interest).toStringAsFixed(2));
  }

  static double remainingAmount({
    required double principal,
    required double interest,
    required double totalPaid,
  }) {
    final total = principal + interest;
    return double.parse((total - totalPaid).clamp(0, double.infinity).toStringAsFixed(2));
  }
}
