import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/modules/account_statement/controllers/account_statement_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';

class BuildSummary extends StatelessWidget {
  const BuildSummary({super.key});

  @override
  Widget build(BuildContext context) {
    AccountStatementController controller = Get.find<AccountStatementController>();

    return  Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملخص الحساب',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _summaryCard(
                title: 'الرصيد الافتتاحي',
                amount: controller.openingBalance.value,
                icon: Icons.account_balance_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                title: 'ديون الفترة',
                amount: controller.periodDebts.value,
                icon: Icons.trending_up,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                title: 'تسديدات الفترة',
                amount: controller.periodPayments.value,
                icon: Icons.payments_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                title: 'الرصيد النهائي',
                amount: controller.closingBalance.value,
                icon: Icons.account_balance_wallet_outlined,
                highlighted: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
    Widget _summaryCard({
    required String title,
    required int amount,
    required IconData icon,
    bool highlighted = false,
    
  }) {
    AccountStatementController controller = Get.find<AccountStatementController>();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.primary
            : AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: highlighted
            ? null
            : Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: highlighted
                ? AppColors.secondary
                : AppColors.textSecondary,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: highlighted
                  ? Colors.white70
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              controller.formatAmount(amount),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: highlighted
                    ? Colors.white
                    : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

