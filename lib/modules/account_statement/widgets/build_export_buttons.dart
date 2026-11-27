import 'package:flamingo/app/theme/app_colors.dart';
import 'package:flamingo/modules/account_statement/controllers/account_statement_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BuildExportButtons extends StatelessWidget {
  const BuildExportButtons({super.key});

  @override
  Widget build(BuildContext context) {
    AccountStatementController controller = Get.find<AccountStatementController>();

    return Obx(() {
    final loading = controller.isExporting.value;
    final enabled = controller.hasClient &&
        !controller.isLoading.value &&
        !loading;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: enabled
                ? controller.printStatementPdf
                : null,
            icon: const Icon(Icons.picture_as_pdf),
            label: Text(
              loading ? 'Preparing PDF...' : 'Preview & Print PDF',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: enabled
                ? controller.shareStatementPdf
                : null,
            icon: const Icon(Icons.share),
            label: const Text('Share PDF'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.secondary,
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: const BorderSide(
                color: AppColors.secondary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  });
  }
}