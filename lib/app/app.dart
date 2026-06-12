import 'package:expense_tracker/ui/bottom_sheets/notice/notice_sheet.dart';
import 'package:expense_tracker/ui/dialogs/info_alert/info_alert_dialog.dart';
import 'package:expense_tracker/ui/views/home/home_view.dart';
import 'package:expense_tracker/ui/views/startup/startup_view.dart';
import 'package:expense_tracker/ui/views/login/login_view.dart';
import 'package:expense_tracker/ui/views/register/register_view.dart';
import 'package:expense_tracker/services/database_service.dart';
import 'package:expense_tracker/services/sync_service.dart';
import 'package:expense_tracker/services/authentication_service.dart';
import 'package:expense_tracker/repositories/transaction_repository.dart';
import 'package:expense_tracker/ui/views/dashboard/dashboard_view.dart';
import 'package:expense_tracker/ui/views/add_transaction/add_transaction_view.dart';
import 'package:expense_tracker/ui/views/reports/reports_view.dart';
import 'package:expense_tracker/ui/views/budget/budget_view.dart';
import 'package:expense_tracker/ui/views/transaction_list/transaction_list_view.dart';
import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';
// @stacked-import

@StackedApp(
  routes: [
    MaterialRoute(page: HomeView),
    MaterialRoute(page: StartupView),
    MaterialRoute(page: DashboardView),
    MaterialRoute(page: AddTransactionView),
    MaterialRoute(page: ReportsView),
    MaterialRoute(page: BudgetView),
    MaterialRoute(page: LoginView),
    MaterialRoute(page: RegisterView),
    MaterialRoute(page: TransactionListView),
    // @stacked-route
  ],
  dependencies: [
    LazySingleton(classType: BottomSheetService),
    LazySingleton(classType: DialogService),
    LazySingleton(classType: NavigationService),
    LazySingleton(classType: DatabaseService),
    LazySingleton(classType: SyncService),
    LazySingleton(classType: AuthenticationService),
    LazySingleton(classType: TransactionRepository),
    // @stacked-service
  ],
  bottomsheets: [
    StackedBottomsheet(classType: NoticeSheet),
    // @stacked-bottom-sheet
  ],
  dialogs: [
    StackedDialog(classType: InfoAlertDialog),
    // @stacked-dialog
  ],
)
class App {}
