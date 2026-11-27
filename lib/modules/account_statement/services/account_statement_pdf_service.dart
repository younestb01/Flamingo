
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class AccountStatementPdfService {
  static const PdfColor navy = PdfColor(0.09, 0.17, 0.30);
  static const PdfColor green = PdfColor(0.13, 0.71, 0.53);
  static const PdfColor lightBackground =
      PdfColor(0.96, 0.97, 0.99);
  static const PdfColor grey = PdfColor(0.54, 0.58, 0.64);
  static const PdfColor red = PdfColor(0.85, 0.30, 0.34);

  static Future<Uint8List> generate({
    required Map<String, dynamic> client,
    required List<Map<String, dynamic>> transactions,
    required int openingBalance,
    required int periodDebts,
    required int periodPayments,
    required int closingBalance,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    final arabicFont = pw.Font.ttf(
      await rootBundle.load(
        'assets/fonts/arabic/NotoNaskhArabic-Regular.ttf',
      ),
    );
    final latinFont = pw.Font.ttf(
      await rootBundle.load(
        'assets/fonts/Times New Roman.ttf',
      ),
);

    final document = pw.Document();

    final formatter = NumberFormat('#,##0', 'en_US');
    final dateFormatter = DateFormat('dd/MM/yyyy', 'en_US');

    String formatAmount(int value) {
      return '${formatter.format(value)} دج';
    }

    String formatDate(String value) {
      final parsed = DateTime.tryParse(value);
      if (parsed == null) return value;
      return dateFormatter.format(parsed);
    }

  final theme = pw.ThemeData.withFont(
  base: arabicFont,
  bold: arabicFont,
  fontFallback: [latinFont],
);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(32),

        header: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(bottom: 12),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(
                  color: green,
                  width: 2,
                ),
              ),
            ),
            child: pw.Row(
              mainAxisAlignment:
                  pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'FLAMINGO',
                  textDirection: pw.TextDirection.ltr,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: navy,
                  ),
                ),
                pw.Text(
                  'كشف حساب الزبون',
                  style: pw.TextStyle(
                    fontSize: 17,
                    fontWeight: pw.FontWeight.bold,
                    color: navy,
                  ),
                ),
              ],
            ),
          );
        },

        footer: (context) {
          return pw.Container(
            alignment: pw.Alignment.center,
            margin: const pw.EdgeInsets.only(top: 15),
            child: pw.Text(
              'Flamingo - ${context.pageNumber} / ${context.pagesCount}',
              textDirection: pw.TextDirection.ltr,
              style: const pw.TextStyle(
                fontSize: 9,
                color: grey,
              ),
            ),
          );
        },

        build: (context) {
          final rows = _buildTransactionRows(
            transactions: transactions,
            openingBalance: openingBalance,
            formatAmount: formatAmount,
            formatDate: formatDate,
          );

          return [
            pw.SizedBox(height: 20),

            // Client information
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(15),
              decoration: pw.BoxDecoration(
                color: lightBackground,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment:
                    pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    (client['name'] ?? '').toString(),
                    textDirection: pw.TextDirection.ltr,
                    textAlign: pw.TextAlign.right,
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  if ((client['number'] ?? '')
                      .toString()
                      .isNotEmpty)
                    pw.Text(
                      'رقم الهاتف: ${client['number']}',
                    ),
                  if ((client['activity'] ?? '')
                      .toString()
                      .isNotEmpty)
                    pw.Text(
                      'النشاط: ${client['activity']}',
                    ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'الفترة: ${dateFormatter.format(fromDate)} - ${dateFormatter.format(toDate)}',
                    style: const pw.TextStyle(
                      fontSize: 10,
                      color: grey,
                    ),
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            // Summary
            pw.Table(
              border: pw.TableBorder.all(
                color: PdfColors.grey300,
                width: 0.5,
              ),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(1.5),
              },
              children: [
                _summaryRow(
                  'الرصيد الافتتاحي',
                  formatAmount(openingBalance),
                ),
                _summaryRow(
                  'إجمالي الديون',
                  formatAmount(periodDebts),
                ),
                _summaryRow(
                  'إجمالي التسديدات',
                  formatAmount(periodPayments),
                ),
                _summaryRow(
                  'الرصيد النهائي',
                  formatAmount(closingBalance),
                  isFinal: true,
                ),
              ],
            ),

            pw.SizedBox(height: 25),

            pw.Text(
              'تفاصيل العمليات',
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: navy,
              ),
            ),

            pw.SizedBox(height: 10),

            // Transactions
            pw.TableHelper.fromTextArray(
              headers: [
                'التاريخ',
                'البيان',
                'مدين',
                'دائن',
                'الرصيد',
              ],
               
              data: rows,
              headerDecoration: const pw.BoxDecoration(
                color: navy,
              ),
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9,
                
              ),
              cellStyle: const pw.TextStyle(
                fontSize: 8,
              ),
              cellAlignment: pw.Alignment.center,
              headerAlignment: pw.Alignment.center,
              border: pw.TableBorder.all(
                color: PdfColors.grey300,
                width: 0.5,
              ),
              oddRowDecoration: const pw.BoxDecoration(
                color: lightBackground,
              ),
              cellPadding: const pw.EdgeInsets.all(7),
            ),

            pw.SizedBox(height: 20),

            // Final balance
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: lightBackground,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment:
                    pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'الرصيد النهائي المستحق',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  pw.Text(
                    formatAmount(closingBalance),
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: green,
                    ),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );

    return document.save();
  }

  static pw.TableRow _summaryRow(
    String label,
    String value, {
    bool isFinal = false,
  }) {
    return pw.TableRow(
      decoration: isFinal
          ? const pw.BoxDecoration(color: lightBackground)
          : null,
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(9),
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isFinal
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
            ),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(9),
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: isFinal ? green : navy,
            ),
          ),
        ),
      ],
    );
  }

  static List<List<String>> _buildTransactionRows({
    required List<Map<String, dynamic>> transactions,
    required int openingBalance,
    required String Function(int) formatAmount,
    required String Function(String) formatDate,
  }) {
    int balance = openingBalance;

    final rows = <List<String>>[];

    rows.add([
      '-',
      'الرصيد الافتتاحي',
      '-',
      '-',
      formatAmount(balance),
    ]);

    for (final transaction in transactions) {
      final type = transaction['type']?.toString() ?? '';

      final isDebt = type == 'debt';

      final value = (transaction['amount'] as num).toInt();

      balance += isDebt ? value : -value;

      final note = (transaction['note'] ?? '')
          .toString()
          .trim();

      final method = (transaction['method_payment'] ?? '')
          .toString();

      String description = isDebt ? 'دين' : 'تسديد';

      if (note.isNotEmpty) {
        description += '\n$note';
      }

      if (!isDebt && method.isNotEmpty) {
        description += '\n${_paymentMethodLabel(method)}';
      }

      rows.add([
        formatDate(
          transaction['transaction_date'].toString(),
        ),
        description,
        isDebt ? formatAmount(value) : '-',
        isDebt ? '-' : formatAmount(value),
        formatAmount(balance),
      ]);
    }

    return rows;
  }

  static String _paymentMethodLabel(String method) {
    switch (method) {
      case 'cash':
        return 'نقداً';
      case 'bank_transfer':
        return 'تحويل بنكي';
      case 'cheque':
        return 'صك';
      default:
        return method;
    }
  }

  static Future<void> printPdf(Uint8List bytes) async {
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: 'Flamingo_Account_Statement.pdf',
    );
  }

  static Future<void> sharePdf(Uint8List bytes) async {
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Flamingo_Account_Statement.pdf',
    );
  }
  
}

