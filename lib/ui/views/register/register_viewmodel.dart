import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/app/app.router.dart';
import 'package:expense_tracker/services/authentication_service.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class RegisterViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _authService = locator<AuthenticationService>();

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      _errorMessage = 'Email and password cannot be empty.';
      notifyListeners();
      return;
    }

    if (password != confirmPassword) {
      _errorMessage = 'Passwords do not match.';
      notifyListeners();
      return;
    }

    if (password.length < 6) {
      _errorMessage = 'Password must be at least 6 characters.';
      notifyListeners();
      return;
    }

    _errorMessage = '';
    setBusy(true);

    try {
      await _authService.registerWithEmail(
        email: email.trim(),
        password: password.trim(),
      );
      // Initialize repository for current user session
      await locator<TransactionRepository>().init();
      // Navigation on successful registration
      _navigationService.replaceWithHomeView();
    } catch (e) {
      // Clean up Firebase Auth exception message for the UI
      _errorMessage = e.toString().split(']').last.trim();
      notifyListeners();
    } finally {
      setBusy(false);
    }
  }

  void navigateToLogin() {
    _navigationService.replaceWithLoginView();
  }
}
