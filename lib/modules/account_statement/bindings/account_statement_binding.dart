
import 'package:flamingo/modules/account_statement/controllers/account_statement_controller.dart';
import 'package:get/get.dart';



class AccountStatementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AccountStatementController>(
      () => AccountStatementController(),
    );
  }
}
