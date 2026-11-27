import 'package:flamingo/modules/account_statement/services/account_statement_pdf_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/database/app_database.dart';

class AccountStatementController extends GetxController {
  // Search
  final TextEditingController searchController = TextEditingController();

  final RxList<Map<String, dynamic>> clients =
      <Map<String, dynamic>>[].obs;

  final RxList<Map<String, dynamic>> filteredClients =
      <Map<String, dynamic>>[].obs;

  final RxBool isSearching = false.obs;

  // Selected client
  final Rxn<Map<String, dynamic>> selectedClient =
      Rxn<Map<String, dynamic>>();

  // Loading
  final RxBool isLoading = false.obs;

  // Date range: current month by default
  final DateTime now = DateTime.now();

  late final Rx<DateTime> fromDate;
  late final Rx<DateTime> toDate;

  // Statement transactions
  final RxList<Map<String, dynamic>> transactions =
      <Map<String, dynamic>>[].obs;

  // Financial totals
  final RxInt openingBalance = 0.obs;
  final RxInt periodDebts = 0.obs;
  final RxInt periodPayments = 0.obs;
  final RxInt closingBalance = 0.obs;

  final RxString searchQuery = ''.obs;
  final RxBool isExporting = false.obs;
  @override
  void onInit() {
    super.onInit();

    debugPrint('========== ACCOUNT STATEMENT ==========');
    debugPrint('Controller initialized successfully');

    fromDate = DateTime(now.year, now.month, 1).obs;
    toDate = DateTime(now.year, now.month, now.day).obs;

    loadClients();
  }

  // --------------------------------------------------
  // CLIENTS
  // --------------------------------------------------

  
Future<void> loadClients() async {
  debugPrint('loadClients() started');
  try {
    isSearching.value = true;

    final db = await AppDatabase.instance.database;

    final result = await db.query(
      'clients_table',
      orderBy: 'name COLLATE NOCASE ASC',
    );

    debugPrint('Account Statement - Clients count: ${result.length}');
    debugPrint('Account Statement - Clients: $result');

    clients.assignAll(result);
    filteredClients.assignAll(result);

  } catch (e, stackTrace) {
    debugPrint('Load clients error: $e');
    debugPrint('$stackTrace');

    Get.snackbar(
      'Error',
      'Unable to load clients: $e',
    );
  } finally {
    isSearching.value = false;
  }
}


  void searchClients(String value) {
    searchQuery.value = value;

    final query = value.trim().toLowerCase();

    if (query.isEmpty) {
      filteredClients.assignAll(clients);
      return;
    }

    filteredClients.assignAll(
      clients.where((client) {
        final name =
            (client['name'] ?? '').toString().toLowerCase();

        final number =
            (client['number'] ?? '').toString().toLowerCase();

        return name.contains(query) || number.contains(query);
      }).toList(),
    );
  }
  void selectClient(Map<String, dynamic> client) {
    selectedClient.value = client;
    searchController.clear();
  searchQuery.value = '';
    isSearching.value = false;

    searchClients('');

    loadStatement();
  }

  void clearSelectedClient() {
    selectedClient.value = null;
    transactions.clear();

    openingBalance.value = 0;
    periodDebts.value = 0;
    periodPayments.value = 0;
    closingBalance.value = 0;
    searchQuery.value = '';
    searchController.clear();
    searchClients('');
  }

  // --------------------------------------------------
  // DATE RANGE
  // --------------------------------------------------

  Future<void> changeFromDate(DateTime date) async {
    if (date.isAfter(toDate.value)) {
      Get.snackbar(
        'Invalid date',
        'Start date cannot be after end date.',
      );
      return;
    }

    fromDate.value = DateTime(date.year, date.month, date.day);

    if (selectedClient.value != null) {
      await loadStatement();
    }
  }

  Future<void> changeToDate(DateTime date) async {
    if (date.isBefore(fromDate.value)) {
      Get.snackbar(
        'Invalid date',
        'End date cannot be before start date.',
      );
      return;
    }

    toDate.value = DateTime(date.year, date.month, date.day);

    if (selectedClient.value != null) {
      await loadStatement();
    }
  }

  // --------------------------------------------------
  // ACCOUNT STATEMENT
  // --------------------------------------------------

  Future<void> loadStatement() async {
    final client = selectedClient.value;

    if (client == null) return;

    try {
      isLoading.value = true;

      final db = await AppDatabase.instance.database;

      final int clientId = client['id'] as int;

      // Start date: beginning of selected day
      final startDate = DateTime(
        fromDate.value.year,
        fromDate.value.month,
        fromDate.value.day,
      );

      // End date: exclusive beginning of the next day
      final endExclusive = DateTime(
        toDate.value.year,
        toDate.value.month,
        toDate.value.day + 1,
      );

      final startKey = startDate.toIso8601String();
      final endKey = endExclusive.toIso8601String();

      // 1. Opening debts before selected period
      final openingDebtsResult = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(debt_amount), 0) AS total
        FROM debts
        WHERE client_id = ?
        AND debt_date < ?
        ''',
        [clientId, startKey],
      );

      // 2. Opening payments before selected period
      final openingPaymentsResult = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(payment), 0) AS total
        FROM payments
        WHERE client_id = ?
        AND payment_date < ?
        ''',
        [clientId, startKey],
      );

