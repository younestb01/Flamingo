import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/modules/account_statement/controllers/account_statement_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BuildSelectedClient extends StatelessWidget {
  const BuildSelectedClient({super.key});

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
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: AppColors.secondaryLight,
            child: const Icon(
              Icons.person,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.clientName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  controller.clientNumber.isEmpty
                      ? 'بدون رقم هاتف'
                      : controller.clientNumber,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (controller.clientActivity.isNotEmpty)
                  Text(
                    controller.clientActivity,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: controller.clearSelectedClient,
            icon: const Icon(
              Icons.close,
              color: AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}