import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/app/app.router.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:intl/intl.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class TransactionListViewModel extends ReactiveViewModel {
  final _transactionRepository = locator<TransactionRepository>();
  final _navigationService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [_transactionRepository];

  List<TransactionModel> get transactions =>
      _transactionRepository.transactions;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<TransactionModel> get filteredTransactions {
    if (_searchQuery.isEmpty) {
      return transactions;
    }
    final query = _searchQuery.toLowerCase();
    return transactions.where((t) {
      final titleMatch = t.title.toLowerCase().contains(query);
      final categoryMatch = t.category.toLowerCase().contains(query);
      final noteMatch = t.note?.toLowerCase().contains(query) ?? false;
      return titleMatch || categoryMatch || noteMatch;
    }).toList();
  }

  Map<String, List<TransactionModel>> get groupedTransactions {
    final Map<String, List<TransactionModel>> groups = {};
    final dateFormat = DateFormat('MMMM yyyy');

    for (final transaction in filteredTransactions) {
      final monthYear = dateFormat.format(transaction.date);
      if (!groups.containsKey(monthYear)) {
        groups[monthYear] = [];
      }
      groups[monthYear]!.add(transaction);
    }
    return groups;
  }

  void navigateToAddTransaction() {
    _navigationService.navigateToAddTransactionView();
  }

  void navigateToEditTransaction(TransactionModel transaction) {
    _navigationService.navigateToAddTransactionView(transaction: transaction);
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

  void goBack() {
    _navigationService.back();
  }
}
