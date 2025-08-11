import 'package:flutter/material.dart';
import 'dart:math';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/captcha_service.dart';
import '../widgets/logo_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _rememberMe = false;
  bool _passwordVisible = false;
  bool _isLoading = false;
  String _currentCaptcha = '';
  
  // Form controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _captchaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
    _generateCaptcha();
  }

  void _generateCaptcha() {
    setState(() {
      _currentCaptcha = CaptchaService.generateCaptcha();
    });
    // Debug: Print captcha for testing
    print('Generated Captcha: $_currentCaptcha');
  }

  Future<void> _checkAuthStatus() async {
    print('Checking auth status in login screen...');
    final isLoggedIn = await AuthService.isLoggedIn();
    print('Is logged in: $isLoggedIn');
    if (isLoggedIn && mounted) {
      print('User is logged in, redirecting to dashboard...');
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      print('User is not logged in, staying on login screen');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _captchaController.dispose();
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
          'Welcome Back!',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // Debug button to check auth status
          IconButton(
            icon: const Icon(Icons.bug_report, color: Colors.white),
            onPressed: () async {
              final isLoggedIn = await AuthService.isLoggedIn();
              final token = await AuthService.getToken();
              final user = await AuthService.getUser();
              print('Debug - Is logged in: $isLoggedIn');
              print('Debug - Token: $token');
              print('Debug - User: $user');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Debug: Logged in: $isLoggedIn, Token: ${token != null ? "Present" : "None"}'),
                    backgroundColor: Colors.blue,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Welcome Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A4067),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Gio Money Logo
                    const LogoWidget(
                      width: 120,
                      height: 120,
                      showText: false,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Provide your username and password and login into your account.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue[200],
                        side: BorderSide(color: Colors.blue[200]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_back, color: Color(0xFF4285F4)),
                      label: const Text(
                        'Back to Home',
                        style: TextStyle(color: Color(0xFF4285F4)),
                      ),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/registration');
                      },
                    ),
                  ],
                ),
              ),
              // Google Login Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Handle Google login logic
                  },
                  icon: const Icon(Icons.g_mobiledata, size: 28),
                  label: const Text(
                    'Login with Google',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4285F4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // OR Divider
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.white54)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text('OR', style: TextStyle(color: Colors.white70)),
                  ),
                  Expanded(child: Divider(color: Colors.white54)),
                ],
              ),
              const SizedBox(height: 16),
              // Username or Email
              _buildLabel('Username or Email'),
              _buildTextField('Username or Email', controller: _emailController),

              const SizedBox(height: 10),
              // Password
              _buildLabel('Password'),
              _buildTextField('Password', obscureText: true, controller: _passwordController),
              const SizedBox(height: 10),

              // Captcha
              _buildLabel('Captcha'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF192B4D),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: _currentCaptcha.split('').asMap().entries.map((entry) {
                        final index = entry.key;
                        final digit = entry.value;
                        final random = Random(index); // Use index for consistent rotation
                        final rotation = (random.nextDouble() - 0.5) * 0.3; // Random rotation between -15 and +15 degrees
                        
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Transform.rotate(
                            angle: rotation,
                            child: Text(
                              digit,
                              style: const TextStyle(
                                color: Colors.lightBlue,
                                fontSize: 22,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.lightBlue),
                      onPressed: _generateCaptcha,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _buildTextField('Enter Captcha', controller: _captchaController),
              const SizedBox(height: 10),
              // Remember Me and Forgot Password
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (bool? value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                    activeColor: Colors.blue,
                  ),
                  const Text('Remember Me', style: TextStyle(color: Colors.white70)),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      // Handle "Forgot Password" logic
                    },
                    child: const Text('Forgot password?', style: TextStyle(color: Colors.blueAccent)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Login Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () async {
                    await _handleLogin();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Login'),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/registration');
                  },
                  child: const Text(
                    "Don't have an account? Create New",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ),

              const SizedBox(height: 40),
              // Footer with copyright only
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                ),
                child: const Column(
                  children: [
                    Text(
                      '© 2025 Gio Money. All Rights Reserved.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(color: Colors.white, fontSize: 16),
    );
  }

  // Handle login
  Future<void> _handleLogin() async {
    // Validate form
    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _captchaController.text.isEmpty) {
      _showErrorSnackBar('Please fill in all required fields');
      return;
    }

    if (!CaptchaService.validateCaptcha(_captchaController.text)) {
      _showErrorSnackBar('Invalid captcha');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await ApiService.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      setState(() {
        _isLoading = false;
      });

      // Debug: Print the result
      print('Login Result: $result');

      if (result['success']) {
        // Store the access token for future API calls
        final token = result['token']; // API service already extracts 'access_token' as 'token'
        final user = result['user']; // API service already extracts 'user'
        
        // Save authentication data
        await AuthService.saveAuthData(token: token, user: user);
        
        print('Login successful!');
        print('Access Token: $token');
        print('User: $user');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login successful! Welcome back to Gio Money.'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } else {
        // Show error messages
        String errorMessage = 'Login failed';
        
        if (result['errors'] != null) {
          if (result['errors'] is List) {
            final errors = result['errors'] as List<dynamic>;
            if (errors.isNotEmpty) {
              errorMessage = errors.join(', ');
            }
          } else if (result['errors'] is Map) {
            final errors = result['errors'] as Map<String, dynamic>;
            if (errors.containsKey('email')) {
              errorMessage = errors['email'] is List ? errors['email'][0] : errors['email'].toString();
            } else if (errors.containsKey('password')) {
              errorMessage = errors['password'] is List ? errors['password'][0] : errors['password'].toString();
            } else if (errors.containsKey('network')) {
              errorMessage = errors['network'] is List ? errors['network'][0] : errors['network'].toString();
            } else {
              // Try to get any error message
              final errorList = <String>[];
              errors.forEach((key, value) {
                if (value is List) {
                  errorList.addAll(value.cast<String>());
                } else if (value is String) {
                  errorList.add(value);
                }
              });
              if (errorList.isNotEmpty) {
                errorMessage = errorList.join(', ');
              }
            }
          }
        }
        
        print('Login Error: $result');
        _showErrorSnackBar(errorMessage);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('An error occurred during login');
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

  Widget _buildTextField(String label, {bool obscureText = false, TextEditingController? controller}) {
    bool isPassword = label == 'Password';
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? !_passwordVisible : obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF2A4067),
        hintText: label,
        hintStyle: const TextStyle(color: Colors.white54),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.blueAccent),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _passwordVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white54,
                ),
                onPressed: () {
                  setState(() {
                    _passwordVisible = !_passwordVisible;
                  });
                },
              )
            : null,
      ),
    );
  }
}