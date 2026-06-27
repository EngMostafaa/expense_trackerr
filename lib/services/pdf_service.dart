// lib/services/pdf_service.dart

import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/expense.dart';
import '../utils/helpers.dart';

class PDFService {
  Future<File> generateExpensePDF(
    List<Expense> expenses,
    String userName,
  ) async {
    // تحميل الخطوط العربية
    final regularFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Cairo-Regular.ttf'),
    );

    final boldFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Cairo-Bold.ttf'),
    );

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
    );

    // الإحصائيات
    final totalExpenses = expenses.fold<double>(0, (sum, e) => sum + e.amount);

    final expenseCount = expenses.length;

    final averageExpense = expenseCount > 0 ? totalExpenses / expenseCount : 0;

    // تجميع الفئات
    final Map<String, double> categoryMap = {};

    for (final expense in expenses) {
      final category = expense.category.displayName;
      categoryMap[category] = (categoryMap[category] ?? 0) + expense.amount;
    }

    final topCategory = categoryMap.isNotEmpty
        ? categoryMap.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : 'لا يوجد';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return [
            // العنوان
            _rtl(
              pw.Header(
                level: 0,
                child: pw.Text(
                  'تقرير المصاريف',
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue900,
                  ),
                ),
              ),
            ),

            _rtl(
              pw.Text(
                'تاريخ التقرير: ${DateTime.now().toString().split(' ')[0]}',
                style: const pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.grey600,
                ),
              ),
            ),

            pw.SizedBox(height: 20),

            // الملخص
            _rtl(
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.blue100),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'ملخص المصاريف',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),

                    pw.SizedBox(height: 12),

                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _summary(
                          'إجمالي المصاريف',
                          Helpers.formatCurrency(totalExpenses),
                          PdfColors.red,
                        ),
                        _summary(
                          'عدد المصاريف',
                          expenseCount.toString(),
                          PdfColors.blue,
                        ),
                        _summary(
                          'متوسط الصرف',
                          Helpers.formatCurrency(averageExpense.toDouble()),
                          PdfColors.orange,
                        ),
                      ],
                    ),

                    pw.SizedBox(height: 10),

                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        _summary('أعلى فئة', topCategory, PdfColors.green),
                        _summary('المستخدم', userName, PdfColors.purple),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            pw.SizedBox(height: 20),

            // توزيع الفئات
            _rtl(
              pw.Text(
                'التوزيع حسب الفئة',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 10),

            ...categoryMap.entries.map((entry) {
              final percentage = totalExpenses > 0
                  ? (entry.value / totalExpenses) * 100
                  : 0.0;

              return _rtl(
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(entry.key),
                        pw.Text(
                          '${Helpers.formatCurrency(entry.value)} '
                          '(${percentage.toStringAsFixed(1)}%)',
                        ),
                      ],
                    ),

                    pw.SizedBox(height: 4),

                    pw.Container(
                      width: 300,
                      height: 8,
                      decoration: pw.BoxDecoration(
                        color: PdfColors.grey300,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: pw.Container(
                          width: (300.0 * percentage / 100.0).clamp(0.0, 300.0),
                          height: 8,
                          decoration: pw.BoxDecoration(
                            color: PdfColors.blue,
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),

                    pw.SizedBox(height: 10),
                  ],
                ),
              );
            }).toList(),

            pw.SizedBox(height: 20),

            // الجدول
            _rtl(
              pw.Text(
                'قائمة المصاريف',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 10),

            _rtl(
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                columnWidths: {
                  0: const pw.FixedColumnWidth(35),
                  1: const pw.FlexColumnWidth(3),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FlexColumnWidth(2),
                  4: const pw.FlexColumnWidth(2),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.blue100,
                    ),
                    children: [
                      _headerCell('#'),
                      _headerCell('العنوان'),
                      _headerCell('الفئة'),
                      _headerCell('التاريخ'),
                      _headerCell('المبلغ'),
                    ],
                  ),

                  ...expenses.asMap().entries.map((entry) {
                    final expense = entry.value;

                    return pw.TableRow(
                      children: [
                        _cell((entry.key + 1).toString()),
                        _cell(expense.title),
                        _cell(expense.category.displayName),
                        _cell(Helpers.formatDate(expense.date)),
                        _cell(
                          Helpers.formatCurrency(expense.amount),
                          color: PdfColors.red,
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),

            pw.SizedBox(height: 20),

            _rtl(
              pw.Text(
                'تم إنشاء التقرير بواسطة Smart Expense Tracker',
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                ),
              ),
            ),
          ];
        },
      ),
    );

    final directory = await getTemporaryDirectory();

    final file = File('${directory.path}/expenses_report.pdf');

    await file.writeAsBytes(await pdf.save());

    return file;
  }

  Future<void> previewPDF(File file) async {
    await Printing.sharePdf(
      bytes: await file.readAsBytes(),
      filename: 'expenses_report.pdf',
    );
  }

  Future<void> sharePDF(File file) async {
    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'تقرير المصاريف الخاص بي');
  }

  pw.Widget _rtl(pw.Widget child) {
    return pw.Directionality(textDirection: pw.TextDirection.rtl, child: child);
  }

  pw.Widget _summary(String title, String value, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  pw.Widget _headerCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
      ),
    );
  }

  pw.Widget _cell(String text, {PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(fontSize: 11, color: color ?? PdfColors.black),
      ),
    );
  }
}
