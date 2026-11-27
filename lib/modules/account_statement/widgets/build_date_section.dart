import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/modules/account_statement/controllers/account_statement_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

class BuildDateSection extends StatelessWidget {
  const BuildDateSection({super.key});

  @override
  Widget build(BuildContext context) {
    AccountStatementController controller = Get.find<AccountStatementController>();

    return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'فترة كشف الحساب',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildDatePicker(
                title: 'من تاريخ',
                date: controller.fromDate.value,
                onTap: () => _pickDate(isStart: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDatePicker(
                title: 'إلى تاريخ',
                date: controller.toDate.value,
                onTap: () => _pickDate(isStart: false),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  }
  Widget _buildDatePicker({
    required String title,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    AccountStatementController controller = Get.find<AccountStatementController>();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_month,
                  size: 17,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    controller.formatDate(date),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate({required bool isStart}) async {
    AccountStatementController controller = Get.find<AccountStatementController>();

    final currentDate = isStart
        ? controller.fromDate.value
        : controller.toDate.value;

    final picked = await showDatePicker(
      context: Get.context!,
      initialDate: currentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              secondary: AppColors.secondary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    if (isStart) {
      await controller.changeFromDate(picked);
    } else {
      await controller.changeToDate(picked);
    }
  }

}
