import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/utilities/currency_formatter.dart';
import '../../core/utilities/khata_calculator.dart';
import '../models/expense_model.dart';
import '../models/member_model.dart';
import '../models/payment_model.dart';
import '../repositories/khata_repository.dart';

class ReportService {
  ReportService(this._repository);

  final KhataRepository _repository;

  Future<File> generateMonthlyPdf({
    required String monthKey,
    required List<MemberModel> members,
    required List<ExpenseModel> expenses,
    required List<PaymentModel> payments,
    required GroupKhataSummary summary,
  }) async {
    final doc = pw.Document();
    final memberMap = {for (final m in members) m.id: m.name};
    final dateFmt = DateFormat('yyyy-MM-dd');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text(
              'Handi Khata - Monthly Report ($monthKey)',
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Total Expenses: ${CurrencyFormatter.formatPkr(summary.totalExpenses)}',
          ),
          pw.Text(
            'Total Payments: ${CurrencyFormatter.formatPkr(summary.totalPayments)}',
          ),
          pw.Text(
            'Outstanding Balance: ${CurrencyFormatter.formatPkr(summary.outstandingBalance)}',
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Member Summary (${summary.calculationMode == CalculationMode.equalSplit ? "Equal Split" : "Individual"})',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Member',
              'Direct Exp',
              'Share',
              'Paid',
              'Balance',
            ],
            data: summary.memberSummaries.map((m) {
              return [
                m.member.name,
                CurrencyFormatter.formatPkr(m.directExpenses),
                CurrencyFormatter.formatPkr(m.expenseShare),
                CurrencyFormatter.formatPkr(m.totalPayments),
                CurrencyFormatter.formatPkr(m.remainingBalance),
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Expenses (${expenses.length})',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Date',
              'Item',
              'Category',
              'Member',
              'Qty',
              'Amount',
            ],
            data: expenses.map((e) {
              return [
                dateFmt.format(e.purchaseDate),
                e.itemName,
                e.categoryName,
                memberMap[e.memberId] ?? e.memberId,
                '${e.quantity} ${e.unit}',
                CurrencyFormatter.formatPkr(e.totalAmount),
              ];
            }).toList(),
          ),
          if (payments.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              'Payments (${payments.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: const ['Date', 'Member', 'Method', 'Amount'],
              data: payments.map((pay) {
                return [
                  dateFmt.format(pay.paymentDate),
                  memberMap[pay.memberId] ?? pay.memberId,
                  pay.paymentMethod,
                  CurrencyFormatter.formatPkr(pay.amount),
                ];
              }).toList(),
            ),
          ],
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'handi_khata_$monthKey.pdf'));
    await file.writeAsBytes(await doc.save());
    return file;
  }

  Future<File> generateMonthlyExcel({
    required String monthKey,
    required List<MemberModel> members,
    required List<ExpenseModel> expenses,
    required List<PaymentModel> payments,
  }) async {
    final excel = Excel.createExcel();
    final memberMap = {for (final m in members) m.id: m.name};
    final dateFmt = DateFormat('yyyy-MM-dd');

    final expenseSheet = excel['Expenses'];
    expenseSheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Item'),
      TextCellValue('Category'),
      TextCellValue('Member'),
      TextCellValue('Purchased By'),
      TextCellValue('Paid By'),
      TextCellValue('Quantity'),
      TextCellValue('Unit'),
      TextCellValue('Total PKR'),
      TextCellValue('Notes'),
    ]);

    for (final e in expenses) {
      expenseSheet.appendRow([
        TextCellValue(dateFmt.format(e.purchaseDate)),
        TextCellValue(e.itemName),
        TextCellValue(e.categoryName),
        TextCellValue(memberMap[e.memberId] ?? e.memberId),
        TextCellValue(memberMap[e.purchasedById] ?? e.purchasedById),
        TextCellValue(memberMap[e.paidById] ?? e.paidById),
        DoubleCellValue(e.quantity),
        TextCellValue(e.unit),
        DoubleCellValue(e.totalAmount),
        TextCellValue(e.notes),
      ]);
    }

    final paymentSheet = excel['Payments'];
    paymentSheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Member'),
      TextCellValue('Method'),
      TextCellValue('Amount PKR'),
      TextCellValue('Notes'),
    ]);

    for (final pay in payments) {
      paymentSheet.appendRow([
        TextCellValue(dateFmt.format(pay.paymentDate)),
        TextCellValue(memberMap[pay.memberId] ?? pay.memberId),
        TextCellValue(pay.paymentMethod),
        DoubleCellValue(pay.amount),
        TextCellValue(pay.notes),
      ]);
    }

    excel.delete('Sheet1');
    final bytes = excel.encode();
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'handi_khata_$monthKey.xlsx'));
    await file.writeAsBytes(bytes ?? <int>[]);
    return file;
  }

  Future<File> createLocalBackupFile() async {
    final payload = await _repository.exportBackupPayload();
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File(p.join(dir.path, 'handi_khata_backup_$stamp.json'));
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
    return file;
  }

  Future<List<File>> listLocalBackupFiles() async {
    final dir = await getApplicationDocumentsDirectory();
    if (!await dir.exists()) return const [];
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => p.basename(f.path).startsWith('handi_khata_backup_'))
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    return files;
  }

  Future<void> restoreFromBackupFile(File file) async {
    final content = await file.readAsString();
    final decoded = jsonDecode(content) as Map<String, dynamic>;
    await _repository.restoreBackupPayload(decoded);
  }

  Future<void> shareSummaryText({
    required String monthKey,
    required GroupKhataSummary summary,
  }) async {
    final buffer = StringBuffer()
      ..writeln('*Handi Khata Summary ($monthKey)*')
      ..writeln(
        'Total Expenses: ${CurrencyFormatter.formatPkr(summary.totalExpenses)}',
      )
      ..writeln(
        'Total Payments: ${CurrencyFormatter.formatPkr(summary.totalPayments)}',
      )
      ..writeln(
        'Outstanding: ${CurrencyFormatter.formatPkr(summary.outstandingBalance)}',
      )
      ..writeln('\n*Members:*');
    for (final m in summary.memberSummaries) {
      buffer.writeln(
        '- ${m.member.name}: Share ${CurrencyFormatter.formatPkr(m.expenseShare)} | Paid ${CurrencyFormatter.formatPkr(m.totalPayments)} | Bal ${CurrencyFormatter.formatPkr(m.remainingBalance)}',
      );
    }
    await Share.share(buffer.toString(), subject: 'Handi Khata $monthKey');
  }

  Future<void> shareFile(File file, {String? text}) async {
    await Share.shareXFiles([XFile(file.path)], text: text);
  }
}