      final openingDebts =
          (openingDebtsResult.first['total'] as num).toInt();

      final openingPayments =
          (openingPaymentsResult.first['total'] as num).toInt();

      openingBalance.value = openingDebts - openingPayments;

      // 3. Debts during selected period
      final debtsResult = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(debt_amount), 0) AS total
        FROM debts
        WHERE client_id = ?
        AND debt_date >= ?
        AND debt_date < ?
        ''',
        [clientId, startKey, endKey],
      );

      // 4. Payments during selected period
      final paymentsResult = await db.rawQuery(
        '''
        SELECT COALESCE(SUM(payment), 0) AS total
        FROM payments
        WHERE client_id = ?
        AND payment_date >= ?
        AND payment_date < ?
        ''',
        [clientId, startKey, endKey],
      );

      periodDebts.value =
          (debtsResult.first['total'] as num).toInt();

      periodPayments.value =
          (paymentsResult.first['total'] as num).toInt();

      // 5. Final balance
      closingBalance.value =
          openingBalance.value +
          periodDebts.value -
          periodPayments.value;

      // 6. Transactions during selected period
      final result = await db.rawQuery(
        '''
        SELECT
          id,
          debt_amount AS amount,
          note,
          debt_date AS transaction_date,
          'debt' AS type,
          NULL AS method_payment
        FROM debts
        WHERE client_id = ?
        AND debt_date >= ?
        AND debt_date < ?

        UNION ALL

        SELECT
          id,
          payment AS amount,
          note,
          payment_date AS transaction_date,
          'payment' AS type,
          method_payment
        FROM payments
        WHERE client_id = ?
        AND payment_date >= ?
        AND payment_date < ?

        ORDER BY transaction_date ASC, type ASC
        ''',
        [
          clientId,
          startKey,
          endKey,
          clientId,
          startKey,
          endKey,
        ],
      );

      transactions.assignAll(result);
    } catch (e) {
      debugPrint('Load statement error: $e');

      Get.snackbar(
        'Error',
        'Unable to load account statement.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------------------------
  // HELPERS
  // --------------------------------------------------

  String get clientName =>
      selectedClient.value?['name']?.toString() ?? '';

  String get clientNumber =>
      selectedClient.value?['number']?.toString() ?? '';

  String get clientActivity =>
      selectedClient.value?['activity']?.toString() ?? '';

  String formatAmount(num amount) {
    final value = amount.abs().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      buffer.write(value[i]);

      final remaining = value.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
    }

    return '${amount < 0 ? '-' : ''}${buffer.toString()} دج';
  }

  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String formatTransactionDate(dynamic value) {
    final date = DateTime.tryParse(value.toString());

    if (date == null) return '';

    return formatDate(date);
  }

  String getTransactionType(String type) {
    return type == 'debt' ? 'دين' : 'تسديد';
  }

  String getPaymentMethod(String? method) {
    switch (method) {
      case 'cash':
        return 'نقداً';

      case 'bank_transfer':
        return 'تحويل بنكي';

      case 'cheque':
        return 'صك بنكي';

      default:
        return '';
    }
  }


Future<Uint8List> generateStatementPdf() async {
  final client = selectedClient.value;

  if (client == null) {
    throw Exception('No client selected');
  }

  return await AccountStatementPdfService.generate(
    client: Map<String, dynamic>.from(client),
    transactions: transactions
        .map((transaction) =>
            Map<String, dynamic>.from(transaction))
        .toList(),
    openingBalance: openingBalance.value,
    periodDebts: periodDebts.value,
    periodPayments: periodPayments.value,
    closingBalance: closingBalance.value,
    fromDate: fromDate.value,
    toDate: toDate.value,
  );
}

Future<void> printStatementPdf() async {
  if (!hasClient) return;

  try {
    isExporting.value = true;

    final bytes = await generateStatementPdf();

    await AccountStatementPdfService.printPdf(bytes);
  } catch (e) {
    debugPrint('Print PDF error: $e');

    Get.snackbar(
      'Error',
      'Unable to generate PDF.',
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isExporting.value = false;
  }
}

Future<void> shareStatementPdf() async {
  if (!hasClient) return;

  try {
    isExporting.value = true;

    final bytes = await generateStatementPdf();

    await AccountStatementPdfService.sharePdf(bytes);
  } catch (e) {
    debugPrint('Share PDF error: $e');

    Get.snackbar(
      'Error',
      'Unable to share PDF.',
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isExporting.value = false;
  }
}


  bool get hasClient => selectedClient.value != null;

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
