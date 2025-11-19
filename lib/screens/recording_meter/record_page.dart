import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/menu.dart';
import '../../services/api_service.dart';
import '../invoice/invoice_page.dart';

class RecordDetailsPage extends StatefulWidget {
  final Map<String, dynamic> customer;
  const RecordDetailsPage({super.key, required this.customer});
  @override
  _RecordDetailsPageState createState() => _RecordDetailsPageState();
}

class _RecordDetailsPageState extends State<RecordDetailsPage> {
  final TextEditingController currentReadingController =
      TextEditingController();
  final TextEditingController _oldFinalReadingController =
      TextEditingController();
  final TextEditingController _newInitialReadingController =
      TextEditingController();

  late String partnerName;
  late int partnerId;
  late String meterNumber;
  late double previousReading;
  late double pricePerUnit;
  late List<Map<String, dynamic>> readingHistory;

  double consumption = 0.0;
  double totalAmount = 0.0;
  bool _isMeterReplaced = false; // NEW STATE VARIABLE

  @override
  void initState() {
    super.initState();
    partnerName = widget.customer['name'];
    partnerId = widget.customer['id'] ?? 1;
    meterNumber = widget.customer['meter'] ?? 'MTR001';
    previousReading = (widget.customer['prev'] as num?)?.toDouble() ?? 0.0;
    pricePerUnit = (widget.customer['price'] as num?)?.toDouble() ?? 10.0;
    readingHistory = List<Map<String, dynamic>>.from(
      widget.customer['history'] ?? [],
    );
  }

  @override
  void dispose() {
    currentReadingController.dispose();
    _oldFinalReadingController.dispose();
    _newInitialReadingController.dispose();
    super.dispose();
  }

  void calculateAmount() {
    final current = double.tryParse(currentReadingController.text) ?? 0.0;
    setState(() {
      consumption = current - previousReading;
      totalAmount = consumption > 0 ? consumption * pricePerUnit : 0.0;
    });
  }

  void _validateAndSaveReading() async {
    final currentReadingText = currentReadingController.text;

    // Validate current reading
    if (currentReadingText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter current reading')),
      );
      return;
    }
    final currentReading = double.tryParse(currentReadingText);
    if (currentReading == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid number')),
      );
      return;
    }

    // Validate meter replacement fields if applicable
    if (_isMeterReplaced) {
      final oldFinalText = _oldFinalReadingController.text;
      final newInitialText = _newInitialReadingController.text;

      if (oldFinalText.isEmpty || newInitialText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please enter both old final and new initial readings',
            ),
          ),
        );
        return;
      }

      final oldFinal = double.tryParse(oldFinalText);
      final newInitial = double.tryParse(newInitialText);

      if (oldFinal == null || newInitial == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please enter valid numbers for old final and new initial readings',
            ),
          ),
        );
        return;
      }

      if (oldFinal < previousReading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Old final reading cannot be less than previous reading',
            ),
          ),
        );
        return;
      }

      if (currentReading < newInitial) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Current reading cannot be less than new initial reading',
            ),
          ),
        );
        return;
      }
    } else {
      // Normal validation
      if (currentReading < previousReading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Current reading cannot be less than previous reading',
            ),
          ),
        );
        return;
      }
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Creating invoice..."),
            ],
          ),
        );
      },
    );

    // Create invoice using REST API
    final apiService = Provider.of<ApiService>(context, listen: false);
    try {
      final result = await apiService.createInvoice(
        partnerId: partnerId,
        partnerName: partnerName,
        previousReading: previousReading,
        newReading: currentReading,
        pricePerUnit: pricePerUnit,
        meterReplaced: _isMeterReplaced,
        oldFinalReading: _isMeterReplaced
            ? double.tryParse(_oldFinalReadingController.text) ?? 0.0
            : 0.0,
        newInitialReading: _isMeterReplaced
            ? double.tryParse(_newInitialReadingController.text) ?? 0.0
            : 0.0,
      );

      // Close loading dialog
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (result['success'] == true) {
        // Show success dialog
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Success'),
              content: Text(
                'Invoice ${result['invoiceNumber']} created successfully!'
                'Amount: KES ${totalAmount.toStringAsFixed(2)}'
                'Consumption: ${consumption.toStringAsFixed(2)} m³',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InvoiceSummaryPage(),
                      ),
                      (route) => route.settings.name == '/dashboard',
                    );
                  },
                  child: const Text('View Invoices'),
                ),
              ],
            );
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${result['message']}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating invoice: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      appBar: AppBarWidget(title: 'Record Reading for $partnerName'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Partner: $partnerName',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Meter Number: $meterNumber',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Previous Reading: $previousReading m³',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // METER REPLACEMENT TOGGLE
            SwitchListTile(
              title: const Text(
                'Meter Replaced?',
                style: TextStyle(fontFamily: 'Poppins'),
              ),
              value: _isMeterReplaced,
              onChanged: (bool value) {
                setState(() {
                  _isMeterReplaced = value;
                });
              },
              activeThumbColor: Colors.blue,
            ),

            // CONDITIONAL FIELDS FOR METER REPLACEMENT
            if (_isMeterReplaced) ...[
              TextField(
                controller: _oldFinalReadingController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Old Meter Final Reading (m³)',
                  labelStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.blueGrey,
                  ),
                  prefixIcon: const Icon(
                    Icons.water_drop,
                    color: Colors.orange,
                  ),
                  filled: true,
                  fillColor: Colors.orange[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _newInitialReadingController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'New Meter Initial Reading (m³)',
                  labelStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.blueGrey,
                  ),
                  prefixIcon: const Icon(Icons.water_drop, color: Colors.green),
                  filled: true,
                  fillColor: Colors.green[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              // NORMAL CURRENT READING FIELD
              TextField(
                controller: currentReadingController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Current Reading (m³)',
                  labelStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.blueGrey,
                  ),
                  prefixIcon: const Icon(Icons.water_drop, color: Colors.blue),
                  filled: true,
                  fillColor: Colors.blue[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: (_) => calculateAmount(),
              ),
            ],

            const SizedBox(height: 16),

            // SHOW CURRENT READING FIELD ONLY IF NOT REPLACED
            if (!_isMeterReplaced) ...[
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            "Consumption",
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              color: Colors.blueGrey,
                            ),
                          ),
                          Text(
                            "${consumption.toStringAsFixed(2)} m³",
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.blueGrey.withOpacity(0.3),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            "Total Amount",
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              color: Colors.blueGrey,
                            ),
                          ),
                          Text(
                            "KES ${totalAmount.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),
            const Text(
              'Reading History',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 8),
            readingHistory.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No reading history available',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: readingHistory.map((record) {
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[50],
                            child: const Icon(
                              Icons.history,
                              color: Colors.blue,
                            ),
                          ),
                          title: Text(
                            "Reading: ${record['reading']} m³",
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            "Date: ${record['date']}",
                            style: const TextStyle(fontFamily: 'Poppins'),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                onPressed: _validateAndSaveReading,
                child: const Text(
                  'Save Reading & Create Invoice',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
