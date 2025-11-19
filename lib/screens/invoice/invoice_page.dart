// screens/invoice/invoice_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/menu.dart';
import '../../services/api_service.dart';
import '../payment/payment_page.dart';

class Invoice {
  final String id;
  final DateTime date;
  final String customer;
  final double amount;
  final String status;
  final double previousReading;
  final double newReading;
  final double consumption;

  Invoice({
    required this.id,
    required this.date,
    required this.customer,
    required this.amount,
    required this.status,
    required this.previousReading,
    required this.newReading,
    required this.consumption,
  });

  // Factory constructor for dummy data
  factory Invoice.dummy() {
    return Invoice(
      id: 'INV000',
      date: DateTime.now(),
      customer: 'Dummy Customer',
      amount: 0.0,
      status: 'draft',
      previousReading: 0.0,
      newReading: 0.0,
      consumption: 0.0,
    );
  }

  // Helper function to safely parse a value as double
  static double _safeParseDouble(dynamic value, [double defaultValue = 0.0]) {
    if (value == null) return defaultValue;
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed ?? defaultValue;
    }
    // If it's a boolean or any other type, return default
    return defaultValue;
  }

  // Factory constructor from JSON
  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: (json['name'] ?? json['id']?.toString()) ?? 'Unknown',
      date:
          DateTime.tryParse(
            json['invoice_date']?.toString() ??
                DateTime.now().toIso8601String(),
          ) ??
          DateTime.now(),
      customer: (json['partner_id'] is List && json['partner_id'].length >= 2)
          ? json['partner_id'][1]?.toString() ?? 'Unknown Customer'
          : json['partner_name']?.toString() ?? 'Unknown Customer',
      amount: _safeParseDouble(json['amount_total'], 0.0),
      status: json['state']?.toString() ?? 'draft',
      previousReading:
          _safeParseDouble(json['previous_reading'], 0.0) +
          _safeParseDouble(json['previous_meter_reading'], 0.0),
      newReading:
          _safeParseDouble(json['new_reading'], 0.0) +
          _safeParseDouble(json['new_meter_reading'], 0.0),
      consumption:
          _safeParseDouble(json['consumption'], 0.0) +
          _safeParseDouble(json['quantity'], 0.0),
    );
  }

  // Add copyWith method for easier updates
  Invoice copyWith({
    String? id,
    DateTime? date,
    String? customer,
    double? amount,
    String? status,
    double? previousReading,
    double? newReading,
    double? consumption,
  }) {
    return Invoice(
      id: id ?? this.id,
      date: date ?? this.date,
      customer: customer ?? this.customer,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      previousReading: previousReading ?? this.previousReading,
      newReading: newReading ?? this.newReading,
      consumption: consumption ?? this.consumption,
    );
  }
}

class InvoiceSummaryPage extends StatefulWidget {
  const InvoiceSummaryPage({super.key});

  @override
  _InvoiceSummaryPageState createState() => _InvoiceSummaryPageState();
}

class _InvoiceSummaryPageState extends State<InvoiceSummaryPage> {
  List<Invoice> _invoices = [];
  List<Invoice> _filteredInvoices = [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _sortColumnIndex = 0;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _loadInvoices();
  }

