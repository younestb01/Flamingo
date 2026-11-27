import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/modules/account_statement/controllers/account_statement_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BuildTransactions extends StatelessWidget {
  const BuildTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    AccountStatementController controller = Get.find<AccountStatementController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'سجل العمليات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Text(
              '${controller.transactions.length} عملية',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (controller.transactions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 35,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 10),
                Text(
                  'لا توجد عمليات خلال هذه الفترة.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ...controller.transactions.map((transaction) {
            final isDebt = transaction['type'] == 'debt';
            final amount = (transaction['amount'] as num).toInt();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isDebt
                        ? AppColors.danger.withValues(alpha: 0.1)
                        : AppColors.secondaryLight,
                    child: Icon(
                      isDebt
                          ? Icons.add
                          : Icons.remove,
                      color: isDebt
                          ? AppColors.danger
                          : AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.getTransactionType(
                            transaction['type'].toString(),
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          controller.formatTransactionDate(
                            transaction['transaction_date'],
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if ((transaction['note'] ?? '')
                            .toString()
                            .isNotEmpty)
                          Text(
                            transaction['note'].toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        if (!isDebt)
                          Text(
                            controller.getPaymentMethod(
                              transaction['method_payment']?.toString(),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '${isDebt ? '+' : '-'} ${controller.formatAmount(amount)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDebt
                          ? AppColors.danger
                          : AppColors.success,
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}