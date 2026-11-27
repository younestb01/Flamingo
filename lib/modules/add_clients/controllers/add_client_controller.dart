
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/client_repository.dart';

class AddClientController extends GetxController {
  final ClientRepository _clientRepository = ClientRepository();

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final numberController = TextEditingController();
  final activityController = TextEditingController();
  final emailController = TextEditingController();

  final RxBool isLoading = false.obs;

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال اسم الزبون';
    }

    if (value.trim().length < 2) {
      return 'يجب أن يحتوي الاسم على حرفين على الأقل';
    }

    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final emailRegex = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'يرجى إدخال بريد إلكتروني صحيح';
    }

    return null;
  }

  Future<void> saveClient() async {
    if (isLoading.value) return;

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    try {
      isLoading.value = true;

      await _clientRepository.addClient(
        name: nameController.text,
        number: numberController.text,
        activity: activityController.text,
        email: emailController.text,
      );

      Get.back(result: true);

      Get.snackbar(
        'تم بنجاح',
        'تمت إضافة الزبون بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE4F7F0),
        colorText: const Color(0xFF172B4D),
        margin: const EdgeInsets.all(15),
      );
    } catch (e, stackTrace) {
      debugPrint('Add Client Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      Get.snackbar(
        'خطأ',
        'تعذرت إضافة الزبون، يرجى المحاولة مجدداً',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    numberController.dispose();
    activityController.dispose();
    emailController.dispose();

    super.onClose();
  }
}