  Future<void> _loadInvoices() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final invoiceData = await apiService.getInvoices();
      setState(() {
        _invoices = invoiceData.map((json) => Invoice.fromJson(json)).toList();
        _filteredInvoices = List.from(_invoices);
        _isLoading = false;
        _sortInvoices();
      });
    } catch (e) {
      print('Error loading invoices: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error loading invoices')));
    }
  }

  void _filterInvoices(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredInvoices = List.from(_invoices);
      } else {
        _filteredInvoices = _invoices.where((invoice) {
          return invoice.id.toLowerCase().contains(query.toLowerCase()) ||
              invoice.customer.toLowerCase().contains(query.toLowerCase()) ||
              invoice.status.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
      _sortInvoices();
    });
  }

  void _sortInvoices() {
    setState(() {
      _filteredInvoices.sort((a, b) {
        int cmp;
        // Use helper function to ensure numeric comparison
        double getNumericValue(Invoice inv, String field) {
          switch (field) {
            case 'amount':
              return inv.amount;
            case 'previousReading':
              return inv.previousReading;
            case 'newReading':
              return inv.newReading;
            case 'consumption':
              return inv.consumption;
            default:
              return 0.0;
          }
        }

        switch (_sortColumnIndex) {
          case 0:
            cmp = a.id.compareTo(b.id);
            break;
          case 1:
            cmp = a.date.compareTo(b.date);
            break;
          case 2:
            cmp = a.customer.compareTo(b.customer);
            break;
          case 3: // Amount
            cmp = getNumericValue(
              a,
              'amount',
            ).compareTo(getNumericValue(b, 'amount'));
            break;
          case 4:
            cmp = a.status.compareTo(b.status);
            break;
          case 5: // Previous Reading
            cmp = getNumericValue(
              a,
              'previousReading',
            ).compareTo(getNumericValue(b, 'previousReading'));
            break;
          case 6: // New Reading
            cmp = getNumericValue(
              a,
              'newReading',
            ).compareTo(getNumericValue(b, 'newReading'));
            break;
          case 7: // Consumption
            cmp = getNumericValue(
              a,
              'consumption',
            ).compareTo(getNumericValue(b, 'consumption'));
            break;
          default:
            cmp = 0;
        }
        return _sortAscending ? cmp : -cmp;
      });
    });
  }

  // Add method to get status color
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'posted':
        return Colors.green;
      case 'draft':
        return Colors.orange;
      case 'cancel':
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 50),
        child: Column(
          children: [
            AppBarWidget(title: 'Invoice Summary'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.blue),
                    onPressed: _loadInvoices,
                    tooltip: 'Refresh Invoices',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search invoices...',
                prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.blue[50],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: _filterInvoices,
            ),
          ),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: _filteredInvoices.isEmpty
                  ? const Center(
                      child: Text(
                        'No invoices found',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: DataTable(
                          sortColumnIndex: _sortColumnIndex,
                          sortAscending: _sortAscending,
                          columns: [
                            DataColumn(
                              label: const Text('ID'),
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex = columnIndex;
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            DataColumn(
                              label: const Text('Date'),
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex = columnIndex;
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            DataColumn(
                              label: const Text('Customer'),
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex = columnIndex;
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            DataColumn(
                              label: const Text('Prev Reading'),
                              numeric: true,
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex =
                                      5; // Corresponds to prev reading column
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            DataColumn(
                              label: const Text('New Reading'),
                              numeric: true,
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex =
                                      6; // Corresponds to new reading column
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            DataColumn(
                              label: const Text('Consumption'),
                              numeric: true,
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex =
                                      7; // Corresponds to consumption column
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            DataColumn(
                              label: const Text('Amount'),
                              numeric: true,
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex =
                                      3; // Corresponds to amount column
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            DataColumn(
                              label: const Text('Status'),
                              onSort: (columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex =
                                      4; // Corresponds to status column
                                  _sortAscending = ascending;
                                  _sortInvoices();
                                });
                              },
                            ),
                            const DataColumn(label: Text('Actions')),
                          ],
                          rows: _filteredInvoices.map((invoice) {
                            return DataRow(
                              cells: [
                                DataCell(Text(invoice.id)),
                                DataCell(
                                  Text(
                                    '${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
                                  ),
                                ),
                                DataCell(Text(invoice.customer)),
                                DataCell(
                                  Text(
                                    invoice.previousReading.toStringAsFixed(2),
                                  ),
                                ),
                                DataCell(
                                  Text(invoice.newReading.toStringAsFixed(2)),
                                ),
                                DataCell(
                                  Text(
                                    '${invoice.consumption.toStringAsFixed(2)} m³',
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '\$${invoice.amount.toStringAsFixed(2)}',
                                  ),
                                ),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(
                                        invoice.status,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      invoice.status,
                                      style: TextStyle(
                                        color: _getStatusColor(invoice.status),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.payment,
                                          color: Colors.green,
                                          size: 20,
                                        ),
                                        onPressed: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                PaymentPage(invoice: invoice),
                                          ),
                                        ),
                                        tooltip: 'Make Payment',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}
