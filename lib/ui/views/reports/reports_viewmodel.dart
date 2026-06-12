import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:intl/intl.dart';
import 'package:stacked/stacked.dart';

class MonthlySummary {
  final String monthName;
  final double income;
  final double expense;

  MonthlySummary({
    required this.monthName,
    required this.income,
    required this.expense,
  });
}

class ReportsViewModel extends ReactiveViewModel {
  final _transactionRepository = locator<TransactionRepository>();

  DateTime _selectedMonth = DateTime.now();

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [_transactionRepository];

  List<TransactionModel> get transactions =>
      _transactionRepository.transactions;

  DateTime get selectedMonth => _selectedMonth;

  void setSelectedMonth(DateTime val) {
    _selectedMonth = val;
    notifyListeners();
  }

  // Filtered list of transactions for selected month
  List<TransactionModel> get selectedMonthTransactions {
    return transactions
        .where((t) =>
            t.date.year == _selectedMonth.year &&
            t.date.month == _selectedMonth.month)
        .toList();
  }

  double get monthlyIncome => selectedMonthTransactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthlyExpense => selectedMonthTransactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  // Grouped expenses by category for selected month
  Map<String, double> get categoryExpenses {
    final Map<String, double> totals = {};
    for (final t in selectedMonthTransactions.where((t) => t.isExpense)) {
      totals[t.category] = (totals[t.category] ?? 0.0) + t.amount;
    }
    return totals;
  }

  // Get historical summaries for the last 6 months
  List<MonthlySummary> get lastSixMonthsSummary {
    final List<MonthlySummary> summaries = [];
    final now = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      // Calculate month offset safely
      final targetMonth = DateTime(now.year, now.month - i, 1);
      final monthTrans = transactions.where((t) =>
          t.date.year == targetMonth.year && t.date.month == targetMonth.month);

      final income = monthTrans
          .where((t) => t.isIncome)
          .fold(0.0, (sum, t) => sum + t.amount);

      final expense = monthTrans
          .where((t) => t.isExpense)
          .fold(0.0, (sum, t) => sum + t.amount);

      summaries.add(MonthlySummary(
        monthName: DateFormat('MMM').format(targetMonth),
        income: income,
        expense: expense,
      ));
    }
    return summaries;
  }

  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
    notifyListeners();
  }

  void nextMonth() {
    // Don't navigate to future months beyond today's month + 1 year, keep it safe
    final limit = DateTime.now().add(const Duration(days: 365));
    if (_selectedMonth.isBefore(limit)) {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
      notifyListeners();
    }
  }
}
