import 'package:flutter/material.dart';
import 'dart:math';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/captcha_service.dart';
import '../widgets/logo_widget.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  bool _agreed = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _isLoading = false;
  String _currentCaptcha = '';
  
  // Form controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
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
    final isLoggedIn = await AuthService.isLoggedIn();
    if (isLoggedIn && mounted) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
          'Create New Account',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // Debug logout button for testing
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await AuthService.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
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
                      'Welcome!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Provide your information to create a new account.',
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
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              // Google Register Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4285F4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: const Icon(Icons.g_mobiledata, size: 28),
                  label: const Text(
                    'Register with Google',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {},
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
              // First Name Field with red asterisk
              _buildLabel('First Name'),
              _buildTextField('First Name', controller: _firstNameController),
              const SizedBox(height: 10),
              _buildLabel('Last Name'),
              _buildTextField('Last Name', controller: _lastNameController),
              const SizedBox(height: 10),
              _buildLabel('E-Mail Address'),
              _buildTextField('E-Mail Address', controller: _emailController),
              const SizedBox(height: 10),
              _buildLabel('Password'),
              _buildTextField('Password', obscureText: true, controller: _passwordController),
              const SizedBox(height: 10),
              _buildLabel('Confirm Password'),
              _buildTextField('Confirm Password', obscureText: true, controller: _confirmPasswordController),
              const SizedBox(height: 10),

              // Captcha Section
              _buildLabel('Captcha'),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Color(0xFF192B4D),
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
              const SizedBox(height: 16),

              // Agreement Section
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _agreed,
                    onChanged: (value) {
                      setState(() {
                        _agreed = value ?? false;
                      });
                    },
                    activeColor: Colors.blue,
                  ),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                        children: [
                          const TextSpan(text: 'I agree with '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: const TextStyle(color: Colors.blueAccent, decoration: TextDecoration.underline),
                          ),
                          const TextSpan(text: ', '),
                          TextSpan(
                            text: 'Terms of Service Acceptance contract',
                            style: const TextStyle(color: Colors.blueAccent, decoration: TextDecoration.underline),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Register Button (full width, enabled only if agreed)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _agreed ? Colors.blue[700] : Colors.blue[300],
                    foregroundColor: Colors.white, // Always white text
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    elevation: _agreed ? 2 : 0,
                    // Force white text even when disabled
                    disabledForegroundColor: Colors.white.withOpacity(0.7),
                  ),
                  onPressed: _agreed && !_isLoading
                      ? () async {
                          await _handleRegistration();
                        }
                      : null,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Register'),
                ),
              ),
              const SizedBox(height: 10),
              // Removed bottom Back to Home button
            ],
          ),
        ),
      ),
    );
  }

  // Helper for label with red asterisk
  Widget _buildLabel(String label) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        ],
      ),
    );
  }

  // Handle registration
  Future<void> _handleRegistration() async {
    // Validate form
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showErrorSnackBar('Please fill in all required fields');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorSnackBar('Passwords do not match');
      return;
    }

    if (!_agreed) {
      _showErrorSnackBar('Please agree to the terms and conditions');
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
      final result = await ApiService.register(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
        agree: _agreed,
      );

      setState(() {
        _isLoading = false;
      });

      // Debug: Print the result
      print('Registration Result: $result');

      if (result['success']) {
        // Show success message and navigate to dashboard
        if (mounted) {
          // Store the access token for future API calls
          final token = result['token'];
          final user = result['user'];
          
          // Save authentication data
          await AuthService.saveAuthData(token: token, user: user);
          
          print('Registration successful!');
          print('Access Token: $token');
          print('User: $user');
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration successful! Please complete your profile.'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Navigate to profile completion first
          Navigator.pushReplacementNamed(
            context, 
            '/profile-completion',
            arguments: _emailController.text,
          );
        }
      } else {
        // Show error messages
        String errorMessage = 'Something went wrong';
        
        if (result['errors'] != null) {
          if (result['errors'] is List) {
            final errors = result['errors'] as List<dynamic>;
            if (errors.isNotEmpty) {
              errorMessage = errors.join(', ');
            }
          } else if (result['errors'] is Map) {
            final errors = result['errors'] as Map<String, dynamic>;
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
        
        print('Registration Error: $result');
        _showErrorSnackBar(errorMessage);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('An error occurred during registration');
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

  // Helper for styled text field
  Widget _buildTextField(String label, {bool obscureText = false, TextEditingController? controller}) {
    bool isPassword = label == 'Password';
    bool isConfirmPassword = label == 'Confirm Password';

    return TextFormField(
      controller: controller,
      obscureText: isPassword
          ? !_passwordVisible
          : isConfirmPassword
              ? !_confirmPasswordVisible
              : obscureText,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF2A4067),
        labelText: null,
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
        suffixIcon: (isPassword || isConfirmPassword)
            ? IconButton(
                icon: Icon(
                  (isPassword
                          ? _passwordVisible
                          : _confirmPasswordVisible)
                      ? Icons.visibility
                      : Icons.visibility_off,
                  color: Colors.white54,
                ),
                onPressed: () {
                  setState(() {
                    if (isPassword) {
                      _passwordVisible = !_passwordVisible;
                    } else if (isConfirmPassword) {
                      _confirmPasswordVisible = !_confirmPasswordVisible;
                    }
                  });
                },
              )
            : null,
      ),
    );
  }
}