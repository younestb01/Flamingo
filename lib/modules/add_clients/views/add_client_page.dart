
import 'package:flamingo/modules/add_clients/widgets/intro_card.dart';
import 'package:flamingo/modules/add_clients/widgets/text_field_wigdet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/add_client_controller.dart';

class AddClientPage extends GetView<AddClientController> {
  const AddClientPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إضافة زبون',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntroCard(),

                const SizedBox(height: 28),

                const Text(
                  'معلومات الزبون',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'يرجى إدخال المعلومات الأساسية للزبون',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 22),

                _buildFieldLabel('اسم الزبون', required: true),
                const SizedBox(height: 9),

                TextFieldWigdet(
                  controller: controller.nameController,
                  hint: 'أدخل الاسم الكامل للزبون',
                  icon: Icons.person_outline_rounded,
                  validator: controller.validateName,
                ),

                const SizedBox(height: 20),

                _buildFieldLabel('رقم الهاتف'),
                const SizedBox(height: 9),

                TextFieldWigdet(
                  controller: controller.numberController,
                  hint: 'أدخل رقم الهاتف',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                ),

                const SizedBox(height: 20),

                _buildFieldLabel('النشاط'),
                const SizedBox(height: 9),

                TextFieldWigdet(
                  controller: controller.activityController,
                  hint: 'مثلاً: تجارة، خدمات، مقاولات...',
                  icon: Icons.work_outline_rounded,
                ),

                const SizedBox(height: 20),

                _buildFieldLabel('البريد الإلكتروني'),
                const SizedBox(height: 9),

                TextFieldWigdet(
                  controller: controller.emailController,
                  hint: 'example@email.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  validator: controller.validateEmail,
                ),

                const SizedBox(height: 30),

                Obx(
                  () => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : controller.saveClient,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor:
                            AppColors.primary.withOpacity(0.6),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: controller.isLoading.value
                          ? const SizedBox(
                              width: 23,
                              height: 23,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_add_alt_1_rounded,
                                  size: 21,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'حفظ الزبون',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 13),

                const Center(
                  child: Text(
                    'سيتم حفظ معلومات الزبون على هذا الجهاز',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildFieldLabel(
    String label, {
    bool required = false,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        if (required) ...[
          const SizedBox(width: 4),
          const Text(
            '*',
            style: TextStyle(
              color: AppColors.danger,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }

  
}
