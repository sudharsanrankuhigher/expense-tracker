import 'package:expense_tracker/services/database_service.dart';
import 'package:expense_tracker/services/authentication_service.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:stacked/stacked.dart';
import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/app/app.router.dart';
import 'package:stacked_services/stacked_services.dart';

class StartupViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _authService = locator<AuthenticationService>();

  // Place anything here that needs to happen before we get into the application
  Future runStartupLogic() async {
    // Initialize Database early
    final dbService = locator<DatabaseService>();
    await dbService.initDatabase();

    await Future.delayed(const Duration(seconds: 1));

    if (_authService.hasUser) {
      // Initialize Transaction Repository to load transactions for this user
      final transactionRepository = locator<TransactionRepository>();
      await transactionRepository.init();
      _navigationService.replaceWithHomeView();
    } else {
      _navigationService.replaceWithLoginView();
    }
  }
}
