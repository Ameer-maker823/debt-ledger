import 'package:flutter/material.dart';
import 'dart:io';
import 'database_helper.dart';
import 'add_credit_sale_screen.dart';
import 'add_payment_screen.dart';
import 'edit_company_screen.dart';
import 'export_service.dart';

class CompanyDetailScreen extends StatefulWidget {
  final Map<String, dynamic> company;
  const CompanyDetailScreen({super.key, required this.company});

  @override
  State<CompanyDetailScreen> createState() => _CompanyDetailScreenState();
}

class _CompanyDetailScreenState extends State<CompanyDetailScreen> {
  List<Map<String, dynamic>> creditSales = [];
  List<Map<String, dynamic>> payments = [];
  double balance = 0;
  double totalCredit = 0;
  double totalPayments = 0;
  late Map<String, dynamic> company;

  String _sortBy = 'date';
  bool _ascending = false;

  @override
  void initState() {
    super.initState();
    company = widget.company;
    loadData();
  }

  String _formatAmount(double amount) {
    return amount.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
    );
  }

  Future<void> loadData() async {
    final db = DatabaseHelper.instance;
    final id = company['id'];
    final sales = await db.getCreditSales(id);
    final pays = await db.getPayments(id);
    final bal = await db.getCompanyBalance(id);

    double tc = 0;
    double tp = 0;
    for (var s in sales) tc += (s['amount'] as num).toDouble();
    for (var p in pays) tp += (p['amount'] as num).toDouble();

    setState(() {
      creditSales = sales;
      payments = pays;
      balance = bal;
      totalCredit = tc;
      totalPayments = tp;
    });
  }

  List<Map<String, dynamic>> _sortList(List<Map<String, dynamic>> list) {
    final sorted = [...list];
    sorted.sort((a, b) {
      if (_sortBy == 'date') {
        final dateA = a['date'] ?? '';
        final dateB = b['date'] ?? '';
        return _ascending ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
      } else {
        final amountA = (a['amount'] as num).toDouble();
        final amountB = (b['amount'] as num).toDouble();
        return _ascending
            ? amountA.compareTo(amountB)
            : amountB.compareTo(amountA);
      }
    });
    return sorted;
  }

  List<Map<String, dynamic>> get _allTransactions {
    final sales = creditSales.map((s) => {...s, 'type': 'sale'}).toList();
    final pays = payments.map((p) => {...p, 'type': 'payment'}).toList();
    return _sortList([...sales, ...pays]);
  }

  void _showSortMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sort By',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SortButton(
                    label: 'Date',
                    icon: Icons.calendar_today,
                    selected: _sortBy == 'date',
                    onTap: () {
                      setState(() => _sortBy = 'date');
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SortButton(
                    label: 'Amount',
                    icon: Icons.attach_money,
                    selected: _sortBy == 'amount',
                    onTap: () {
                      setState(() => _sortBy = 'amount');
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SortButton(
                    label: 'Ascending',
                    icon: Icons.arrow_upward,
                    selected: _ascending,
                    onTap: () {
                      setState(() => _ascending = true);
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SortButton(
                    label: 'Descending',
                    icon: Icons.arrow_downward,
                    selected: !_ascending,
                    onTap: () {
                      setState(() => _ascending = false);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _viewImage(String imagePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _ImageViewScreen(imagePath: imagePath),
      ),
    );
  }

  void _showExportMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export — ${company['name']}',
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Generate a report for this company',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A237E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.picture_as_pdf,
                    color: Color(0xFF1A237E)),
              ),
              title: const Text('Export as PDF',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Print or share company report'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () async {
                Navigator.pop(context);
                try {
                  await ExportService.exportCompanyPdf(
                    company: company,
                    creditSales: creditSales,
                    payments: payments,
                    totalCredit: totalCredit,
                    totalPayments: totalPayments,
                    balance: balance,
                  );
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
            ),
            const Divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.table_chart,
                    color: Color(0xFF4CAF50)),
              ),
              title: const Text('Export as Excel',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Detailed spreadsheet report'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () async {
                Navigator.pop(context);
                try {
                  await ExportService.exportCompanyExcel(
                    company: company,
                    creditSales: creditSales,
                    payments: payments,
                    totalCredit: totalCredit,
                    totalPayments: totalPayments,
                    balance: balance,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Excel file saved to Downloads!'),
                        backgroundColor: Color(0xFF4CAF50),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> deleteCompany() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Company'),
        content: Text(
            'Are you sure you want to delete ${company['name']}? All records will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deleteCompany(company['id']);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _allTransactions;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
            decoration: const BoxDecoration(
              color: Color(0xFF1A237E),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    Expanded(
                      child: Text(
                        company['name'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _showSortMenu,
                      icon: const Icon(Icons.sort, color: Colors.white70),
                    ),
                    IconButton(
                      onPressed: _showExportMenu,
                      icon: const Icon(Icons.ios_share, color: Colors.white70),
                    ),
                    IconButton(
                      onPressed: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EditCompanyScreen(company: company),
                          ),
                        );
                        if (updated == true) {
                          final companies =
                          await DatabaseHelper.instance.getAllCompanies();
                          final updatedCompany = companies.firstWhere(
                                  (c) => c['id'] == company['id'],
                              orElse: () => company);
                          setState(() => company = updatedCompany);
                        }
                      },
                      icon: const Icon(Icons.edit, color: Colors.white70),
                    ),
                    IconButton(
                      onPressed: deleteCompany,
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.white70),
                    ),
                  ],
                ),
                if (company['address'] != null &&
                    company['address'].isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 48, top: 4),
                    child: Text(
                      company['address'],
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Total Credit',
                        value: 'LKR ${_formatAmount(totalCredit)}',
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Total Paid',
                        value: 'LKR ${_formatAmount(totalPayments)}',
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Balance',
                        value: 'LKR ${_formatAmount(balance)}',
                        color: balance > 0
                            ? const Color(0xFFFF8A80)
                            : const Color(0xFF69F0AE),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${all.length} Transactions',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A237E),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      _ascending ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'By $_sortBy',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: all.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No transactions yet',
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('Tap + to add credit sale or payment',
                      style:
                      TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: all.length,
              itemBuilder: (context, index) {
                final item = all[index];
                final isSale = item['type'] == 'sale';
                final imagePath =
                isSale ? item['imagePath'] : item['receiptPath'];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: GestureDetector(
                      onTap: imagePath != null
                          ? () => _viewImage(imagePath)
                          : null,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: isSale
                            ? const Color(0xFF1A237E)
                            : const Color(0xFF4CAF50),
                        backgroundImage: imagePath != null
                            ? FileImage(File(imagePath))
                            : null,
                        child: imagePath == null
                            ? Icon(
                          isSale
                              ? Icons.receipt
                              : Icons.payments,
                          color: Colors.white,
                          size: 18,
                        )
                            : null,
                      ),
                    ),
                    title: Text(
                      isSale
                          ? 'Bill #${item['billNo']}'
                          : 'Payment received',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    subtitle: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isSale
                                ? const Color(0xFF1A237E)
                                .withOpacity(0.1)
                                : const Color(0xFF4CAF50)
                                .withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isSale ? 'Credit' : 'Payment',
                            style: TextStyle(
                              fontSize: 10,
                              color: isSale
                                  ? const Color(0xFF1A237E)
                                  : const Color(0xFF4CAF50),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(item['date'] ?? '',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    trailing: SizedBox(
                      width: 130,
                      child: Text(
                        'LKR ${_formatAmount((item['amount'] as num).toDouble())}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isSale
                              ? const Color(0xFFE53935)
                              : const Color(0xFF4CAF50),
                        ),
                      ),
                    ),
                    onTap: () async {
                      if (isSale) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddCreditSaleScreen(
                                companyId: company['id'],
                                existingSale: item),
                          ),
                        );
                      } else {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddPaymentScreen(
                                companyId: company['id'],
                                existingPayment: item),
                          ),
                        );
                      }
                      loadData();
                    },
                    onLongPress: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(
                              'Delete ${isSale ? 'Credit Sale' : 'Payment'}'),
                          content: Text(
                              'Delete this ${isSale ? 'credit sale' : 'payment'}?'),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('Cancel')),
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text('Delete',
                                    style:
                                    TextStyle(color: Colors.red))),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        if (isSale) {
                          await DatabaseHelper.instance
                              .deleteCreditSale(item['id']);
                        } else {
                          await DatabaseHelper.instance
                              .deletePayment(item['id']);
                        }
                        loadData();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'payment',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddPaymentScreen(companyId: company['id']),
                ),
              );
              loadData();
            },
            backgroundColor: const Color(0xFF4CAF50),
            child: const Icon(Icons.payments, color: Colors.white),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'credit',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddCreditSaleScreen(companyId: company['id']),
                ),
              );
              loadData();
            },
            backgroundColor: const Color(0xFF1A237E),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _ImageViewScreen extends StatelessWidget {
  final String imagePath;
  const _ImageViewScreen({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('View Image'),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.file(File(imagePath)),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SortButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF1A237E)
              : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? const Color(0xFF1A237E)
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: selected ? Colors.white : Colors.grey, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}