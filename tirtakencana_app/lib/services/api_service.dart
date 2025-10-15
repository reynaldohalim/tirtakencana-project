import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'http://127.0.0.1:8000/api'; // 10.0.2.2 is Android emulator localhost alias

  // Method to fetch all customers with their TTH details, with optional filter by CustID
  Future<List<Map<String, dynamic>>> getCustomers({String? custId}) async {
    String url = '$_baseUrl/customers';
    if (custId != null && custId.isNotEmpty && custId != 'all') {
      url += '?cust_id=$custId';
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success']) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to load customers');
        }
      } else {
        throw Exception('Failed to load customers. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching customers: $e');
      throw Exception('Failed to connect to the server or fetch data: $e');
    }
  }

  // Method to fetch the list of customers for the filter dropdown
  Future<List<Map<String, dynamic>>> getCustomersForFilter() async {
    const String url = '$_baseUrl/customers-for-filter';
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success']) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to load customer filter list');
        }
      } else {
        throw Exception('Failed to load customer filter list. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching customer filter list: $e');
      throw Exception('Failed to connect to the server or fetch filter data: $e');
    }
  }

  // Method to update TTH status (receive or reject)
  // Future<bool> updateTTHStatus(int tthId, String action, {String? failedReason}) async {
  //   final url = '$_baseUrl/tths/$tthId/update-status';
  //   final Map<String, dynamic> body = {'action': action};

  //   if (action == 'reject' && failedReason != null) {
  //     body['FailedReason'] = failedReason;
  //   }

  //   try {
  //     final response = await http.post(
  //       Uri.parse(url),
  //       headers: {'Content-Type': 'application/json'},
  //       body: json.encode(body),
  //     );

  //     print('Response status code: ${response.statusCode}');
  //     print('Response body: ${response.body}');

  //     if (response.statusCode == 200) {
  //       // Check if response is HTML (error page) instead of JSON
  //       if (response.body.trim().startsWith('<!DOCTYPE html>') || 
  //           response.body.trim().startsWith('<html>')) {
  //         throw Exception('Server returned HTML error page instead of JSON. Check Laravel route configuration.');
  //       }

  //       try {
  //         final Map<String, dynamic> responseData = json.decode(response.body);
  //         return responseData['success'] ?? false;
  //       } catch (e) {
  //         throw Exception('Invalid JSON response from server: ${response.body.substring(0, 100)}...');
  //       }
  //     } else {
  //       // Try to parse error response
  //       try {
  //         final Map<String, dynamic> errorData = json.decode(response.body);
  //         throw Exception(errorData['message'] ?? 'Failed to update TTH status. Status code: ${response.statusCode}');
  //       } catch (e) {
  //         if (response.body.trim().startsWith('<!DOCTYPE html>') || 
  //             response.body.trim().startsWith('<html>')) {
  //           throw Exception('Server error: HTML response returned. Check Laravel URL: $url');
  //         }
  //         throw Exception('Failed to update TTH status. Status code: ${response.statusCode}, Response: ${response.body}');
  //       }
  //     }
  //   } catch (e) {
  //     print('Error updating TTH status: $e');
  //     if (e is Exception) {
  //       rethrow;
  //     }

  //     throw Exception('Failed to connect to the server or update data: $e');
  //   }
  // }

  Future<bool> updateTTHStatus(int tthId, String action, {String? failedReason}) async {
    final url = '$_baseUrl/tths/$tthId/update-status';
    final Map<String, dynamic> body = {'action': action};

    if (action == 'reject' && failedReason != null) {
      body['FailedReason'] = failedReason;
    }

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      // Check if response is HTML (error page)
      if (response.body.trim().startsWith('<!DOCTYPE html>') || 
          response.body.trim().startsWith('<html>')) {
        throw Exception('Server returned HTML instead of JSON. Check Laravel routes at: $url');
      }

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['success'] ?? false;
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Error updating TTH status: $e');
      throw Exception('Failed to update TTH status: $e');
    }
  }

  // Method to fetch the total gift summary
  Future<List<Map<String, dynamic>>> getTotalGifts() async {
    const String url = '$_baseUrl/total-gifts';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success']) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to load total gifts');
        }
      } else {
        throw Exception('Failed to load total gifts. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching total gifts: $e');
      throw Exception('Failed to connect to the server or fetch total gifts: $e');
    }
  }
}
