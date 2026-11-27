
import 'package:flamingo/modules/account_statement/widgets/build_date_section.dart';
import 'package:flamingo/modules/account_statement/widgets/build_export_buttons.dart';
import 'package:flamingo/modules/account_statement/widgets/build_header.dart';
import 'package:flamingo/modules/account_statement/widgets/build_search.dart';
import 'package:flamingo/modules/account_statement/widgets/build_selected_client.dart';
import 'package:flamingo/modules/account_statement/widgets/build_summary.dart';
import 'package:flamingo/modules/account_statement/widgets/build_transactions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/account_statement_controller.dart';

class AccountStatementPage extends GetView<AccountStatementController> {
  const AccountStatementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('كشف الحساب'),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SafeArea(
        child: Obx(() {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              BuildHeader(),
              const SizedBox(height: 20),

              BuildSearch(),

              if (controller.hasClient) ...[
                const SizedBox(height: 20),
                BuildSelectedClient(),
                const SizedBox(height: 20),
                BuildDateSection(),
                const SizedBox(height: 20),

                if (controller.isLoading.value)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else ...[
                 BuildSummary(),
                const SizedBox(height: 24),
                BuildTransactions(),
                const SizedBox(height: 24),
                BuildExportButtons(),
                const SizedBox(height: 20),
                ],
              ],
            ],
          );
        }),
      ),
    );
  }


 


  

  

  
 

  

  



}
