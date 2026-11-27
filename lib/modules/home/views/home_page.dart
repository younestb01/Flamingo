
import 'package:flamingo/modules/home/widgets/balance_card.dart';
import 'package:flamingo/modules/home/widgets/home_header.dart';
import 'package:flamingo/modules/home/widgets/section_title.dart';
import 'package:flamingo/modules/home/widgets/services_widgets.dart';
import 'package:flamingo/modules/home/widgets/user_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/home_controller.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.secondary,
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.secondary,
            onRefresh: controller.refreshDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeader(),
                  const SizedBox(height: 25),

                  UserCard(),
                  const SizedBox(height: 28),

                  SectionTitle(
                   title:  'الخدمات',
                  subtitle:   'اختر الخدمة التي تريد استخدامها',
                  ),
                  const SizedBox(height: 15),

                  ServicesWidgets(),
                  const SizedBox(height: 30),

                  SectionTitle(
                   title:  'آخر العمليات',
                   subtitle:  'أحدث التسديدات المسجلة',
                  ),
                  const SizedBox(height: 15),

                  _buildRecentActivity(),
                  const SizedBox(height: 25),

                  BalanceCard(),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }


  // Recent Activity تاع القسم الثالث 
  Widget _buildRecentActivity() {
    if (controller.recentPayments.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AppColors.border),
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
              'لا توجد تسديدات حتى الآن',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: controller.recentPayments.map((payment) {
          return _buildPaymentItem(payment);
        }).toList(),
      ),
    );
  }

  Widget _buildPaymentItem(Map<String, dynamic> payment) {
    final amount = (payment['payment'] as num?) ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppColors.secondaryLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: AppColors.secondary,
              size: 22,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment['client_name']?.toString() ?? 'زبون',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  controller.formatPaymentDate(payment['payment_date']),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            '+ ${controller.formatAmount(amount)}',
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  
}
