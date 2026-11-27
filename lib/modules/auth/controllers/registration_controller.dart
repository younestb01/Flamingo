
import 'package:flamingo/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/user_repository.dart';

class RegistrationController extends GetxController {
  final UserRepository _userRepository = UserRepository();

  // Form key
  final formKey = GlobalKey<FormState>();

  // Text controllers
  final nameController = TextEditingController();
  final activityController = TextEditingController();

  // Loading state
  final RxBool isLoading = false.obs;

  

  // Name validation
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال الاسم';
    }

    if (value.trim().length < 2) {
      return 'الاسم يجب أن يحتوي على حرفين على الأقل';
    }

    return null;
  }

  // Activity validation
  String? validateActivity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال النشاط';
    }

    return null;
  }

  // Register user
  Future<void> registerUser() async {
    if (isLoading.value) return;

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    try {
      isLoading.value = true;

      final isRegistered =
          await _userRepository.isUserRegistered();

      if (isRegistered) {
        Get.offNamed(AppRoutes.home);
        return;
      }

     await _userRepository.registerUser(
          name: nameController.text,
          activity: activityController.text,
        );

        Get.snackbar(
          'نجاح',
          'تم تسجيل معلوماتك بنجاح',
          snackPosition: SnackPosition.BOTTOM,
        );
        Get.offNamed(AppRoutes.home);

    } catch (e, stackTrace) {
      debugPrint('Registration Error: $e');
      debugPrintStack(stackTrace: stackTrace);

  Get.snackbar(
    'خطأ',
    'تعذر إتمام التسجيل',
    snackPosition: SnackPosition.BOTTOM,
  );
} finally {
      isLoading.value = false;
    }
  }
 


  @override
  void onClose() {
    nameController.dispose();
    activityController.dispose();
    super.onClose();
  }
 
}
