import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/modules/account_statement/controllers/account_statement_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BuildSearch extends StatelessWidget {
  const BuildSearch({super.key});

  @override
  Widget build(BuildContext context) {
    AccountStatementController controller = Get.find<AccountStatementController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'البحث عن زبون',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller.searchController,
          onChanged: controller.searchClients,
          decoration: InputDecoration(
            hintText: 'اسم الزبون أو رقم الهاتف...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                controller.searchController.clear();
                controller.searchClients('');
              },
              icon: const Icon(Icons.close),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Obx(() {
        if (controller.hasClient ||
            controller.searchQuery.value.trim().isEmpty) {
          return const SizedBox.shrink();
  }

          if (controller.filteredClients.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'لم يتم العثور على زبائن.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return Container(
  decoration: BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AppColors.border),
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: Material(
      color: AppColors.surface,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.filteredClients.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final client = controller.filteredClients[index];

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.secondaryLight,
              child: const Icon(
                Icons.person_outline,
                color: AppColors.secondary,
              ),
            ),
            title: Text(
              client['name']?.toString() ?? '',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            subtitle: Text(
              client['number']?.toString() ?? 'بدون رقم هاتف',
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 15,
            ),
            onTap: () => controller.selectClient(client),
          );
        },
      ),
    ),
  ),
);
        }),
      ],
    );
  }
}