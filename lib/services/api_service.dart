import 'dart:convert';
import 'dart:io';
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

  // Social Login API (Google, Facebook, etc.)
  static Future<Map<String, dynamic>> socialLogin({
    required String provider,
    required String accessToken,
  }) async {
    try {
      final requestBody = {
        'provider': provider,
        'token': accessToken, // Changed from 'access_token' to 'token' to match backend expectation
      };
      
      // Debug: Print the request body
      print('Social Login Request Body: ${jsonEncode(requestBody)}');
      print('Social Login Request URL: $baseUrl/social-login');
      
      final response = await http.post(
        Uri.parse('$baseUrl/social-login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      // Debug: Print response details
      print('Social Login Response Status: ${response.statusCode}');
      print('Social Login Response Body: ${response.body}');
      
      final data = jsonDecode(response.body);
      
      // Debug: Print the response for troubleshooting
      print('Social Login API Response: $data');

      // Check if the API returned an error status
      if (data['status'] == 'error') {
        print('Social Login API Error Response: $data');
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
          errorMessages = ['Social login failed'];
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
          'errors': data['errors'] ?? {'general': ['Social login failed']},
        };
      }
    } catch (e) {
      print('Social Login Network Error: $e');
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

  // Dashboard summary (preferred source for balance)
  static Future<Map<String, dynamic>> getDashboard() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching dashboard...');

      final response = await http
          .get(Uri.parse('$baseUrl/dashboard'), headers: headers)
          .timeout(const Duration(seconds: 30));

      print('Dashboard Response: ${response.statusCode} - ${response.body}');

      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final dashboardData = data['data'] ?? {};
        // Try common shapes: {data: {balance: ...}} or {balance: ...}
        final balance = (dashboardData['balance'] ?? data['balance'] ?? 0.0);
        return {
          'success': true,
          'balance': (balance is num) ? balance.toDouble() : double.tryParse(balance.toString()) ?? 0.0,
          'data': dashboardData,
        };
      }

      // If API reports error
      String message = 'Failed to fetch dashboard';
      if (data['message'] != null) {
        final msg = data['message'];
        if (msg is Map && msg['error'] != null) {
          message = (msg['error'] is List) ? (msg['error'] as List).join(', ') : msg['error'].toString();
        } else if (msg is String) {
          message = msg;
        }
      }
      return {
        'success': false,
        'message': message,
        'remark': data['remark'],
      };
    } catch (e) {
      print('Dashboard API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // =========================
  // Account Settings APIs
  // =========================

  static Future<Map<String, dynamic>> getTwoFactorStatus() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final res = await http
          .get(Uri.parse('$baseUrl/twofactor'), headers: headers)
          .timeout(const Duration(seconds: 30));
      print('2FA Status: ${res.statusCode} - ${res.body}');
      final data = jsonDecode(res.body);
      if (data['status'] == 'success') {
        return {
          'success': true,
          'data': data['data'] ?? data,
        };
      }
      return {
        'success': false,
        'message': _extractErrorMessage(data) ?? 'Failed to fetch 2FA status',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> enableTwoFactor({
    required String key,
    required String code,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final body = jsonEncode({'key': key, 'code': code});
      final res = await http
          .post(Uri.parse('$baseUrl/twofactor/enable'), headers: headers, body: body)
          .timeout(const Duration(seconds: 30));
      print('2FA Enable: ${res.statusCode} - ${res.body}');
      final data = jsonDecode(res.body);
      if (data['status'] == 'success') {
        return {'success': true, 'message': _extractSuccessMessage(data) ?? 'Two-factor enabled'};
      }
      return {
        'success': false,
        'message': _extractErrorMessage(data) ?? 'Failed to enable two-factor',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> disableTwoFactor({
    required String code,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final body = jsonEncode({'code': code});
      final res = await http
          .post(Uri.parse('$baseUrl/twofactor/disable'), headers: headers, body: body)
          .timeout(const Duration(seconds: 30));
      print('2FA Disable: ${res.statusCode} - ${res.body}');
      final data = jsonDecode(res.body);
      if (data['status'] == 'success') {
        return {'success': true, 'message': _extractSuccessMessage(data) ?? 'Two-factor disabled'};
      }
      return {
        'success': false,
        'message': _extractErrorMessage(data) ?? 'Failed to disable two-factor',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final res = await http
          .post(
            Uri.parse('$baseUrl/change-password'),
            headers: headers,
            body: jsonEncode({
              'current_password': currentPassword,
              'password': newPassword,
              'password_confirmation': confirmPassword,
            }),
          )
          .timeout(const Duration(seconds: 30));
      print('Change Password: ${res.statusCode} - ${res.body}');
      final data = jsonDecode(res.body);
      if (data['status'] == 'success') {
        return {'success': true, 'message': _extractSuccessMessage(data) ?? 'Password updated'};
      }
      return {
        'success': false,
        'message': _extractErrorMessage(data) ?? 'Failed to update password',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> deleteAccount({
    required String password,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final res = await http
          .post(
            Uri.parse('$baseUrl/delete-account'),
            headers: headers,
            body: jsonEncode({'password': password}),
          )
          .timeout(const Duration(seconds: 30));
      print('Delete Account: ${res.statusCode} - ${res.body}');
      final data = jsonDecode(res.body);
      if (data['status'] == 'success') {
        return {
          'success': true,
          'message': _extractSuccessMessage(data) ?? 'Account deletion requested',
        };
      }
      return {
        'success': false,
        'message': _extractErrorMessage(data) ?? 'Failed to delete account',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // =========================
  // Support Tickets (placeholder – endpoints not in api.json)
  // =========================
  static Future<Map<String, dynamic>> openSupportTicket({
    required String subject,
    required String priority, // High | Medium | Low
    required String message,
    List<http.MultipartFile>? attachments,
  }) async {
    // The provided api.json has no ticket endpoints. We return a clear error
    // so the UI can inform the user/client and we can wire real endpoints later.
    return {
      'success': false,
      'error': 'missing_endpoint',
      'message': 'Support Ticket endpoints are not present in api.json. Please provide the API path (e.g., POST /ticket/new or /support/tickets).',
    };
  }

  // =========================
  // Referral System
  // =========================
  static Future<Map<String, dynamic>> getReferees() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final res = await http
          .get(Uri.parse('$baseUrl/referees'), headers: headers)
          .timeout(const Duration(seconds: 30));
      print('Referees: ${res.statusCode} - ${res.body}');
      final data = jsonDecode(res.body);
      if (data['status'] == 'success') {
        final raw = data['data'] ?? data['referees'] ?? [];
        final list = (raw is Map && raw['referees'] is List)
            ? List<Map<String, dynamic>>.from(raw['referees'])
            : (raw is List)
                ? List<Map<String, dynamic>>.from(raw)
                : <Map<String, dynamic>>[];
        return {'success': true, 'referees': list};
      }
      return {
        'success': false,
        'message': _extractErrorMessage(data) ?? 'Failed to load referrals',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // =========================
  // Profile Update (JSON)
  // =========================
  static Future<Map<String, dynamic>> updateProfile({
    required String firstname,
    required String lastname,
    required String address,
    required String city,
    required String state,
    required String zip,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final res = await http
          .post(
            Uri.parse('$baseUrl/profile-setting'),
            headers: headers,
            body: jsonEncode({
              'firstname': firstname,
              'lastname': lastname,
              'address': address,
              'city': city,
              'state': state,
              'zip': zip,
            }),
          )
          .timeout(const Duration(seconds: 30));
      print('Update Profile: ${res.statusCode} - ${res.body}');
      final data = jsonDecode(res.body);
      if (data['status'] == 'success') {
        return {
          'success': true,
          'message': _extractSuccessMessage(data) ?? 'Profile updated successfully',
          'data': data['data'] ?? data,
        };
      }
      return {
        'success': false,
        'message': _extractErrorMessage(data) ?? 'Failed to update profile',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static String? _extractErrorMessage(dynamic data) {
    try {
      final msg = data['message'];
      if (msg is Map && msg['error'] != null) {
        return (msg['error'] is List) ? (msg['error'] as List).join(', ') : msg['error'].toString();
      }
      if (msg is String) return msg;
      return null;
    } catch (_) {
      return null;
    }
  }

  static String? _extractSuccessMessage(dynamic data) {
    try {
      final msg = data['message'];
      if (msg is Map && msg['success'] != null) {
        return (msg['success'] is List) ? (msg['success'] as List).join(', ') : msg['success'].toString();
      }
      if (msg is String) return msg;
      return null;
    } catch (_) {
      return null;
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
        if (data['status'] == 'success' && data['data'] != null) {
          // Handle nested structure: data.data.transactions.data
          if (data['data']['transactions'] != null && data['data']['transactions']['data'] != null) {
            return {
              'success': true,
              'transactions': data['data']['transactions']['data'],
              'pagination': {
                'current_page': data['data']['transactions']['current_page'],
                'total': data['data']['transactions']['total'],
                'per_page': data['data']['transactions']['per_page'],
              },
            };
          }
          // Handle flat structure: data.data (if API changes)
          else if (data['data'] is List) {
            return {
              'success': true,
              'transactions': data['data'],
            };
          }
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

  // KYC APIs
  static Future<Map<String, dynamic>> getUserInfo() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final response = await http.get(
        Uri.parse('$baseUrl/user-info'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('User Info Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch user info',
        };
      }
    } catch (e) {
      print('User Info API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> submitKYC({
    required String documentType,
    required String documentNumber,
    required File frontImage,
    required File backImage,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/kyc-submit'));
      request.headers.addAll(headers);
      
      request.fields['document_type'] = documentType;
      request.fields['document_number'] = documentNumber;
      
      request.files.add(await http.MultipartFile.fromPath('front_image', frontImage.path));
      request.files.add(await http.MultipartFile.fromPath('back_image', backImage.path));

      final streamedResponse = await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);

      print('KYC Submit Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'KYC submitted successfully',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit KYC',
        };
      }
    } catch (e) {
      print('KYC Submit API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Beneficiary APIs
  static Future<Map<String, dynamic>> getOwnBankBeneficiaries() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final response = await http.get(
        Uri.parse('$baseUrl/beneficiary/own'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Own Bank Beneficiaries Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data']?['beneficiaries']?['data'] ?? [],
            'transfer_charge': data['data']?['transfer_charge'],
            'general': data['data']?['general'],
          };
        } else {
          return {
            'success': false,
            'data': [],
            'message': data['message']?['error']?[0] ?? 'Failed to fetch beneficiaries',
          };
        }
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'data': [],
          'message': data['message']?['error']?[0] ?? 'Failed to fetch beneficiaries',
        };
      }
    } catch (e) {
      print('Own Bank Beneficiaries API Exception: $e');
      return {
        'success': false,
        'data': [],
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> getOtherBankBeneficiaries() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final response = await http.get(
        Uri.parse('$baseUrl/beneficiary/other'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Other Bank Beneficiaries Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data']?['beneficiaries']?['data'] ?? [],
            'transfer_charge': data['data']?['transfer_charge'],
            'general': data['data']?['general'],
          };
        } else {
          return {
            'success': false,
            'data': [],
            'message': data['message']?['error']?[0] ?? 'Failed to fetch beneficiaries',
          };
        }
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'data': [],
          'message': data['message']?['error']?[0] ?? 'Failed to fetch beneficiaries',
        };
      }
    } catch (e) {
      print('Other Bank Beneficiaries API Exception: $e');
      return {
        'success': false,
        'data': [],
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> addOwnBankBeneficiary({
    required String accountNumber,
    required String accountName,
    required String shortName,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final requestBody = {
        'account_number': accountNumber,
        'account_name': accountName,
        'short_name': shortName,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/beneficiary/own'),
        headers: headers,
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('Add Own Bank Beneficiary Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Beneficiary added successfully',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to add beneficiary',
        };
      }
    } catch (e) {
      print('Add Own Bank Beneficiary API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> addOtherBankBeneficiary({
    required int bankId,
    required String accountNumber,
    required String accountHolderName,
    required String shortName,
    required String email,
    required String mobile,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final requestBody = {
        'bank_id': bankId,
        'account_number': accountNumber,
        'account_holder_name': accountHolderName,
        'short_name': shortName,
        'email': email,
        'mobile': mobile,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/beneficiary/other'),
        headers: headers,
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('Add Other Bank Beneficiary Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Beneficiary added successfully',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to add beneficiary',
        };
      }
    } catch (e) {
      print('Add Other Bank Beneficiary API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // ========================================
  // TRANSFER APIs
  // ========================================

  // Get transfer history
  static Future<Map<String, dynamic>> getTransferHistory() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final response = await http.get(
        Uri.parse('$baseUrl/transfer/history'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Transfer History Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? [],
          'transfers': data['data']?['transfers'] ?? [],
        };
      } else {
        return {
          'success': false,
          'data': [],
          'transfers': [],
          'message': 'Failed to fetch transfer history',
        };
      }
    } catch (e) {
      print('Transfer History API Exception: $e');
      return {
        'success': false,
        'data': [],
        'transfers': [],
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Own bank transfer request
  static Future<Map<String, dynamic>> ownBankTransferRequest({
    required int beneficiaryId,
    required double amount,
    required String authMode,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final requestBody = {
        'amount': amount,
        'auth_mode': authMode,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/own/transfer/request/$beneficiaryId'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('Own Bank Transfer Request Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Transfer request submitted successfully',
          'transfer_id': data['data']?['id'] ?? data['id'],
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit transfer request',
        };
      }
    } catch (e) {
      print('Own Bank Transfer Request API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Own bank transfer confirm
  static Future<Map<String, dynamic>> ownBankTransferConfirm(int transferId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/own/transfer/confirm/$transferId'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Own Bank Transfer Confirm Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Transfer confirmed successfully',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to confirm transfer',
        };
      }
    } catch (e) {
      print('Own Bank Transfer Confirm API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Other bank transfer request
  static Future<Map<String, dynamic>> otherBankTransferRequest({
    required int beneficiaryId,
    required double amount,
    required String authMode,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final requestBody = {
        'amount': amount,
        'auth_mode': authMode,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/other/transfer/request/$beneficiaryId'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('Other Bank Transfer Request Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Transfer request submitted successfully',
          'transfer_id': data['data']?['id'] ?? data['id'],
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit transfer request',
        };
      }
    } catch (e) {
      print('Other Bank Transfer Request API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Other bank transfer confirm
  static Future<Map<String, dynamic>> otherBankTransferConfirm(int transferId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/other/transfer/confirm/$transferId'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Other Bank Transfer Confirm Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Transfer confirmed successfully',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to confirm transfer',
        };
      }
    } catch (e) {
      print('Other Bank Transfer Confirm API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Wire transfer settings
  static Future<Map<String, dynamic>> getWireTransferSettings() async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/wire-transfer'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Wire Transfer Settings Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch wire transfer settings',
        };
      }
    } catch (e) {
      print('Wire Transfer Settings API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Wire transfer request
  static Future<Map<String, dynamic>> wireTransferRequest({
    required double amount,
    required String recipientName,
    required String recipientAddress,
    required String bankName,
    required String bankAddress,
    required String accountNumber,
    required String swiftCode,
    required String purpose,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final requestBody = {
        'amount': amount,
        'recipient_name': recipientName,
        'recipient_address': recipientAddress,
        'bank_name': bankName,
        'bank_address': bankAddress,
        'account_number': accountNumber,
        'swift_code': swiftCode,
        'purpose': purpose,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/wire-transfer/request'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('Wire Transfer Request Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Wire transfer request submitted successfully',
          'transfer_id': data['data']?['id'] ?? data['id'],
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to submit wire transfer request',
        };
      }
    } catch (e) {
      print('Wire Transfer Request API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Wire transfer confirm
  static Future<Map<String, dynamic>> wireTransferConfirm(int transferId) async {
    try {
      final headers = await AuthService.getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/wire-transfer/confirm/$transferId'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Wire Transfer Confirm Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Wire transfer confirmed successfully',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to confirm wire transfer',
        };
      }
    } catch (e) {
      print('Wire Transfer Confirm API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // ========================================
  // VERIFICATION & AUTHORIZATION APIs
  // ========================================

  // Email Verification - Resend verification email
  static Future<Map<String, dynamic>> resendEmailVerification() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final response = await http.get(
        Uri.parse('$baseUrl/resend-verify/email'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Resend Email Verification Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Verification email sent successfully',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to send verification email',
        };
      }
    } catch (e) {
      print('Resend Email Verification API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Email Verification - Verify email with code
  static Future<Map<String, dynamic>> verifyEmail(String code) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      // API expects the key 'code'
      final requestBody = {
        'code': code,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/verify-email'),
        headers: headers,
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('Verify Email Response: ${response.statusCode} - ${response.body}');

      final data = jsonDecode(response.body);
      // Check API-provided status field
      if (data['status'] == 'success') {
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': (data['message'] is Map && data['message']['success'] != null)
              ? (data['message']['success'] is List
                  ? (data['message']['success'] as List).join(', ')
                  : data['message']['success'].toString())
              : (data['message'] ?? 'Email verified successfully'),
        };
      }

      // For error, extract detailed messages if any
      String errorMessage = 'Failed to verify email';
      if (data['message'] != null) {
        final msg = data['message'];
        if (msg is Map && msg['error'] != null) {
          if (msg['error'] is List) {
            errorMessage = (msg['error'] as List).join(', ');
          } else if (msg['error'] is String) {
            errorMessage = msg['error'];
          }
        } else if (msg is String) {
          errorMessage = msg;
        }
      }
      return {
        'success': false,
        'message': errorMessage,
        'remark': data['remark'],
      };
    } catch (e) {
      print('Verify Email API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Mobile Verification - Verify mobile with SMS code
  static Future<Map<String, dynamic>> verifyMobile(String code) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      // API expects the key 'code'
      final requestBody = {
        'code': code,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/verify-mobile'),
        headers: headers,
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      print('Verify Mobile Response: ${response.statusCode} - ${response.body}');

      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': (data['message'] is Map && data['message']['success'] != null)
              ? (data['message']['success'] is List
                  ? (data['message']['success'] as List).join(', ')
                  : data['message']['success'].toString())
              : (data['message'] ?? 'Mobile verified successfully'),
        };
      }

      String errorMessage = 'Failed to verify mobile';
      if (data['message'] != null) {
        final msg = data['message'];
        if (msg is Map && msg['error'] != null) {
          if (msg['error'] is List) {
            errorMessage = (msg['error'] as List).join(', ');
          } else if (msg['error'] is String) {
            errorMessage = msg['error'];
          }
        } else if (msg is String) {
          errorMessage = msg;
        }
      }
      return {
        'success': false,
        'message': errorMessage,
        'remark': data['remark'],
      };
    } catch (e) {
      print('Verify Mobile API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Attempt to trigger resend of mobile verification code
  static Future<Map<String, dynamic>> requestMobileVerificationCode() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      // No explicit resend endpoint in docs; authorization endpoint often triggers OTP send
      final response = await http
          .get(Uri.parse('$baseUrl/authorization'), headers: headers)
          .timeout(const Duration(seconds: 30));
      print('Request Mobile OTP Response: ${response.statusCode} - ${response.body}');
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        return {
          'success': true,
          'message': 'Verification code sent to your mobile',
        };
      }
      return {
        'success': false,
        'message': 'Failed to send mobile verification code',
      };
    } catch (e) {
      print('Request Mobile OTP API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Authorization Status - Check user verification status
  static Future<Map<String, dynamic>> getAuthorizationStatus() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      final response = await http.get(
        Uri.parse('$baseUrl/authorization'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      print('Authorization Status Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Authorization status retrieved',
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get authorization status',
        };
      }
    } catch (e) {
      print('Authorization Status API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Complete Profile - Submit user profile data
  static Future<Map<String, dynamic>> completeProfile({
    required String username,
    required String countryCode,
    required String country,
    required String mobileCode,
    required String mobile,
    required String address,
    required String city,
    required String state,
    required String zip,
    File? image,
    List<int>? imageBytes,
    String? imageFileName,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/user-data-submit'),
      );
      
      // Add headers (remove Content-Type as it will be set automatically)
      headers.forEach((key, value) {
        if (key != 'Content-Type') {
          request.headers[key] = value;
        }
      });
      
      // Add form fields
      request.fields.addAll({
        'username': username,
        'country_code': countryCode,
        'country': country,
        'mobile_code': mobileCode,
        'mobile': mobile,
        'address': address,
        'city': city,
        'state': state,
        'zip': zip,
      });
      
      // Add image (file or bytes) if provided
      if (image != null) {
        try {
          // Verify file exists before uploading
          if (await image.exists()) {
            final fileSize = await image.length();
            print('Image file size: ${fileSize} bytes');
            
            if (fileSize > 10 * 1024 * 1024) { // 10MB limit
              throw Exception('Image file too large. Maximum size is 10MB.');
            }
            
            request.files.add(
              await http.MultipartFile.fromPath(
                'image',
                image.path,
                filename: 'profile_image.jpg',
              ),
            );
            print('Image file added to request: ${image.path}');
          } else {
            throw Exception('Image file does not exist: ${image.path}');
          }
        } catch (e) {
          print('Image upload preparation error: $e');
          throw Exception('Failed to prepare image for upload: $e');
        }
      } else if (imageBytes != null && imageBytes.isNotEmpty) {
        // For web: add bytes
        final multipart = http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageFileName ?? 'profile_image.jpg',
        );
        request.files.add(multipart);
        print('Image bytes added to request: ${imageBytes.length} bytes');
      }

      print('Complete Profile Request Fields: ${request.fields}');
      print('Complete Profile Request URL: ${request.url}');

      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);

      print('Complete Profile Response: ${response.statusCode} - ${response.body}');

      final data = jsonDecode(response.body);
      print('Complete Profile API Response: $data');

      // Check the API status field instead of HTTP status
      if (data['status'] == 'success') {
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Profile completed successfully',
        };
      } else {
        // Handle validation errors properly
        String errorMessage = 'Failed to complete profile';
        List<String> errors = [];
        
        if (data['message'] != null && data['message']['error'] != null) {
          if (data['message']['error'] is List) {
            errors = List<String>.from(data['message']['error']);
          } else if (data['message']['error'] is String) {
            errors = [data['message']['error']];
          }
          errorMessage = errors.join('\n');
        }
        
        return {
          'success': false,
          'errors': errors,
          'message': errorMessage,
          'remark': data['remark'],
        };
      }
    } catch (e) {
      print('Complete Profile API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Deposit APIs
  static Future<Map<String, dynamic>> getDepositMethods() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching deposit methods...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/deposit/methods'),
        headers: headers,
      );
      
      print('Deposit Methods Response Status: ${response.statusCode}');
      print('Deposit Methods Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Deposit Methods API Response: $data');
        
        if (data['status'] == 'success' && data['data'] != null && data['data']['methods'] != null) {
          return {
            'success': true,
            'methods': data['data']['methods'],
            'image_path': data['data']['image_path'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch deposit methods',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch deposit methods',
      };
    } catch (e) {
      print('Deposit Methods API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> createDeposit({
    required double amount,
    required String methodCode,
    required String currency,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Creating deposit...');
      
      final requestBody = {
        'amount': amount,
        'method_code': methodCode,
        'currency': currency,
      };
      
      print('Deposit Request Body: ${jsonEncode(requestBody)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/deposit/insert'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );
      
      print('Deposit Response Status: ${response.statusCode}');
      print('Deposit Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Deposit API Response: $data');
        
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message'],
            'track_id': data['data']?['track'],
            'payment_url': data['data']?['payment_url'],
            'total_amount': data['data']?['total_amount'],
            'charge': data['data']?['charge'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to create deposit',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to create deposit',
      };
    } catch (e) {
      print('Create Deposit API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> getDepositHistory() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching deposit history...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/deposit/history'),
        headers: headers,
      );
      
      print('Deposit History Response Status: ${response.statusCode}');
      print('Deposit History Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Deposit History API Response: $data');
        
        if (data['status'] == 'success' && data['data'] != null) {
          // Handle nested structure similar to transactions
          if (data['data']['deposits'] != null && data['data']['deposits']['data'] != null) {
            return {
              'success': true,
              'deposits': data['data']['deposits']['data'],
              'pagination': {
                'current_page': data['data']['deposits']['current_page'],
                'total': data['data']['deposits']['total'],
                'per_page': data['data']['deposits']['per_page'],
              },
            };
          } else if (data['data'] is List) {
            return {
              'success': true,
              'deposits': data['data'],
            };
          }
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch deposit history',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch deposit history',
      };
    } catch (e) {
      print('Deposit History API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> confirmPayment({
    required String trackId,
    required String status,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Confirming payment...');
      
      final requestBody = {
        'track': trackId,
        'status': status,
      };
      
      print('Payment Confirmation Request Body: ${jsonEncode(requestBody)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/app-payment-confirm'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );
      
      print('Payment Confirmation Response Status: ${response.statusCode}');
      print('Payment Confirmation Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Payment Confirmation API Response: $data');
        
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to confirm payment',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to confirm payment',
      };
    } catch (e) {
      print('Payment Confirmation API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // Withdraw APIs
  static Future<Map<String, dynamic>> getWithdrawMethods() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching withdraw methods...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/withdraw-method'),
        headers: headers,
      );
      
      print('Withdraw Methods Response Status: ${response.statusCode}');
      print('Withdraw Methods Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Withdraw Methods API Response: $data');
        
        if (data['status'] == 'success' && data['data'] != null) {
          return {
            'success': true,
            'methods': data['data']['methods'] ?? data['data'],
            'image_path': data['data']['image_path'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch withdraw methods',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch withdraw methods',
      };
    } catch (e) {
      print('Withdraw Methods API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> applyWithdraw({
    required int methodCode,
    required double amount,
    required String authMode,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Applying withdraw...');
      
      final requestBody = {
        'method_code': methodCode,
        'amount': amount,
        'auth_mode': authMode,
      };
      
      print('Withdraw Apply Request Body: ${jsonEncode(requestBody)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/withdraw/apply'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );
      
      print('Withdraw Apply Response Status: ${response.statusCode}');
      print('Withdraw Apply Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Withdraw Apply API Response: $data');
        
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message'],
            'track_id': data['data']?['track'] ?? data['data']?['trx'],
            'charge': data['data']?['charge'],
            'receivable': data['data']?['receivable'],
            'auth_mode': data['data']?['auth_mode'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to apply withdraw',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to apply withdraw',
      };
    } catch (e) {
      print('Apply Withdraw API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> getWithdrawStore(int id) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching withdraw store data...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/withdraw/store/$id'),
        headers: headers,
      );
      
      print('Withdraw Store Response Status: ${response.statusCode}');
      print('Withdraw Store Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Withdraw Store API Response: $data');
        
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to get withdraw store data',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to get withdraw store data',
      };
    } catch (e) {
      print('Withdraw Store API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> getWithdrawPreview(String trxId) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching withdraw preview...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/withdraw/preview/$trxId'),
        headers: headers,
      );
      
      print('Withdraw Preview Response Status: ${response.statusCode}');
      print('Withdraw Preview Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Withdraw Preview API Response: $data');
        
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'preview': data['data'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to get withdraw preview',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to get withdraw preview',
      };
    } catch (e) {
      print('Withdraw Preview API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> confirmWithdraw({
    required String trxId,
    required String otp,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Confirming withdraw...');
      
      final requestBody = {
        'otp': otp,
      };
      
      print('Withdraw Confirm Request Body: ${jsonEncode(requestBody)}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/withdraw-request/confirm/$trxId'),
        headers: {
          ...headers,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );
      
      print('Withdraw Confirm Response Status: ${response.statusCode}');
      print('Withdraw Confirm Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Withdraw Confirm API Response: $data');
        
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to confirm withdraw',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to confirm withdraw',
      };
    } catch (e) {
      print('Withdraw Confirm API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  static Future<Map<String, dynamic>> getWithdrawHistory() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching withdraw history...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/withdraw/history'),
        headers: headers,
      );
      
      print('Withdraw History Response Status: ${response.statusCode}');
      print('Withdraw History Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Withdraw History API Response: $data');
        
        if (data['status'] == 'success' && data['data'] != null) {
          // Handle nested structure similar to deposit history
          if (data['data']['withdraws'] != null && data['data']['withdraws']['data'] != null) {
            return {
              'success': true,
              'withdraws': data['data']['withdraws']['data'],
              'pagination': {
                'current_page': data['data']['withdraws']['current_page'],
                'total': data['data']['withdraws']['total'],
                'per_page': data['data']['withdraws']['per_page'],
              },
            };
          } else if (data['data'] is List) {
            return {
              'success': true,
              'withdraws': data['data'],
            };
          }
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch withdraw history',
          };
        }
      }
      
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch withdraw history',
      };
    } catch (e) {
      print('Withdraw History API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 7. Get Withdraw Details (if specific endpoint exists)
  static Future<Map<String, dynamic>> getWithdrawDetails(String trxId) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching withdraw details for TRX: $trxId');
      final response = await http.get(
        Uri.parse('$baseUrl/withdraw/details/$trxId'),
        headers: headers,
      );
      print('Withdraw Details Response Status: ${response.statusCode}');
      print('Withdraw Details Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Withdraw Details API Response: $data');
        if (data['status'] == 'success') {
          return {
            'success': true,
            'details': data['data'] ?? {},
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch withdraw details',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch withdraw details',
      };
    } catch (e) {
      print('Withdraw Details API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // ===========================
  // FDR (Fixed Deposit Receipt) APIs
  // ===========================

  // 1. Get FDR Plans
  static Future<Map<String, dynamic>> getFdrPlans() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching FDR plans...');
      final response = await http.get(
        Uri.parse('$baseUrl/fdr/plans'),
        headers: headers,
      );
      print('FDR Plans Response Status: ${response.statusCode}');
      print('FDR Plans Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('FDR Plans API Response: $data');
        if (data['status'] == 'success' && data['data'] != null && data['data']['fdr_plans'] != null) {
          return {
            'success': true,
            'plans': data['data']['fdr_plans'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch FDR plans',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch FDR plans',
      };
    } catch (e) {
      print('FDR Plans API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 2. Get User's FDR List
  static Future<Map<String, dynamic>> getFdrList() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching FDR list...');
      final response = await http.get(
        Uri.parse('$baseUrl/fdr/list'),
        headers: headers,
      );
      print('FDR List Response Status: ${response.statusCode}');
      print('FDR List Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('FDR List API Response: $data');
        if (data['status'] == 'success' && data['data'] != null && data['data']['fdr'] != null) {
          return {
            'success': true,
            'investments': data['data']['fdr']['data'] ?? [],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch FDR list',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch FDR list',
      };
    } catch (e) {
      print('FDR List API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 3. Apply for FDR
  static Future<Map<String, dynamic>> applyFdr({
    required int planId,
    required double amount,
    required String authMode,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Applying for FDR...');
      final response = await http.post(
        Uri.parse('$baseUrl/fdr/apply/$planId'),
        headers: headers,
        body: jsonEncode({
          'amount': amount,
          'auth_mode': authMode,
        }),
      );
      print('Apply FDR Response Status: ${response.statusCode}');
      print('Apply FDR Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Apply FDR API Response: $data');
        if (data['status'] == 'success') {
          // The backend returns an OTP verification payload. Common keys:
          // data.id (verification id), data.fdr_id (sometimes absent)
          final dynamic raw = data['data'];
          final String? verificationId = (raw is Map && raw['id'] != null)
              ? raw['id'].toString()
              : null;
          final String? fdrId = (raw is Map && raw['fdr_id'] != null)
              ? raw['fdr_id'].toString()
              : null;
          return {
            'success': true,
            'data': data['data'],
            'verification_id': verificationId,
            'fdr_id': fdrId,
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to apply for FDR',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to apply for FDR',
      };
    } catch (e) {
      print('Apply FDR API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 4. Get FDR Preview
  static Future<Map<String, dynamic>> getFdrPreview(String fdrId) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching FDR preview for ID: $fdrId');
      final response = await http.get(
        Uri.parse('$baseUrl/fdr/preview/$fdrId'),
        headers: headers,
      );
      print('FDR Preview Response Status: ${response.statusCode}');
      print('FDR Preview Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('FDR Preview API Response: $data');
        if (data['status'] == 'success' && data['data'] != null) {
          return {
            'success': true,
            'preview': data['data'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch FDR preview',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch FDR preview',
      };
    } catch (e) {
      print('FDR Preview API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 5. Confirm FDR
  static Future<Map<String, dynamic>> confirmFdr({
    required String fdrId,
    required String otp,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Confirming FDR with ID: $fdrId');
      final response = await http.post(
        Uri.parse('$baseUrl/fdr/confirm/$fdrId'),
        headers: headers,
        body: jsonEncode({
          'otp': otp,
        }),
      );
      print('Confirm FDR Response Status: ${response.statusCode}');
      print('Confirm FDR Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Confirm FDR API Response: $data');
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message'] ?? 'FDR confirmed successfully',
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to confirm FDR',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to confirm FDR',
      };
    } catch (e) {
      print('Confirm FDR API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 6. Close FDR
  static Future<Map<String, dynamic>> closeFdr({
    required String fdrId,
    required String otp,
  }) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Closing FDR with ID: $fdrId');
      final response = await http.post(
        Uri.parse('$baseUrl/fdr/close/$fdrId'),
        headers: headers,
        body: jsonEncode({
          'otp': otp,
        }),
      );
      print('Close FDR Response Status: ${response.statusCode}');
      print('Close FDR Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Close FDR API Response: $data');
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message'] ?? 'FDR closed successfully',
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to close FDR',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to close FDR',
      };
    } catch (e) {
      print('Close FDR API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 7. Get FDR Installment Logs
  static Future<Map<String, dynamic>> getFdrInstallments(String fdrId) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching FDR installments for ID: $fdrId');
      final response = await http.get(
        Uri.parse('$baseUrl/fdr/instalment/logs/$fdrId'),
        headers: headers,
      );
      print('FDR Installments Response Status: ${response.statusCode}');
      print('FDR Installments Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('FDR Installments API Response: $data');
        if (data['status'] == 'success' && data['data'] != null) {
          return {
            'success': true,
            'installments': data['data'] is List ? data['data'] : [data['data']],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch FDR installments',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch FDR installments',
      };
    } catch (e) {
      print('FDR Installments API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // ===== DPS (Deposit Pension Scheme) APIs =====

  // 1. Get DPS Plans
  static Future<Map<String, dynamic>> getDpsPlans() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching DPS plans...');
      final response = await http.get(
        Uri.parse('$baseUrl/dps/plans'),
        headers: headers,
      );
      print('DPS Plans Response Status: ${response.statusCode}');
      print('DPS Plans Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('DPS Plans API Response: $data');
        if (data['status'] == 'success' && data['data'] != null && data['data']['dps_plans'] != null) {
          return {
            'success': true,
            'plans': data['data']['dps_plans'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch DPS plans',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch DPS plans',
      };
    } catch (e) {
      print('DPS Plans API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 2. Get DPS List
  static Future<Map<String, dynamic>> getDpsList() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching DPS list...');
      final response = await http.get(
        Uri.parse('$baseUrl/dps/list'),
        headers: headers,
      );
      print('DPS List Response Status: ${response.statusCode}');
      print('DPS List Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('DPS List API Response: $data');
        if (data['status'] == 'success' && data['data'] != null && data['data']['dps'] != null) {
          return {
            'success': true,
            'investments': data['data']['dps']['data'] ?? [],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch DPS list',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch DPS list',
      };
    } catch (e) {
      print('DPS List API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 3. Apply for DPS
  static Future<Map<String, dynamic>> applyDps(int planId, String authMode) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final requestBody = {
        'auth_mode': authMode,
      };
      
      print('Applying for DPS plan $planId with body: $requestBody');
      final response = await http.post(
        Uri.parse('$baseUrl/dps/apply/$planId'),
        headers: headers,
        body: jsonEncode(requestBody),
      );
      print('DPS Apply Response Status: ${response.statusCode}');
      print('DPS Apply Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message']?['success']?[0] ?? 'DPS application submitted successfully',
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to apply for DPS',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to apply for DPS',
      };
    } catch (e) {
      print('DPS Apply API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 4. Get DPS Preview
  static Future<Map<String, dynamic>> getDpsPreview(String dpsId) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching DPS preview for ID: $dpsId');
      final response = await http.get(
        Uri.parse('$baseUrl/dps/preview/$dpsId'),
        headers: headers,
      );
      print('DPS Preview Response Status: ${response.statusCode}');
      print('DPS Preview Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch DPS preview',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch DPS preview',
      };
    } catch (e) {
      print('DPS Preview API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 5. Confirm DPS
  static Future<Map<String, dynamic>> confirmDps(String dpsId, String otp) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final requestBody = {
        'otp': otp,
      };
      
      print('Confirming DPS $dpsId with OTP');
      final response = await http.post(
        Uri.parse('$baseUrl/dps/confirm/$dpsId'),
        headers: headers,
        body: jsonEncode(requestBody),
      );
      print('DPS Confirm Response Status: ${response.statusCode}');
      print('DPS Confirm Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message']?['success']?[0] ?? 'DPS confirmed successfully',
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to confirm DPS',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to confirm DPS',
      };
    } catch (e) {
      print('DPS Confirm API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 6. Withdraw DPS
  static Future<Map<String, dynamic>> withdrawDps(String dpsId, String authMode) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final requestBody = {
        'auth_mode': authMode,
      };
      
      print('Withdrawing DPS $dpsId with auth mode: $authMode');
      final response = await http.post(
        Uri.parse('$baseUrl/dps/withdraw/$dpsId'),
        headers: headers,
        body: jsonEncode(requestBody),
      );
      print('DPS Withdraw Response Status: ${response.statusCode}');
      print('DPS Withdraw Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message']?['success']?[0] ?? 'DPS withdrawal initiated successfully',
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to withdraw DPS',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to withdraw DPS',
      };
    } catch (e) {
      print('DPS Withdraw API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 7. Get DPS Installments
  static Future<Map<String, dynamic>> getDpsInstallments(String dpsNumber) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching DPS installments for: $dpsNumber');
      final response = await http.get(
        Uri.parse('$baseUrl/dps/instalment/logs/$dpsNumber'),
        headers: headers,
      );
      print('DPS Installments Response Status: ${response.statusCode}');
      print('DPS Installments Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'installments': data['data'] ?? [],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch DPS installments',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch DPS installments',
      };
    } catch (e) {
      print('DPS Installments API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // ===== Loan APIs =====

  // 1. Get Loan Plans
  static Future<Map<String, dynamic>> getLoanPlans() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching Loan plans...');
      final response = await http.get(
        Uri.parse('$baseUrl/loan/plans'),
        headers: headers,
      );
      print('Loan Plans Response Status: ${response.statusCode}');
      print('Loan Plans Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Loan Plans API Response: $data');
        if (data['status'] == 'success' && data['data'] != null && data['data']['loan_plans'] != null) {
          return {
            'success': true,
            'plans': data['data']['loan_plans']['data'] ?? [],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch loan plans',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch loan plans',
      };
    } catch (e) {
      print('Loan Plans API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 2. Get Loan List
  static Future<Map<String, dynamic>> getLoanList() async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching Loan list...');
      final response = await http.get(
        Uri.parse('$baseUrl/loan/list'),
        headers: headers,
      );
      print('Loan List Response Status: ${response.statusCode}');
      print('Loan List Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Loan List API Response: $data');
        if (data['status'] == 'success' && data['data'] != null && data['data']['loans'] != null) {
          return {
            'success': true,
            'applications': data['data']['loans']['data'] ?? [],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch loan list',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch loan list',
      };
    } catch (e) {
      print('Loan List API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 3. Apply for Loan
  static Future<Map<String, dynamic>> applyLoan(int planId, double amount, {String? purpose, String? employmentStatus, double? monthlyIncome}) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final requestBody = {
        'amount': amount,
        if (purpose != null) 'purpose': purpose,
        if (employmentStatus != null) 'employment_status': employmentStatus,
        if (monthlyIncome != null) 'monthly_income': monthlyIncome,
      };
      
      print('Applying for Loan plan $planId with body: $requestBody');
      final response = await http.post(
        Uri.parse('$baseUrl/loan/apply/$planId'),
        headers: headers,
        body: jsonEncode(requestBody),
      );
      print('Loan Apply Response Status: ${response.statusCode}');
      print('Loan Apply Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message']?['success']?[0] ?? 'Loan application submitted successfully',
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to apply for loan',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to apply for loan',
      };
    } catch (e) {
      print('Loan Apply API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 4. Confirm Loan
  static Future<Map<String, dynamic>> confirmLoan(int planId, double amount, Map<String, dynamic> loanFormData) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      final requestBody = {
        'amount': amount,
        'loan_form_data': loanFormData,
      };
      
      print('Confirming Loan plan $planId with body: $requestBody');
      final response = await http.post(
        Uri.parse('$baseUrl/loan/confirm/$planId'),
        headers: headers,
        body: jsonEncode(requestBody),
      );
      print('Loan Confirm Response Status: ${response.statusCode}');
      print('Loan Confirm Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'data': data['data'],
            'message': data['message']?['success']?[0] ?? 'Loan confirmed successfully',
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to confirm loan',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to confirm loan',
      };
    } catch (e) {
      print('Loan Confirm API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }

  // 5. Get Loan Installments
  static Future<Map<String, dynamic>> getLoanInstallments(String loanNumber) async {
    try {
      final headers = await AuthService.getAuthHeaders();
      print('Fetching Loan installments for: $loanNumber');
      final response = await http.get(
        Uri.parse('$baseUrl/loan/instalment/logs/$loanNumber'),
        headers: headers,
      );
      print('Loan Installments Response Status: ${response.statusCode}');
      print('Loan Installments Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return {
            'success': true,
            'installments': data['data'] ?? [],
          };
        } else if (data['status'] == 'error') {
          return {
            'success': false,
            'error': 'api_error',
            'message': data['message']?['error']?[0] ?? 'Failed to fetch loan installments',
          };
        }
      }
      return {
        'success': false,
        'error': 'http_error',
        'message': 'Failed to fetch loan installments',
      };
    } catch (e) {
      print('Loan Installments API Exception: $e');
      return {
        'success': false,
        'error': 'network_error',
        'message': 'Network error occurred',
      };
    }
  }


} 