
import 'package:get/get.dart';

import '../controllers/recurring_debts_controller.dart';

class RecurringDebtsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RecurringDebtsController>(
      () => RecurringDebtsController(),
    );
  }
}
