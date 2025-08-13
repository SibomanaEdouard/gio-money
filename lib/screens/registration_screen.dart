import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/google_auth_service.dart';
import '../widgets/logo_widget.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    print('Checking authentication status...');
    
    // Check if user is already logged in via our backend
    final isLoggedIn = await AuthService.isLoggedIn();
    if (isLoggedIn && mounted) {
      print('User is already logged in, redirecting to dashboard...');
      Navigator.pushReplacementNamed(context, '/dashboard');
      return;
    }
    
    // Check if user is signed in with Google but not with our backend
    if (kIsWeb) {
      try {
        final googleUser = await GoogleAuthService.getCurrentUser();
        if (googleUser != null && mounted) {
          print('User is signed in with Google but not with backend, attempting auto-login...');
          // Try to automatically authenticate with backend using existing Google session
          await _handleGoogleAuth();
        }
      } catch (e) {
        print('Error checking Google auth status: $e');
      }
    }
    
    print('User is not logged in, staying on registration screen');
  }

  @override
  void dispose() {
    super.dispose();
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
          'Create New Account',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Top Welcome Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A4067),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Gio Money Logo
                    const LogoWidget(
                      width: 140,
                      height: 140,
                      showText: false,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Welcome to Gio Money!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Create your account using Google authentication for enhanced security and convenience.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Google Register Button (Primary)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4285F4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  icon: const Icon(Icons.g_mobiledata, size: 32),
                  label: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Continue with Google',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                  onPressed: _isLoading ? null : _handleGoogleAuth,
                ),
              ),
              const SizedBox(height: 24),

              // Information Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A4067).withOpacity(0.7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.security,
                                color: Colors.lightBlue,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Secure & Fast Registration',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'We use Google authentication for secure login and Didit.me for KYC verification to ensure your account safety.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Back to Home Button
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue[200],
                  side: BorderSide(color: Colors.blue[200]!, width: 1.5),
                    shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                ),
                icon: const Icon(Icons.arrow_back, color: Color(0xFF4285F4)),
                label: const Text(
                  'Back to Home',
                  style: TextStyle(color: Color(0xFF4285F4), fontSize: 16),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Handle Google Authentication
  Future<void> _handleGoogleAuth() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Step 1: Sign in with Google to get the access token
      print('Starting Google authentication...');
      final googleSignInResult = await GoogleAuthService.signInWithGoogle();
      
      if (googleSignInResult == null) {
        setState(() {
          _isLoading = false;
        });
        _showErrorSnackBar('Google sign-in was cancelled or popup was blocked. Please try again.');
        return;
      }

      print('Google authentication successful, calling backend...');

      // Step 2: Use the Google access token to authenticate with your backend
      final result = await ApiService.socialLogin(
        provider: 'google',
        accessToken: googleSignInResult.accessToken, // Real Google access token!
      );

      setState(() {
        _isLoading = false;
      });

      print('Backend Auth Result: $result');

      if (result['success']) {
        if (mounted) {
          final token = result['token'];
          final user = result['user'];
          
          // Save authentication data
          await AuthService.saveAuthData(token: token, user: user);
          
          print('Google Auth successful!');
          print('Backend Access Token: $token');
          print('User: $user');
          print('Google User Info: ${googleSignInResult.user.email}');
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome ${googleSignInResult.user.displayName ?? googleSignInResult.user.email}!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
          
          // Check if user needs to complete profile
          if (user['profile_complete'] == 0) {
            // Navigate to profile completion
            Navigator.pushReplacementNamed(
              context, 
              '/profile-completion',
              arguments: googleSignInResult.user.email,
            );
          } else {
            // Profile is complete, proceed to email verification
            Navigator.pushReplacementNamed(
              context, 
              '/email-verification',
              arguments: googleSignInResult.user.email,
            );
          }
        }
      } else {
        // Handle specific backend errors
        String errorMessage = 'Google authentication failed. Please try again.';
        if (result['errors'] != null) {
          if (result['errors'] is List) {
            errorMessage = (result['errors'] as List).join(', ');
          } else if (result['errors'] is String) {
            errorMessage = result['errors'];
          }
        }
        _showErrorSnackBar(errorMessage);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Google Auth Error: $e');
      
      // Provide specific error messages based on the error type
      String errorMessage = 'An error occurred during Google authentication.';
      
      if (e.toString().contains('popup_closed')) {
        errorMessage = 'Google sign-in popup was closed. Please allow popups for this site and try again.';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection and try again.';
      } else if (e.toString().contains('access_token')) {
        errorMessage = 'Failed to get access token from Google. Please try again.';
      }
      
      _showErrorSnackBar(errorMessage);
    }
  }



  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}