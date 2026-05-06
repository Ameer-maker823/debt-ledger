import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart';
import 'database_helper.dart';

class ExportService {
  static String _formatAmount(double amount) {
    return amount.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
    );
  }

  // PDF Export for single company
  static Future<void> exportCompanyPdf({
    required Map<String, dynamic> company,
    required List<Map<String, dynamic>> creditSales,
    required List<Map<String, dynamic>> payments,
    required double totalCredit,
    required double totalPayments,
    required double balance,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.indigo900,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'DebtLedger',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Company Report — ${company['name']}',
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 14,
                  ),
                ),
                pw.Text(
                  'Generated: ${DateTime.now().toIso8601String().substring(0, 10)}',
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Company Details',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              pw.TableRow(children: [
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Name',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold))),
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(company['name'] ?? '')),
              ]),
              pw.TableRow(children: [
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Address',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold))),
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(company['address'] ?? '')),
              ]),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text('Summary',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              pw.TableRow(
                decoration:
                const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Total Credit',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                          'LKR ${_formatAmount(totalCredit)}')),
                ],
              ),
              pw.TableRow(children: [
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text('Total Paid',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold))),
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                        'LKR ${_formatAmount(totalPayments)}')),
              ]),
              pw.TableRow(
                decoration:
                const pw.BoxDecoration(color: PdfColors.red50),
                children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Balance Due',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                          'LKR ${_formatAmount(balance)}',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.red))),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text('Credit Sales',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(1),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration:
                const pw.BoxDecoration(color: PdfColors.indigo100),
                children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Bill No',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Date',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Amount',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                ],
              ),
              ...creditSales.map((sale) => pw.TableRow(children: [
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(sale['billNo'] ?? '')),
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(sale['date'] ?? '')),
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                        'LKR ${_formatAmount((sale['amount'] as num).toDouble())}')),
              ])),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text('Payments Received',
              style: pw.TextStyle(
                  fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration:
                const pw.BoxDecoration(color: PdfColors.green100),
                children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Date',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Amount',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                ],
              ),
              ...payments.map((payment) => pw.TableRow(children: [
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(payment['date'] ?? '')),
                pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Text(
                        'LKR ${_formatAmount((payment['amount'] as num).toDouble())}')),
              ])),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // PDF Export for all companies
  static Future<void> exportAllCompaniesPdf() async {
    final db = DatabaseHelper.instance;
    final companies = await db.getAllCompanies();
    final totalBalance = await db.getTotalBalance();

    List<Map<String, dynamic>> companyData = [];
    for (var company in companies) {
      final sales = await db.getCreditSales(company['id']);
      final pays = await db.getPayments(company['id']);
      final bal = await db.getCompanyBalance(company['id']);
      double tc = 0;
      double tp = 0;
      for (var s in sales) {
        tc += (s['amount'] as num).toDouble();
      }
      for (var p in pays) {
        tp += (p['amount'] as num).toDouble();
      }
      companyData.add({
        'name': company['name'],
        'address': company['address'],
        'totalCredit': tc,
        'totalPaid': tp,
        'balance': bal,
      });
    }

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.indigo900,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('DebtLedger',
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text('All Companies Report',
                    style: const pw.TextStyle(
                        color: PdfColors.white, fontSize: 14)),
                pw.Text(
                    'Generated: ${DateTime.now().toIso8601String().substring(0, 10)}',
                    style: const pw.TextStyle(
                        color: PdfColors.white, fontSize: 11)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.red50,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Total Outstanding',
                    style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold)),
                pw.Text('LKR ${_formatAmount(totalBalance)}',
                    style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.red)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(3),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
            },
            children: [
              pw.TableRow(
                decoration:
                const pw.BoxDecoration(color: PdfColors.indigo100),
                children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Company',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Total Credit',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Total Paid',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text('Balance',
                          style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold))),
                ],
              ),
              ...companyData.map((data) => pw.TableRow(
                children: [
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(data['name'] ?? '')),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                          'LKR ${_formatAmount(data['totalCredit'])}')),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                          'LKR ${_formatAmount(data['totalPaid'])}')),
                  pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                          'LKR ${_formatAmount(data['balance'])}',
                          style: pw.TextStyle(
                              color: (data['balance'] as double) > 0
                                  ? PdfColors.red
                                  : PdfColors.green))),
                ],
              )),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // Excel Export for all companies
  static Future<void> exportAllCompaniesExcel() async {
    final db = DatabaseHelper.instance;
    final companies = await db.getAllCompanies();

    final excel = Excel.createExcel();
    final sheet = excel['Summary'];

    sheet.appendRow([
      TextCellValue('Company'),
      TextCellValue('Address'),
      TextCellValue('Total Credit (LKR)'),
      TextCellValue('Total Paid (LKR)'),
      TextCellValue('Balance (LKR)'),
    ]);

    for (var company in companies) {
      final sales = await db.getCreditSales(company['id']);
      final pays = await db.getPayments(company['id']);
      final bal = await db.getCompanyBalance(company['id']);
      double tc = 0;
      double tp = 0;
      for (var s in sales) {
        tc += (s['amount'] as num).toDouble();
      }
      for (var p in pays) {
        tp += (p['amount'] as num).toDouble();
      }

      sheet.appendRow([
        TextCellValue(company['name'] ?? ''),
        TextCellValue(company['address'] ?? ''),
        DoubleCellValue(tc),
        DoubleCellValue(tp),
        DoubleCellValue(bal),
      ]);

      final companySheet = excel[company['name']];
      companySheet.appendRow([
        TextCellValue('Bill No'),
        TextCellValue('Date'),
        TextCellValue('Amount (LKR)'),
        TextCellValue('Type'),
      ]);

      for (var sale in sales) {
        companySheet.appendRow([
          TextCellValue(sale['billNo'] ?? ''),
          TextCellValue(sale['date'] ?? ''),
          DoubleCellValue((sale['amount'] as num).toDouble()),
          TextCellValue('Credit Sale'),
        ]);
      }

      for (var payment in pays) {
        companySheet.appendRow([
          TextCellValue(''),
          TextCellValue(payment['date'] ?? ''),
          DoubleCellValue((payment['amount'] as num).toDouble()),
          TextCellValue('Payment'),
        ]);
      }
    }

    excel.delete('Sheet1');

    final dir = Directory('/storage/emulated/0/Download');
    final path =
        '${dir.path}/DebtLedger_${DateTime.now().toIso8601String().substring(0, 10)}.xlsx';
    final fileBytes = excel.save();
    if (fileBytes != null) {
      File(path).writeAsBytesSync(fileBytes);
    }
  }

  // Excel Export for single company
  static Future<void> exportCompanyExcel({
    required Map<String, dynamic> company,
    required List<Map<String, dynamic>> creditSales,
    required List<Map<String, dynamic>> payments,
    required double totalCredit,
    required double totalPayments,
    required double balance,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel[company['name']];

    sheet.appendRow([
      TextCellValue('COMPANY REPORT — ${company['name']}')
    ]);
    sheet.appendRow([TextCellValue('')]);
    sheet.appendRow([
      TextCellValue('Total Credit'),
      DoubleCellValue(totalCredit),
    ]);
    sheet.appendRow([
      TextCellValue('Total Paid'),
      DoubleCellValue(totalPayments),
    ]);
    sheet.appendRow([
      TextCellValue('Balance Due'),
      DoubleCellValue(balance),
    ]);
    sheet.appendRow([TextCellValue('')]);

    sheet.appendRow([TextCellValue('CREDIT SALES')]);
    sheet.appendRow([
      TextCellValue('Bill No'),
      TextCellValue('Date'),
      TextCellValue('Amount (LKR)'),
    ]);
    for (var sale in creditSales) {
      sheet.appendRow([
        TextCellValue(sale['billNo'] ?? ''),
        TextCellValue(sale['date'] ?? ''),
        DoubleCellValue((sale['amount'] as num).toDouble()),
      ]);
    }

    sheet.appendRow([TextCellValue('')]);

    sheet.appendRow([TextCellValue('PAYMENTS RECEIVED')]);
    sheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Amount (LKR)'),
    ]);
    for (var payment in payments) {
      sheet.appendRow([
        TextCellValue(payment['date'] ?? ''),
        DoubleCellValue((payment['amount'] as num).toDouble()),
      ]);
    }

    excel.delete('Sheet1');

    final dir = Directory('/storage/emulated/0/Download');
    final path =
        '${dir.path}/${company['name']}_${DateTime.now().toIso8601String().substring(0, 10)}.xlsx';
    final fileBytes = excel.save();
    if (fileBytes != null) {
      File(path).writeAsBytesSync(fileBytes);
    }
  }
}