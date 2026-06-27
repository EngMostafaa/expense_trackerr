// lib/services/excel_service.dart

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/expense.dart';
import '../utils/helpers.dart';

class ExcelService {
  Future<File> generateExpenseExcel(
    List<Expense> expenses,
    String userName,
  ) async {
    final buffer = StringBuffer();

    // ✅ إضافة BOM عشان يدعم العربية في Excel
    buffer.write('\u{FEFF}');

    // إضافة العنوان
    buffer.writeln('تقرير المصاريف');
    buffer.writeln('المستخدم: $userName');
    buffer.writeln(
      'تاريخ التقرير: ${DateTime.now().toLocal().toString().split(' ')[0]}',
    );
    buffer.writeln('');

    // إضافة رأس الجدول
    buffer.writeln('المسلسل,العنوان,الفئة,المبلغ,التاريخ,الوصف');

    // إضافة البيانات
    for (var i = 0; i < expenses.length; i++) {
      final expense = expenses[i];
      buffer.writeln(
        '${i + 1},'
        '"${expense.title}",'
        '"${expense.category.displayName}",'
        '${expense.amount},'
        '"${Helpers.formatDate(expense.date)}",'
        '"${expense.description ?? ''}"',
      );
    }

    // إضافة الإجمالي
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    buffer.writeln('');
    buffer.writeln('إجمالي المصاريف,$total');

    // حفظ الملف
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/expenses_report.csv');
    await file.writeAsString(buffer.toString());

    return file;
  }

  Future<void> shareExcel(File file) async {
    await Share.shareXFiles([
      XFile(file.path),
    ], text: '📊 تقرير المصاريف الخاص بي (CSV - يفتح في Excel)');
  }
}
