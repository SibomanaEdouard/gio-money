import 'package:flutter/material.dart';
import '../services/api_service.dart';

class VerificationStatusScreen extends StatefulWidget {
  const VerificationStatusScreen({super.key});

  @override
  State<VerificationStatusScreen> createState() => _VerificationStatusScreenState();
}

class _VerificationStatusScreenState extends State<VerificationStatusScreen> {
  Map<String, dynamic>? _authStatus;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAuthorizationStatus();
  }

  Future<void> _loadAuthorizationStatus() async {
    try {
      final result = await ApiService.getAuthorizationStatus();
      
      if (result['success']) {
        setState(() {
          _authStatus = result['data'];
          _isLoading = false;
        });
        
        // Check if user is fully verified and redirect
        _checkVerificationStatus();
      } else {
        setState(() {
          _error = result['message'] ?? 'Failed to load verification status';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'An error occurred while loading verification status';
        _isLoading = false;
      });
    }
  }

  void _checkVerificationStatus() {
    if (_authStatus == null) return;

    // Check if both email and mobile are verified
    final emailVerified = _authStatus!['ev'] == 1;
    final mobileVerified = _authStatus!['sv'] == 1;

    if (emailVerified && mobileVerified) {
      // User is fully verified, redirect to dashboard
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      });
    }
  }

  Widget _buildVerificationItem({
    required IconData icon,
    required String title,
    required String description,
    required bool isVerified,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A4067),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isVerified ? Colors.green : Colors.orange,
          width: 2,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isVerified ? Colors.green : Colors.orange,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Icon(
            isVerified ? Icons.check : icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
        trailing: isVerified
            ? const Icon(
                Icons.verified,
                color: Colors.green,
                size: 24,
              )
            : const Icon(
                Icons.arrow_forward_ios,
                color: Colors.orange,
                size: 16,
              ),
        onTap: isVerified ? null : onTap,
      ),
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
          'Account Verification',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
                _error = null;
              });
              _loadAuthorizationStatus();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.lightBlue),
              ),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _error = null;
                          });
                          _loadAuthorizationStatus();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        
                        // Header
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2A4067),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.security,
                                color: Colors.lightBlue,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Complete Your Verification',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Please complete all verification steps to access your account',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Verification Items
                        if (_authStatus != null) ...[
                          _buildVerificationItem(
                            icon: Icons.email,
                            title: 'Email Verification',
                            description: _authStatus!['ev'] == 1
                                ? 'Your email has been verified'
                                : 'Please verify your email address',
                            isVerified: _authStatus!['ev'] == 1,
                            onTap: () {
                              // Navigate to email verification
                              Navigator.pushNamed(
                                context,
                                '/email-verification',
                                arguments: _authStatus!['email'] ?? '',
                              );
                            },
                          ),
                          
                          // Mobile verification removed as per client requirements (email-only verification)
                          // _buildVerificationItem(
                          //   icon: Icons.phone_android,
                          //   title: 'Mobile Verification',
                          //   description: _authStatus!['sv'] == 1
                          //       ? 'Your mobile number has been verified'
                          //       : 'Please verify your mobile number',
                          //   isVerified: _authStatus!['sv'] == 1,
                          //   onTap: () {
                          //     // Navigate to mobile verification
                          //     Navigator.pushNamed(
                          //       context,
                          //       '/mobile-verification',
                          //       arguments: _authStatus!['email'] ?? '',
                          //     );
                          //   },
                          // ),
                          
                          if (_authStatus!['kv'] != null)
                            _buildVerificationItem(
                              icon: Icons.person_outline,
                              title: 'KYC Verification',
                              description: _authStatus!['kv'] == 1
                                  ? 'Your identity has been verified'
                                  : 'Complete KYC verification (optional)',
                              isVerified: _authStatus!['kv'] == 1,
                              onTap: () {
                                Navigator.pushNamed(context, '/kyc');
                              },
                            ),
                        ],
                        
                        const SizedBox(height: 30),
                        
                        // Progress Summary
                        if (_authStatus != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A4067),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Verification Progress',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                
                                // Progress Bar
                                LinearProgressIndicator(
                                  value: _calculateProgress(),
                                  backgroundColor: Colors.white24,
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.lightBlue),
                                ),
                                
                                const SizedBox(height: 12),
                                
                                Text(
                                  '${(_calculateProgress() * 100).toInt()}% Complete',
                                  style: const TextStyle(
                                    color: Colors.lightBlue,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                
                                if (_calculateProgress() == 1.0) ...[
                                  const SizedBox(height: 16),
                                  const Text(
                                    '🎉 All verifications complete!',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Redirecting to dashboard...',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        
                        const SizedBox(height: 30),
                        
                        // Continue Button (if partially verified)
                        if (_authStatus != null && _calculateProgress() > 0 && _calculateProgress() < 1.0)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                // Navigate to next incomplete verification
                                if (_authStatus!['ev'] != 1) {
                                  Navigator.pushNamed(
                                    context,
                                    '/email-verification',
                                    arguments: _authStatus!['email'] ?? '',
                                  );
                                }
                                // Mobile verification removed as per client requirements (email-only)
                                // else if (_authStatus!['sv'] != 1) {
                                //   Navigator.pushNamed(
                                //     context,
                                //     '/mobile-verification',
                                //     arguments: _authStatus!['email'] ?? '',
                                //   );
                                // }
                              },
                              child: const Text(
                                'Continue Verification',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
    );
  }

  double _calculateProgress() {
    if (_authStatus == null) return 0.0;
    
    int completedSteps = 0;
    int totalSteps = 2; // Email and Mobile
    
    if (_authStatus!['ev'] == 1) completedSteps++;
    if (_authStatus!['sv'] == 1) completedSteps++;
    
    return completedSteps / totalSteps;
  }
}