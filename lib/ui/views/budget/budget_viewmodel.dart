import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:stacked/stacked.dart';

class BudgetViewModel extends ReactiveViewModel {
  final _transactionRepository = locator<TransactionRepository>();

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [_transactionRepository];

  List<TransactionModel> get transactions =>
      _transactionRepository.transactions;

  double get monthlyBudget => _transactionRepository.monthlyBudget;

  double get currentMonthExpense {
    final now = DateTime.now();
    return transactions
        .where((t) =>
            t.isExpense && t.date.year == now.year && t.date.month == now.month)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get remainingBudget => monthlyBudget - currentMonthExpense;

  double get percentageSpent {
    if (monthlyBudget <= 0) return 0.0;
    return currentMonthExpense / monthlyBudget;
  }

  bool get isOverBudget => currentMonthExpense > monthlyBudget;

  bool get isNearBudget => !isOverBudget && (percentageSpent >= 0.80);

  Future<void> updateBudget(double newBudget) async {
    setBusy(true);
    await _transactionRepository.updateMonthlyBudget(newBudget);
    setBusy(false);
  }
}
