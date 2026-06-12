import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/app/app.router.dart';
import 'package:expense_tracker/services/authentication_service.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class LoginViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _authService = locator<AuthenticationService>();

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> login({required String email, required String password}) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      _errorMessage = 'Email and password cannot be empty.';
      notifyListeners();
      return;
    }

    _errorMessage = '';
    setBusy(true);

    try {
      await _authService.loginWithEmail(
        email: email.trim(),
        password: password.trim(),
      );
      // Initialize repository for current user session
      await locator<TransactionRepository>().init();
      // Navigation on successful login
      _navigationService.replaceWithHomeView();
    } catch (e) {
      // Clean up Firebase Auth exception message for the UI
      _errorMessage = e.toString().split(']').last.trim();
      notifyListeners();
    } finally {
      setBusy(false);
    }
  }

  void navigateToRegister() {
    _navigationService.navigateToRegisterView();
  }
}
