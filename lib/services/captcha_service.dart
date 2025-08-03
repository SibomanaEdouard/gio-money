import 'dart:math';

class CaptchaService {
  static String _currentCaptcha = '';
  
  // Generate a new captcha with 6 characters (numbers and alphabets only)
  static String generateCaptcha() {
    final random = Random();
    final chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final captcha = List.generate(6, (_) => chars[random.nextInt(chars.length)]);
    _currentCaptcha = captcha.join('');
    return _currentCaptcha;
  }
  
  // Get current captcha
  static String getCurrentCaptcha() {
    if (_currentCaptcha.isEmpty) {
      return generateCaptcha();
    }
    return _currentCaptcha;
  }
  
  // Validate captcha
  static bool validateCaptcha(String userInput) {
    return userInput.toUpperCase() == _currentCaptcha;
  }
  
  // Refresh captcha
  static String refreshCaptcha() {
    return generateCaptcha();
  }
} 