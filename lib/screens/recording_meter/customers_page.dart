// screens/recording_meter/customers_page.dart
import 'package:flutter/material.dart';
import '../../widgets/menu.dart';
import '../../services/api_service.dart';
import 'record_page.dart';
import 'dart:async';

class RecordCustomersPage extends StatefulWidget {
  const RecordCustomersPage({super.key});
  @override
  _RecordCustomersPageState createState() => _RecordCustomersPageState();
}

class _RecordCustomersPageState extends State<RecordCustomersPage> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  List<dynamic> customers = [];
  Map<int, double> customerPreviousReadings =
      {}; // ← Store previous readings by customer ID
  bool isLoading = false;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    searchController.addListener(_onSearchChanged);
    _loadData(); // Load customers + invoices
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      // Load customers
      final customersData = await _apiService.getCustomers();
      // Load invoices to get previous readings
      final invoicesData = await _apiService.getInvoices();
      // Build map: customerId → latest new_reading
      final readingMap = <int, double>{};
      for (var inv in invoicesData) {
        // Safely extract customerId
        int? customerId;
        if (inv['partner_id'] is List && inv['partner_id'].length >= 2) {
          // Try to parse the first element as int
          final idValue = inv['partner_id'][0];
          if (idValue is num) {
            customerId = idValue.toInt();
          } else if (idValue is String) {
            customerId = int.tryParse(idValue);
          }
        } else if (inv['partner_id'] is num) {
          customerId = (inv['partner_id'] as num).toInt();
        } else if (inv['partner_id'] is String) {
          customerId = int.tryParse(inv['partner_id']);
        }
        // Only proceed if customerId is valid
        if (customerId != null) {
          // If not in map, or this invoice is newer, update
          final existing = readingMap[customerId] ?? -1.0;
          final newReading = inv['new_reading'] as double? ?? 0.0;
          if (newReading > existing) {
            readingMap[customerId] = newReading;
          }
        }
      }
      setState(() {
        customers = customersData;
        customerPreviousReadings = readingMap;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load data: $e')));
    }
  }

  void _onSearchChanged() {
    final query = searchController.text;
    setState(() => searchQuery = query.toLowerCase());
    if (query.length > 2 || query.isEmpty) {
      _debouncedSearch(query);
    }
  }

  Timer? _debounceTimer;
  void _debouncedSearch(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _filterCustomers(query);
    });
  }

  void _filterCustomers(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
    });
  }

  Future<void> _addNewCustomer() async {
    final name = await _showTextInputDialog(context, 'Enter Customer Name');
    if (name == null || name.trim().isEmpty) return;
    final meterNumber = await _showTextInputDialog(
      context,
      'Enter Meter Number',
    );
    if (meterNumber == null || meterNumber.trim().isEmpty) return;
    try {
		final result = await _apiService.createCustomer(
		  name: name.trim(),
		  street: meterNumber.trim(),  
	    );
      if (result['success'] == true) {
        final newCustomer = {
          'id': result['id'],
          'name': result['name'],
          'meter_number': result['meter_number'],
          'phone': '',
          'street': '',
        };
        setState(() {
          customers.insert(0, newCustomer);
          // New customer → previous reading = 0.0
          customerPreviousReadings[result['id']] = 0.0;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Customer added: ${result['name']}')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed: ${result['message']}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<String?> _showTextInputDialog(
    BuildContext context,
    String label,
  ) async {
    String? value;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(label),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: 'Enter $label'),
            onChanged: (text) => value = text,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final filteredCustomers = customers.where((customer) {
      final name = (customer['name'] as String?)?.toLowerCase() ?? '';
      final meter = (customer['meter_number'] as String?)?.toLowerCase() ?? '';
      return name.contains(searchQuery) || meter.contains(searchQuery);
    }).toList();
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      appBar: AppBarWidget(title: 'Record Meter Reading'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search by Meter Number or Name',
                prefixIcon: const Icon(Icons.search, color: Colors.blue),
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
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredCustomers.isEmpty
                ? const Center(
                    child: Text(
                      'No customers found',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredCustomers.length,
                    itemBuilder: (context, index) {
                      final customer = filteredCustomers[index];
                      final customerId = customer['id'] as int;
                      final prevReading =
                          customerPreviousReadings[customerId] ?? 0.0;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            customer['name'] ?? 'Unknown',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                'Meter: ${customer['meter_number'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Previous Reading: ${prevReading.toStringAsFixed(2)} m³',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Product: Water Meter Service',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.blue,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RecordDetailsPage(
                                  customer: {
                                    'id': customer['id'],
                                    'name': customer['name'],
                                    'meter': customer['meter_number'],
                                    'prev': prevReading,
                                    'price': 10.0,
                                    'product_id': 15,
                                    'product_name': 'Water Meter Service',
                                    'history': [],
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewCustomer,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}
