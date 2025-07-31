import 'package:flutter/material.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  bool _agreed = false;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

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
              _buildTextField('First Name'),
              const SizedBox(height: 10),
              _buildLabel('Last Name'),
              _buildTextField('Last Name'),
              const SizedBox(height: 10),
              _buildLabel('E-Mail Address'),
              _buildTextField('E-Mail Address'),
              const SizedBox(height: 10),
              _buildLabel('Password'),
              _buildTextField('Password', obscureText: true),
              const SizedBox(height: 10),
              _buildLabel('Confirm Password'),
              _buildTextField('Confirm Password', obscureText: true),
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
                      children: const [
                        Text('8', style: TextStyle(color: Colors.lightBlue, fontSize: 22, letterSpacing: 2)),
                        SizedBox(width: 8),
                        Text('6', style: TextStyle(color: Colors.lightBlue, fontSize: 22, letterSpacing: 2)),
                        SizedBox(width: 8),
                        Text('6', style: TextStyle(color: Colors.lightBlue, fontSize: 22, letterSpacing: 2)),
                      ],
                    ),
                    Icon(Icons.refresh, color: Colors.lightBlue),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _buildTextField('Enter Captcha'),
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
                  onPressed: _agreed
                      ? () {
                          // Handle registration logic
                        }
                      : null,
                  child: const Text('Register'),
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

  // Helper for styled text field
  Widget _buildTextField(String label, {bool obscureText = false}) {
    bool isPassword = label == 'Password';
    bool isConfirmPassword = label == 'Confirm Password';

    return TextFormField(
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