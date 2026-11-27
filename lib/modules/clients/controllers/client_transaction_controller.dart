
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';

import '../../../data/database/app_database.dart';

class ClientTransactionController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final amountController = TextEditingController();
  final noteController = TextEditingController();

  final RxBool isLoading = false.obs;

  final RxString paymentMethod = 'cash'.obs;

  final RxMap<String, dynamic> client =
      <String, dynamic>{}.obs;

  final RxString transactionType = 'debt'.obs;

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments;

    if (arguments is Map) {
      client.assignAll(
        Map<String, dynamic>.from(arguments['client'] as Map),
      );

      transactionType.value =
          arguments['type']?.toString() ?? 'debt';
    }
  }

  bool get isPayment => transactionType.value == 'payment';

  String get clientName => client['name']?.toString() ?? '';

  String get pageTitle =>
      isPayment ? 'تسجيل تسديد' : 'إضافة دين';

  String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال المبلغ';
    }

    final amount = int.tryParse(value.trim());

    if (amount == null || amount <= 0) {
      return 'أدخل مبلغاً صحيحاً أكبر من صفر';
    }

    return null;
  }

  Future<void> saveTransaction() async {
    if (isLoading.value) return;

    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      final amount = int.parse(amountController.text.trim());

      final Database db = await AppDatabase.instance.database;

      final now = DateTime.now().toIso8601String();

      if (isPayment) {
        await db.insert(
          'payments',
          {
            'payment': amount,
            'payment_date': now,
            'client_id': client['id'],
            'method_payment': paymentMethod.value,
            'note': _emptyToNull(noteController.text),
          },
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      } else {
        await db.insert(
          'debts',
          {
            'debt_amount': amount,
            'note': _emptyToNull(noteController.text),
            'debt_date': now,
            'client_id': client['id'],
          },
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      }

      Get.back(result: true);

      Get.snackbar(
        'تم بنجاح',
        isPayment
            ? 'تم تسجيل التسديد بنجاح'
            : 'تم تسجيل الدين بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF20B486),
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Save Transaction Error: $e');

      Get.snackbar(
        'خطأ',
        'تعذر حفظ العملية، حاول مرة أخرى',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  String? _emptyToNull(String value) {
    if (value.trim().isEmpty) return null;
    return value.trim();
  }

  @override
  void onClose() {
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
