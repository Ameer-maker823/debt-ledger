import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'database_helper.dart';

class AddCreditSaleScreen extends StatefulWidget {
  final int companyId;
  final Map<String, dynamic>? existingSale;
  const AddCreditSaleScreen({super.key, required this.companyId, this.existingSale});

  @override
  State<AddCreditSaleScreen> createState() => _AddCreditSaleScreenState();
}

class _AddCreditSaleScreenState extends State<AddCreditSaleScreen> {
  final _formKey = GlobalKey<FormState>();
  final billNoController = TextEditingController();
  final amountController = TextEditingController();
  DateTime selectedDate = DateTime.now();
  String? imagePath;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingSale != null) {
      billNoController.text = widget.existingSale!['billNo'] ?? '';
      amountController.text = widget.existingSale!['amount'].toString();
      imagePath = widget.existingSale!['imagePath'];
      if (widget.existingSale!['date'] != null) {
        selectedDate = DateTime.parse(widget.existingSale!['date']);
      }
    }
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1A237E),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => imagePath = picked.path);
  }

  Future<void> saveCreditSale() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isSaving = true);

    final data = {
      'companyId': widget.companyId,
      'billNo': billNoController.text.trim(),
      'date': selectedDate.toIso8601String().substring(0, 10),
      'amount': double.parse(amountController.text.trim()),
      'imagePath': imagePath,
    };

    if (widget.existingSale != null) {
      await DatabaseHelper.instance.updateCreditSale(widget.existingSale!['id'], data);
    } else {
      await DatabaseHelper.instance.insertCreditSale(data);
    }

    setState(() => isSaving = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingSale != null;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Credit Sale' : 'Add Credit Sale'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: billNoController,
                        decoration: const InputDecoration(
                          labelText: 'Bill Number *',
                          prefixIcon: Icon(Icons.receipt, color: Color(0xFF1A237E)),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter bill number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Amount (LKR) *',
                          prefixIcon: Icon(Icons.attach_money, color: Color(0xFF1A237E)),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter amount';
                          }
                          if (double.tryParse(value.trim()) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: pickDate,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, color: Color(0xFF1A237E)),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Date', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                  Text(
                                    selectedDate.toIso8601String().substring(0, 10),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: pickImage,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: imagePath != null ? const Color(0xFF1A237E) : Colors.grey,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: imagePath != null
                              ? Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(File(imagePath!), height: 150, fit: BoxFit.cover),
                              ),
                              const SizedBox(height: 8),
                              const Text('Tap to change image', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          )
                              : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.upload_file, color: Color(0xFF1A237E)),
                              SizedBox(width: 8),
                              Text('Upload Bill Image (Optional)', style: TextStyle(color: Colors.grey, fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveCreditSale,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    isEditing ? 'Update Credit Sale' : 'Save Credit Sale',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}