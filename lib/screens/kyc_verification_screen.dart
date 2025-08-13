import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class KycVerificationScreen extends StatefulWidget {
  final String? sessionUrl;
  
  const KycVerificationScreen({super.key, this.sessionUrl});

  @override
  State<KycVerificationScreen> createState() => _KycVerificationScreenState();
}

class _KycVerificationScreenState extends State<KycVerificationScreen> {
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _setupWebKyc();
    } else {
      _setupMobileKyc();
    }
  }

  void _setupWebKyc() {
    // For web, we'll show a placeholder and redirect to external KYC
    setState(() {
      _isLoading = false;
    });
  }

  void _setupMobileKyc() {
    // For mobile, we would set up WebView here
    // But for now, we'll show a placeholder
    setState(() {
      _isLoading = false;
    });
  }

  // Create Didit.me KYC session
  Future<void> _createKycSession() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // TODO: Replace with actual Didit.me API integration
      // This should call your backend to create a Didit session
      final kycSessionUrl = await _callBackendToCreateDiditSession();
      
      if (kycSessionUrl != null) {
        print('Created KYC session: $kycSessionUrl');
        // For web, we would open this in a new window
        if (kIsWeb) {
          // Open KYC in new window for web
          // This is a placeholder - in real implementation, you'd open the URL
          print('Would open KYC in new window: $kycSessionUrl');
        }
      } else {
        setState(() {
          _error = 'Failed to create KYC verification session';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error creating KYC session: $e');
      setState(() {
        _error = 'Failed to start KYC verification: $e';
        _isLoading = false;
      });
    }
  }

  // Call backend to create Didit session
  Future<String?> _callBackendToCreateDiditSession() async {
    try {
      // TODO: Call your actual backend API to create Didit session
      // Example:
      // final response = await ApiService.createKycSession();
      // return response['session_url'];
      
      // Mock KYC session URL - replace with actual implementation
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      return 'https://verify.didit.me/session/mock-session-id?callback_url=giomoney://kyc-callback';
    } catch (e) {
      print('Error calling backend for KYC session: $e');
      return null;
    }
  }

  // Handle KYC callback
  void _handleKycCallback(String callbackUrl) {
    print('KYC Callback received: $callbackUrl');
    
    // Parse callback URL to get verification result
    final uri = Uri.parse(callbackUrl);
    final status = uri.queryParameters['status'];
    
    if (status == 'completed') {
      // KYC completed successfully
      _showSuccessDialog();
    } else if (status == 'failed') {
      // KYC failed
      _showErrorDialog('KYC verification failed. Please try again.');
    } else {
      // KYC cancelled or other status
      _showErrorDialog('KYC verification was cancelled.');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A4067),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text(
                'KYC Verified!',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ],
          ),
          content: const Text(
            'Your identity has been successfully verified. You can now access all features of Gio Money.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.pushReplacementNamed(context, '/email-verification');
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A4067),
          title: const Row(
            children: [
              Icon(Icons.error, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text(
                'Verification Failed',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.pop(context); // Go back to registration
              },
              child: const Text('Go Back', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                _createKycSession(); // Retry KYC
              },
              child: const Text('Try Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF22335C);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'KYC Verification',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: [
          if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Error',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _createKycSession,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else
            _buildKycInterface(),
          if (_isLoading)
            Container(
              color: backgroundColor.withOpacity(0.8),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading KYC verification...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKycInterface() {
    if (kIsWeb) {
      return _buildWebKycInterface();
    } else {
      return _buildMobileKycInterface();
    }
  }

  Widget _buildWebKycInterface() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.verified_user,
              color: Colors.blue,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'KYC Verification',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'For security reasons, KYC verification is only available on mobile devices.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2A4067).withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.phone_android,
                    color: Colors.blue,
                    size: 40,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Mobile App Required',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please download our mobile app to complete KYC verification and access all features.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              onPressed: () {
                // Skip KYC for web demo and go to email verification
                Navigator.pushReplacementNamed(context, '/email-verification');
              },
              child: const Text(
                'Continue to Email Verification',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileKycInterface() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.verified_user,
              color: Colors.blue,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'KYC Verification',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Complete your identity verification to access all features.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF2A4067).withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.security,
                    color: Colors.green,
                    size: 40,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Secure Verification',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'We use Didit.me for secure and fast identity verification.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              onPressed: _createKycSession,
              child: const Text(
                'Start KYC Verification',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}