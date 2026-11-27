
import 'package:flamingo/app/routes/app_routes.dart';
import 'package:flamingo/modules/clients/widgets/header.dart';
import 'package:flamingo/modules/clients/widgets/serach_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/clients_controller.dart';

class ClientsPage extends GetView<ClientsController> {
  const ClientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الزبائن'),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: Column(
          children: [
            BuildHedaer(),
            SearchField(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.secondary,
                    ),
                  );
                }

                if (controller.clients.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  color: AppColors.secondary,
                  onRefresh: controller.loadClients,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      20, 10, 20, 25,
                    ),
                    itemCount: controller.clients.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final client = controller.clients[index];

                      return _buildClientCard(client);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  

 

  Widget _buildClientCard(Map<String, dynamic> client) {
    final name = client['name']?.toString() ?? '';
    final number = client['number']?.toString() ?? '';
    final activity = client['activity']?.toString() ?? '';

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _showClientActions(client),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: AppColors.secondaryLight,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.secondary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (number.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        number,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (activity.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        activity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClientActions(Map<String, dynamic> client) {
    final name = client['name']?.toString() ?? '';

    Get.bottomSheet(
      Container(
        
        padding: const EdgeInsets.all(8.0),

        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              name,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'ماذا تريد أن تسجل لهذا الزبون؟',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 22),

            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    title: 'تسجيل تسديد',
                    subtitle: 'Payment',
                    icon: Icons.payments_rounded,
                    color: AppColors.secondary,
                    onTap: () {
                      Get.back();

                      Get.toNamed(
                        AppRoutes.clientTransaction,
                        arguments: {
                          'client': client,
                          'type': 'payment',
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    title: 'إضافة دين',
                    subtitle: 'Debt',
                    icon: Icons.receipt_long_rounded,
                    color: AppColors.primary,
                    onTap: () {
                      Get.back();

                      Get.toNamed(
                        AppRoutes.clientTransaction,
                        arguments: {
                          'client': client,
                          'type': 'debt',
                        },
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: _buildActionButton(
                title: 'إدارة الديون الشهرية الثابتة',
                subtitle: 'Recurring Debts',
                icon: Icons.autorenew_rounded,
                color: AppColors.primaryLight,
                onTap: () {
                  Get.back();

                  Get.toNamed(
                    AppRoutes.recurringDebts,
                    arguments: {
                      'client': client,
                    },
                  );
                },
              ),
            ),
            SizedBox(height: 50,)
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildActionButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: color.withOpacity(0.15),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 27),
            const SizedBox(height: 9),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: color,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isSearching = controller.searchQuery.value.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearching
                  ? Icons.search_off_rounded
                  : Icons.people_outline_rounded,
              size: 55,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 15),
            Text(
              isSearching
                  ? 'لم يتم العثور على هذا الزبون'
                  : 'لا يوجد زبائن حتى الآن',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              isSearching
                  ? 'حاول البحث باسم أو رقم آخر'
                  : 'أضف زبائنك من الصفحة الرئيسية',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
