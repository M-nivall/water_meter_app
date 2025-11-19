import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String baseUrl = 'https://dayax-test-25415830.dev.odoo.com/odoo.com/api/';
  String? _token;

  Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) headers['Authorization'] = 'Bearer ${_token!}';
    print("[ApiService] Headers: $headers");
    return headers;
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    print("[ApiService] Attempting login for user: $username");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}login'),
        headers: _getHeaders(),
        body: jsonEncode({'username': username, 'password': password}),
      );

      print("[ApiService] Login response: ${response.statusCode}");
      final data = _safeJsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        _token = data['token'];
        print("[ApiService] Login successful: ${data['user_name']}");
        return {'success': true, ...data};
      }

      return {'success': false, 'message': data['error'] ?? 'Login failed'};
    } catch (e) {
      print("[ApiService] Login error: $e");
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> logout() async {
    print("[ApiService] Attempting logout");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}logout'),
        headers: _getHeaders(),
      );

      final data = _safeJsonDecode(response.body);
      if (response.statusCode == 200) {
        _token = null;
        return {'success': true, 'message': data['message'] ?? 'Logged out'};
      }

      return {'success': false, 'message': 'Logout failed'};
    } catch (e) {
      _token = null;
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  bool get isAuthenticated => _token != null;

  Future<List<dynamic>> getCustomers() async =>
      _getList('customers', 'Get customers');

  Future<List<dynamic>> getWaterMeters() async =>
      _getList('water_meters', 'Get water meters');

  Future<List<dynamic>> getMeterReadings() async =>
      _getList('meter_readings', 'Get meter readings');

  Future<List<dynamic>> getInvoices() async =>
      _getList('invoices', 'Get invoices');

  Future<Map<String, dynamic>> createCustomer({
    required String name,
    String phone = '',
    String email = '',
    String street = '',
  }) async {
    print("[ApiService] Creating customer: $name");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}create_customer'),
        headers: _getHeaders(),
        body: jsonEncode({
          'name': name,
          'phone': phone,
          'email': email,
          'street': street,
        }),
      );

      final data = _safeJsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, ...data};
      } else if (response.statusCode == 401) {
        _token = null;
        return {'success': false, 'message': 'Authentication required'};
      }

      return {
        'success': false,
        'message': data['error'] ?? 'Failed to create customer',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> createWaterMeter({
    required String name,
    required int partnerId,
    String? installDate,
    String location = '',
    String note = '',
  }) async {
    print(
      "[ApiService] Creating water meter: $name for partner ID: $partnerId",
    );

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}create_water_meter'),
        headers: _getHeaders(),
        body: jsonEncode({
          'name': name,
          'partner_id': partnerId,
          'install_date': installDate,
          'location': location,
          'note': note,
        }),
      );
      final data = _safeJsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, ...data};
      } else if (response.statusCode == 401) {
        _token = null;
        return {'success': false, 'message': 'Authentication required'};
      }
      return {
        'success': false,
        'message': data['error'] ?? 'Failed to create water meter',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> createMeterReading({
    required int meterId,
    required int partnerId,
    required int productId,
    required double newReading,
    String? date,
  
  }) async {
    print("[ApiService] Creating meter reading for meter ID: $meterId");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}create_meter_reading'),
        headers: _getHeaders(),
        body: jsonEncode({
          'meter_id': meterId,
          'partner_id': partnerId,
          'product_id': productId,
          'new_reading': newReading,
          'date': date,
        }),
      );

      final data = _safeJsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, ...data};
      } else if (response.statusCode == 401) {
        _token = null;
        return {'success': false, 'message': 'Authentication required'};
      }

      return {
        'success': false,
        'message': data['error'] ?? 'Failed to create meter reading',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> confirmMeterReading(int readingId) async =>
      _postSimple('confirm_meter_reading', {
        'reading_id': readingId,
      }, 'confirm meter reading');

  Future<Map<String, dynamic>> createInvoiceFromReading(int readingId) async =>
      _postSimple('create_invoice_from_reading', {
        'reading_id': readingId,
      }, 'create invoice from reading');

  Future<Map<String, dynamic>> deactivateWaterMeter({
    required int meterId,
    required double oldFinalReading,
  }) async => _postSimple('deactivate_water_meter', {
    'meter_id': meterId,
    'old_final_reading': oldFinalReading,
  }, 'deactivate water meter');

  Future<Map<String, dynamic>> createInvoice({
    required int partnerId,
    required String partnerName,
    required double previousReading,
    required double newReading,
    required double pricePerUnit,
    bool meterReplaced = false,
    double oldFinalReading = 0.0,
    double newInitialReading = 0.0,
  }) async {
    print("[ApiService] Creating invoice for $partnerName");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}create_invoice'),
        headers: _getHeaders(),
        body: jsonEncode({
          'partner_id': partnerId,
          'partner_name': partnerName,
          'previous_reading': previousReading,
          'new_reading': newReading,
          'price_per_unit': pricePerUnit,
          'meter_replaced': meterReplaced,
          'old_final_reading': oldFinalReading,
          'new_initial_reading': newInitialReading,
        }),
      );

      final data = _safeJsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, ...data};
      } else if (response.statusCode == 401) {
        _token = null;
        return {'success': false, 'message': 'Authentication required'};
      }

      return {
        'success': false,
        'message': data['error'] ?? 'Failed to create invoice',
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> createInvoiceLegacy({
    required int partnerId,
    required String partnerName,
    required double previousReading,
    required double newReading,
    required double pricePerUnit,
  }) => createInvoice(
    partnerId: partnerId,
    partnerName: partnerName,
    previousReading: previousReading,
    newReading: newReading,
    pricePerUnit: pricePerUnit,
  );

  void saveToken(String token) => _token = token;
  String? getToken() => _token;
  void clearToken() => _token = null;

  Future<List<dynamic>> _getList(String endpoint, String label) async {
    print("[ApiService] Fetching $label");
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: _getHeaders(),
      );
      if (response.statusCode == 200) {
        final data = _safeJsonDecode(response.body);
        return data is List ? data : [];
      } else if (response.statusCode == 401) {
        _token = null;
      }
      return [];
    } catch (e) {
      print("[ApiService] $label error: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>> _postSimple(
    String endpoint,
    Map<String, dynamic> body,
    String label,
  ) async {
    print("[ApiService] Processing $label");
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: _getHeaders(),
        body: jsonEncode(body),
      );

      final data = _safeJsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, ...data};
      } else if (response.statusCode == 401) {
        _token = null;
        return {'success': false, 'message': 'Authentication required'};
      }
      return {'success': false, 'message': data['error'] ?? 'Operation failed'};
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  dynamic _safeJsonDecode(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return {};
    }
  }
}
