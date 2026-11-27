
import 'package:flamingo/modules/about_app/views/about_app.dart';
import 'package:flamingo/modules/account_statement/bindings/account_statement_binding.dart';
import 'package:flamingo/modules/account_statement/views/account_statement_page.dart';
import 'package:flamingo/modules/add_clients/bindings/add_client_binding.dart';
import 'package:flamingo/modules/add_clients/views/add_client_page.dart';
import 'package:flamingo/modules/clients/bindings/client_transaction_binding.dart';
import 'package:flamingo/modules/clients/bindings/clients_binding.dart';
import 'package:flamingo/modules/clients/views/client_transaction_page.dart';
import 'package:flamingo/modules/clients/views/clients_page.dart';
import 'package:flamingo/modules/recurring_debts/bindings/recurring_debts_binding.dart';
import 'package:flamingo/modules/recurring_debts/views/recurring_debts_page.dart';
import 'package:flamingo/modules/splash/views/splash.dart';
import 'package:get/get.dart';

import '../../modules/auth/bindings/registration_binding.dart';
import '../../modules/auth/views/registration_page.dart';

import '../../modules/home/bindings/home_binding.dart';
import '../../modules/home/views/home_page.dart';

import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(
      name: AppRoutes.registrationApp,
      page: () => const RegistrationPage(),
      binding: RegistrationBinding(),
    ),

    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: HomeBinding(),
    ),

    GetPage(
      name: AppRoutes.addClient,
      page: () => const AddClientPage(),
      binding: AddClientBinding(),
    ),

    GetPage(
      name: AppRoutes.clients,
      page: () => const ClientsPage(),
      binding: ClientsBinding(),
    ),

    GetPage(
      name: AppRoutes.clientTransaction,
      page: () => const ClientTransactionPage(),
      binding: ClientTransactionBinding(),
    ),

    GetPage(
      name: AppRoutes.accountStatement,
      page: () => const AccountStatementPage(),
      binding: AccountStatementBinding(),
    ),

    GetPage(
      name: AppRoutes.recurringDebts,
      page: () => const RecurringDebtsPage(),
      binding: RecurringDebtsBinding(),
    ),

    GetPage(
      name: AppRoutes.splash,
      page: () => const Splash(),
    ),
     GetPage(
      name: AppRoutes.aboutApp,
      page: () => const AboutPage(),
    ),
  ];
}
