import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/app/app.router.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:expense_tracker/services/authentication_service.dart';
import 'package:expense_tracker/services/sync_service.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class DashboardViewModel extends ReactiveViewModel {
  final _transactionRepository = locator<TransactionRepository>();
  final _navigationService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();
  final _authService = locator<AuthenticationService>();
  final _syncService = locator<SyncService>();

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [_transactionRepository];

  List<TransactionModel> get transactions =>
      _transactionRepository.transactions;

  double get totalIncome => transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => transactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalBalance => totalIncome - totalExpense;

  double get monthlySavings {
    final now = DateTime.now();
    final thisMonthsTransactions = transactions
        .where((t) => t.date.year == now.year && t.date.month == now.month);

    final income = thisMonthsTransactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);

    final expense = thisMonthsTransactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);

    return income - expense;
  }

  List<TransactionModel> get recentTransactions {
    return transactions.take(5).toList();
  }

  Future<bool> confirmDeleteTransaction(TransactionModel transaction) async {
    if (transaction.id == null) return false;

    final dialogResponse = await _dialogService.showConfirmationDialog(
      title: 'Delete Transaction',
      description: 'Are you sure you want to delete "${transaction.title}"?',
      confirmationTitle: 'Delete',
      cancelTitle: 'Cancel',
    );

    if (dialogResponse?.confirmed == true) {
      setBusy(true);
      final success =
          await _transactionRepository.deleteTransaction(transaction.id!);
      setBusy(false);
      return success;
    }
    return false;
  }

  void navigateToAddTransaction() {
    _navigationService.navigateToAddTransactionView();
  }

  void navigateToEditTransaction(TransactionModel transaction) {
    _navigationService.navigateToAddTransactionView(transaction: transaction);
  }

  void navigateToTransactionList() {
    _navigationService.navigateToTransactionListView();
  }

  Future<void> logout() async {
    final dialogResponse = await _dialogService.showConfirmationDialog(
      title: 'Logout',
      description: 'Are you sure you want to log out?',
      confirmationTitle: 'Logout',
      cancelTitle: 'Cancel',
    );

    if (dialogResponse?.confirmed == true) {
      setBusy(true);
      _syncService.cancelSubscriptions();
      await _transactionRepository.clearData();
      await _authService.logout();
      setBusy(false);
      _navigationService.replaceWithLoginView();
    }
  }
}
