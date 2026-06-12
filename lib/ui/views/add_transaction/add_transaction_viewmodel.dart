import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class AddTransactionViewModel extends BaseViewModel {
  final _transactionRepository = locator<TransactionRepository>();
  final _navigationService = locator<NavigationService>();
  final _dialogService = locator<DialogService>();

  final TransactionModel? transaction;

  String _title = '';
  String _amount = '';
  String _type = 'expense'; // default 'expense' or 'income'
  String _category = 'Food'; // default category
  DateTime _date = DateTime.now();
  String _note = '';
  bool _isEditing = false;
  String? _validationError;

  AddTransactionViewModel(this.transaction) {
    if (transaction != null) {
      _title = transaction!.title;
      _amount = transaction!.amount.toString();
      _type = transaction!.type;
      _category = transaction!.category;
      _date = transaction!.date;
      _note = transaction!.note ?? '';
      _isEditing = true;
    }
  }

  // Getters
  String get title => _title;
  String get amount => _amount;
  String get type => _type;
  String get category => _category;
  DateTime get date => _date;
  String get note => _note;
  bool get isEditing => _isEditing;
  String? get validationError => _validationError;

  // Setters
  void setTitle(String val) {
    _title = val;
    notifyListeners();
  }

  void setAmount(String val) {
    _amount = val;
    notifyListeners();
  }

  void setType(String val) {
    _type = val;
    // Set a sensible default category based on type if changing
    if (val == 'income') {
      _category = 'Salary';
    } else {
      _category = 'Food';
    }
    notifyListeners();
  }

  void setCategory(String val) {
    _category = val;
    notifyListeners();
  }

  void setDate(DateTime val) {
    _date = val;
    notifyListeners();
  }

  void setNote(String val) {
    _note = val;
    notifyListeners();
  }

  // Validation
  bool validate() {
    if (_title.trim().isEmpty) {
      _validationError = 'Title cannot be empty';
      notifyListeners();
      return false;
    }

    final parsedAmount = double.tryParse(_amount);
    if (parsedAmount == null || parsedAmount <= 0) {
      _validationError = 'Please enter a valid amount greater than 0';
      notifyListeners();
      return false;
    }

    _validationError = null;
    notifyListeners();
    return true;
  }

  // Save transaction
  Future<void> saveTransaction() async {
    if (!validate()) return;

    setBusy(true);

    final transactionToSave = TransactionModel(
      id: transaction?.id,
      title: _title.trim(),
      amount: double.parse(_amount),
      type: _type,
      category: _category,
      date: _date,
      note: _note.trim().isEmpty ? null : _note.trim(),
      createdAt: transaction?.createdAt ?? DateTime.now(),
    );

    bool success;
    if (_isEditing) {
      success =
          await _transactionRepository.updateTransaction(transactionToSave);
    } else {
      success = await _transactionRepository.addTransaction(transactionToSave);
    }

    setBusy(false);

    if (success) {
      _navigationService.back();
    } else {
      await _dialogService.showDialog(
        title: 'Error',
        description: 'Failed to save transaction. Please try again.',
      );
    }
  }

  void cancel() {
    _navigationService.back();
  }
}
