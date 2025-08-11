import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../screens/dashboard_screen.dart';
import '../screens/login_screen.dart';
import '../screens/verification_status_screen.dart';
import 'logo_widget.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await AuthService.isLoggedIn();
    
    if (isLoggedIn) {
      // Check verification status if logged in
      try {
        final authResult = await ApiService.getAuthorizationStatus();
        if (authResult['success']) {
          final authData = authResult['data'];
          final emailVerified = authData['ev'] == 1;
          final mobileVerified = authData['sv'] == 1;
          _isVerified = emailVerified && mobileVerified;
        }
      } catch (e) {
        print('Error checking verification status: $e');
        // If we can't check verification status, assume not verified
        _isVerified = false;
      }
    }
    
    setState(() {
      _isLoggedIn = isLoggedIn;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF22335C),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Gio Money Logo
              LogoWidget(
                width: 150,
                height: 150,
                showText: false,
              ),
              SizedBox(height: 32),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.lightBlue),
              ),
              SizedBox(height: 16),
              Text(
                'Loading Gio Money...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Determine which screen to show based on auth and verification status
    if (!_isLoggedIn) {
      return const LoginScreen();
    } else if (!_isVerified) {
      return const VerificationStatusScreen();
    } else {
      return DashboardScreen();
    }
  }
} 