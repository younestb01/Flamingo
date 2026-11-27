
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/client_transaction_controller.dart';

class ClientTransactionPage
    extends GetView<ClientTransactionController> {
  const ClientTransactionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Obx(() => Text(controller.pageTitle)),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: Form(
          key: controller.formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildClientCard(),
                const SizedBox(height: 28),

                _buildSectionTitle('معلومات العملية'),
                const SizedBox(height: 15),

                _buildAmountField(),
                const SizedBox(height: 18),

                Obx(() {
                  if (!controller.isPayment) {
                    return const SizedBox.shrink();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPaymentMethod(),
                      const SizedBox(height: 18),
                    ],
                  );
                }),

                _buildNoteField(),
                const SizedBox(height: 30),

                _buildSaveButton(),
                const SizedBox(height: 15),

                _buildInfoMessage(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClientCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'الزبون',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Obx(() => Text(
                  controller.clientName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                )),
              ],
            ),
          ),
          Obx(() => Icon(
            controller.isPayment
                ? Icons.payments_rounded
                : Icons.receipt_long_rounded,
            color: AppColors.secondary,
            size: 28,
          )),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المبلغ (دج)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller.amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          textDirection: TextDirection.rtl,
          validator: controller.validateAmount,
          decoration: _inputDecoration(
            hint: 'مثال: 1500',
            icon: Icons.payments_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'طريقة الدفع',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 9),
        Obx(() => DropdownButtonFormField<String>(
          value: controller.paymentMethod.value,
          isExpanded: true,
          decoration: _inputDecoration(
            hint: 'اختر طريقة الدفع',
            icon: Icons.account_balance_wallet_outlined,
          ),
          items: const [
            DropdownMenuItem(
              value: 'cash',
              child: Text('نقداً'),
            ),
            DropdownMenuItem(
              value: 'bank_transfer',
              child: Text('تحويل بنكي'),
            ),
            DropdownMenuItem(
              value: 'cheque',
              child: Text('صك بنكي'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              controller.paymentMethod.value = value;
            }
          },
        )),
      ],
    );
  }

  Widget _buildNoteField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ملاحظة (اختياري)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller.noteController,
          maxLines: 4,
          minLines: 3,
          textDirection: TextDirection.rtl,
          decoration: _inputDecoration(
            hint: 'أضف تفاصيل أو ملاحظات حول العملية...',
            icon: Icons.notes_rounded,
          ).copyWith(
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        color: AppColors.secondary,
        size: 21,
      ),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppColors.secondary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppColors.danger,
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: controller.isLoading.value
            ? null
            : controller.saveTransaction,
        style: ElevatedButton.styleFrom(
          backgroundColor: controller.isPayment
              ? AppColors.secondary
              : AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        icon: controller.isLoading.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.save_rounded),
        label: Text(
          controller.isLoading.value
              ? 'جارٍ الحفظ...'
              : 'حفظ العملية',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ));
  }

  Widget _buildInfoMessage() {
    return Obx(() => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondaryLight,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.secondary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              controller.isPayment
                  ? 'سيتم تسجيل المبلغ كتسديد لهذا الزبون.'
                  : 'سيتم إضافة المبلغ إلى ديون هذا الزبون.',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    ));
  }
}
