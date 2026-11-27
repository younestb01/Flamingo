import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class ServicesWidgets extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    HomeController controller = Get.find<HomeController>();
    return SizedBox(
      height: 125,
      child: ListView(
        scrollDirection: Axis.horizontal,
        
        
        physics: const BouncingScrollPhysics(),
        children: [
          _buildServiceCard(
            title: 'إضافة زبون',
            subtitle: 'تسجيل زبون جديد',
            icon: Icons.person_add_alt_1_rounded,
            color: AppColors.secondary,
            onTap: controller.openAddClient,
          ),
          const SizedBox(width: 12),

          _buildServiceCard(
            title: 'الزبائن',
            subtitle: 'قائمة الزبائن',
            icon: Icons.people_alt_rounded,
            color: AppColors.primary,
            onTap: controller.openClients,
          ),
          const SizedBox(width: 12),

          _buildServiceCard(
            title: 'كشف الحساب',
            subtitle: 'عرض الحسابات',
            icon: Icons.receipt_long_rounded,
            color: const Color(0xFF8B70D6),
            onTap: controller.openAccountStatement,
          ),
        ],
      ),
    );
  }
}
Widget _buildServiceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 145,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 21,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }