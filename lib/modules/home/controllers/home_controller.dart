
import 'package:flamingo/app/routes/app_routes.dart';
import 'package:get/get.dart';

import '../../../data/database/app_database.dart';
import '../../../data/repositories/user_repository.dart';

class HomeController extends GetxController {
  final UserRepository _userRepository = UserRepository();

  final RxBool isLoading = true.obs;

  final Rxn<Map<String, dynamic>> user = Rxn<Map<String, dynamic>>();

  final RxList<Map<String, dynamic>> recentPayments =
      <Map<String, dynamic>>[].obs;

  final RxDouble totalRemaining = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

 
Future<void> loadDashboardData() async {
  try {
    isLoading.value = true;

    final db = await AppDatabase.instance.database;

    // Load application owner information.
    user.value = await _userRepository.getUser();

    // Calculate total debts.
    final debtResult = await db.rawQuery('''
      SELECT COALESCE(SUM(debt_amount), 0) AS total_debts
      FROM debts
    ''');

    // Calculate total payments.
    final paymentResult = await db.rawQuery('''
      SELECT COALESCE(SUM(payment), 0) AS total_payments
      FROM payments
    ''');

    final totalDebts =
        (debtResult.first['total_debts'] as num).toDouble();

    final totalPayments =
        (paymentResult.first['total_payments'] as num).toDouble();

    totalRemaining.value = totalDebts - totalPayments;

    // Load the latest five payments.
    final payments = await db.rawQuery('''
      SELECT
        payments.id,
        payments.payment,
        payments.payment_date,
        payments.method_payment,
        payments.note,
        clients_table.name AS client_name
      FROM payments
      INNER JOIN clients_table
      ON payments.client_id = clients_table.id
      ORDER BY payments.payment_date DESC, payments.id DESC
      LIMIT 5
    ''');

    recentPayments.assignAll(payments);

  } catch (e) {
    Get.snackbar(
      'خطأ',
      'تعذر تحميل بيانات الصفحة الرئيسية',
      snackPosition: SnackPosition.BOTTOM,
    );

    print('Home Dashboard Error: $e');
  } finally {
    isLoading.value = false;
  }
}


  String get ownerName => user.value?['name'] ?? '';

  String get ownerActivity => user.value?['activity'] ?? '';

  String formatAmount(num amount) {
    return '${amount.toStringAsFixed(2)} دج';
  }

  String get todayDate {
    final now = DateTime.now();

    const weekdays = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];

    const months = [
      'جانفي',
      'فيفري',
      'مارس',
      'أفريل',
      'ماي',
      'جوان',
      'جويلية',
      'أوت',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];

    return '${weekdays[now.weekday - 1]}، ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String formatPaymentDate(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    return '${date.day}/${date.month}/${date.year}';
  }

 Future<void> openAddClient() async {
  final result = await Get.toNamed(AppRoutes.addClient);

  if (result == true) {
    await refreshDashboard();
  }
}

void openClients() {
  Get.toNamed(AppRoutes.clients);
}
void openAccountStatement() {
  Get.toNamed(AppRoutes.accountStatement);
}

  Future<void> refreshDashboard() async {
    await loadDashboardData();
  }
}
