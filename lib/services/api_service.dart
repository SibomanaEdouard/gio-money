import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  static const String baseUrl = 'https://gio.money/api';

  // Registration API
  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool agree,
  }) async {
          try {
        // Use lowercase field names as per successful API response
        final requestBody = {
          'firstname': firstName,
          'lastname': lastName,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'agree': agree ? 'true' : 'false',
        };
        
        // Debug: Print the request body
        print('Request Body: ${jsonEncode(requestBody)}');
        print('Request URL: $baseUrl/register');
        
        final response = await http.post(
          Uri.parse('$baseUrl/register'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode(requestBody),
        ).timeout(const Duration(seconds: 30));

              // Debug: Print response details
        print('Response Status: ${response.statusCode}');
        print('Response Headers: ${response.headers}');
        print('Response Body: ${response.body}');
        
        final data = jsonDecode(response.body);
        
        // Debug: Print the response for troubleshooting
        print('API Response: $data');

      // Check if the API returned an error status
      if (data['status'] == 'error') {
        print('API Error Response: $data');
        List<String> errorMessages = [];
        
        if (data['message'] != null) {
          if (data['message'] is Map && data['message']['error'] != null) {
            if (data['message']['error'] is List) {
              errorMessages = List<String>.from(data['message']['error']);
            } else if (data['message']['error'] is String) {
              errorMessages = [data['message']['error']];
            }
          } else if (data['message'] is String) {
            errorMessages = [data['message']];
          }
        }
        
        if (errorMessages.isEmpty) {
          errorMessages = ['Registration failed'];
        }
        
        return {
          'success': false,
          'errors': errorMessages,
        };
      }

      // Check if the API returned a success status
      if (data['status'] == 'success') {
        return {
          'success': true,
          'data': data['data'],
          'token': data['data']['access_token'],
          'user': data['data']['user'],
        };
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'data': data,
        };
      } else {
        return {
          'success': false,
          'errors': data['errors'] ?? {'general': ['Registration failed']},
        };
      }
    } catch (e) {
      print('Network Error: $e');
      return {
        'success': false,
        'errors': ['Network error: $e'],
      };
    }
  }

  // Login API
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final requestBody = {
        'username': email, // Add username field as requested
        'email': email,
        'password': password,
      };
      
      // Debug: Print the request body
      print('Login Request Body: ${jsonEncode(requestBody)}');
      print('Login Request URL: $baseUrl/login');
      
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      // Debug: Print response details
      print('Login Response Status: ${response.statusCode}');
      print('Login Response Body: ${response.body}');
      
      final data = jsonDecode(response.body);
      
      // Debug: Print the response for troubleshooting
      print('Login API Response: $data');

      // Check if the API returned an error status
      if (data['status'] == 'error') {
        print('Login API Error Response: $data');
        List<String> errorMessages = [];
        
        if (data['message'] != null) {
          if (data['message'] is Map && data['message']['error'] != null) {
            if (data['message']['error'] is List) {
              errorMessages = List<String>.from(data['message']['error']);
            } else if (data['message']['error'] is String) {
              errorMessages = [data['message']['error']];
            }
          } else if (data['message'] is String) {
            errorMessages = [data['message']];
          }
        }
        
        if (errorMessages.isEmpty) {
          errorMessages = ['Login failed'];
        }
        
        return {
          'success': false,
          'errors': errorMessages,
        };
      }

      // Check if the API returned a success status
      if (data['status'] == 'success') {
        return {
          'success': true,
          'data': data['data'],
          'token': data['data']['access_token'],
          'user': data['data']['user'],
        };
      }

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': data,
        };
      } else {
        return {
          'success': false,
          'errors': data['errors'] ?? {'general': ['Login failed']},
        };
      }
    } catch (e) {
      print('Login Network Error: $e');
      return {
        'success': false,
        'errors': ['Network error: $e'],
      };
    }
  }

  // Get user balance
  static Future<Map<String, dynamic>> getBalance() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching balance...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/balance'),
        headers: headers,
      );
      
      print('Balance Response Status: ${response.statusCode}');
      print('Balance Response Body: ${response.body}');
      
      // Handle 404 - route doesn't exist yet
      if (response.statusCode == 404) {
        print('Balance API route not found (404) - using fallback balance');
        return {
          'success': true,
          'balance': 0.0, // Fallback to 0 balance
          'isFallback': true,
        };
      }
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Balance API Response: $data');
        
        // Check for account verification error
        if (data['status'] == 'error' && data['remark'] == 'unverified') {
          return {
            'success': false,
            'error': 'verification_required',
            'message': data['message']['error'][0] ?? 'You need to verify your account first. Please logout and re-login',
          };
        }
        
        // Check if data contains balance
        if (data['status'] == 'success' && data['data'] != null) {
          return {
            'success': true,
            'balance': data['data']['balance'] ?? 0.0,
          };
        }
        
        // Handle direct balance response (without status wrapper)
        if (data['balance'] != null) {
          return {
            'success': true,
            'balance': data['balance'],
          };
        }
        
        // Handle other error cases
        if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']['error'][0] ?? 'Failed to fetch balance',
          };
        }
        
        return {
          'success': false,
          'error': 'unknown_response',
          'message': 'Unexpected response format',
        };
      } else {
        print('Balance API Error: ${response.statusCode}');
        return {
          'success': false,
          'error': 'http_error',
          'message': 'Failed to fetch balance',
        };
      }
    } catch (e) {
      print('Balance API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> getTransactions() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching transactions...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/transactions'),
        headers: headers,
      );
      
      print('Transactions Response Status: ${response.statusCode}');
      print('Transactions Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Transactions API Response: $data');
        
        // Check for account verification error
        if (data['status'] == 'error' && data['remark'] == 'unverified') {
          return {
            'success': false,
            'error': 'verification_required',
            'message': data['message']['error'][0] ?? 'You need to verify your account first. Please logout and re-login',
          };
        }
        
        // Check if data contains transactions array
        if (data['status'] == 'success' && data['data'] is List) {
          return {
            'success': true,
            'data': data['data'],
          };
        }
        
        // Handle other error cases
        if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']['error'][0] ?? 'Failed to fetch transactions',
          };
        }
        
        return {
          'success': false,
          'error': 'unknown_response',
          'message': 'Unexpected response format',
        };
      } else {
        print('Transactions API Error: ${response.statusCode}');
        return {
          'success': false,
          'error': 'http_error',
          'message': 'Failed to fetch transactions',
        };
      }
    } catch (e) {
      print('Transactions API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }
} 