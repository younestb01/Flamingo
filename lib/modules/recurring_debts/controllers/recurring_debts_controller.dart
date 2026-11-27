
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/recurring_debt_repository.dart';

class RecurringDebtsController extends GetxController {
  final RecurringDebtRepository _repository =
      RecurringDebtRepository();

  late final Map<String, dynamic> client;

  final RxList<Map<String, dynamic>> recurringDebts =
      <Map<String, dynamic>>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  final amountController = TextEditingController();
  final noteController = TextEditingController();

  final Rx<DateTime> selectedStartDate = DateTime.now().obs;

  final RxnInt editingId = RxnInt();

  int get clientId => client['id'] as int;

  String get clientName =>
      client['name']?.toString() ?? '';

  bool get isEditing => editingId.value != null;

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments;
    client = Map<String, dynamic>.from(
      arguments['client'] as Map,
    );

    loadRecurringDebts();
  }

  // Load recurring debts for the selected client.
  Future<void> loadRecurringDebts() async {
    try {
      isLoading.value = true;

      final result =
          await _repository.getClientRecurringDebts(clientId);

      recurringDebts.assignAll(result);
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'تعذر تحميل الديون الشهرية: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Prepare the form for adding a new recurring debt.
  void prepareAdd() {
    editingId.value = null;
    amountController.clear();
    noteController.clear();
    selectedStartDate.value = DateTime.now();
  }

  // Prepare the form for editing an existing recurring debt.
  void prepareEdit(Map<String, dynamic> debt) {
    editingId.value = debt['id'] as int;

    amountController.text =
        debt['amount'].toString();

    noteController.text =
        debt['note']?.toString() ?? '';
  }

  // Change the starting date.
  void changeStartDate(DateTime date) {
    selectedStartDate.value = date;
  }

  // Validate the amount.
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

  // Add or update a recurring debt.
  Future<bool> saveRecurringDebt() async {
    final amount = int.tryParse(
      amountController.text.trim(),
    );

    if (amount == null || amount <= 0) {
      Get.snackbar(
        'تنبيه',
        'يرجى إدخال مبلغ صحيح',
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    }

    try {
      isSaving.value = true;

      final note = noteController.text.trim().isEmpty
          ? null
          : noteController.text.trim();

      if (isEditing) {
        await _repository.updateRecurringDebt(
          id: editingId.value!,
          amount: amount,
          note: note,
        );
      } else {
        final date = selectedStartDate.value;

        final normalizedDate = DateTime(
          date.year,
          date.month,
          date.day,
        );

        await _repository.addRecurringDebt(
          clientId: clientId,
          amount: amount,
          startDate: normalizedDate.toIso8601String(),
          note: note,
        );
      }

      await loadRecurringDebts();

      Get.back();

      Get.snackbar(
        'تم بنجاح',
        isEditing
            ? 'تم تعديل الدين الشهري'
            : 'تمت إضافة الدين الشهري',
        snackPosition: SnackPosition.BOTTOM,
      );

      prepareAdd();

      return true;
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'تعذرت عملية الحفظ: $e',
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Pause a recurring debt.
  Future<void> pauseRecurringDebt(int id) async {
    try {
      await _repository.pauseRecurringDebt(id);
      await loadRecurringDebts();

      Get.snackbar(
        'تم بنجاح',
        'تم إيقاف الدين الشهري',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'تعذر إيقاف الدين: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Resume a recurring debt.
  Future<void> resumeRecurringDebt(int id) async {
    try {
      await _repository.resumeRecurringDebt(id);
      await loadRecurringDebts();

      Get.snackbar(
        'تم بنجاح',
        'تم استئناف الدين الشهري',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'تعذر استئناف الدين: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Delete a recurring debt.
  Future<void> deleteRecurringDebt(int id) async {
    try {
      await _repository.deleteRecurringDebt(id);
      await loadRecurringDebts();

      Get.snackbar(
        'تم بنجاح',
        'تم حذف الدين الشهري',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'خطأ',
        'تعذر حذف الدين: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    amountController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
