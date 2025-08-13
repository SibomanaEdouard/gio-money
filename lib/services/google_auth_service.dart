import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    // Use Web client ID when running in the browser. For Android/iOS, pass null
    // so the native SDKs use their platform-specific configuration.
    clientId: kIsWeb
        ? '482408121518-4oa3djh1ls34gm44967f4k1oj8ia0g1i.apps.googleusercontent.com'
        : null,
    scopes: [
      'email',
      'profile',
      'openid',
    ],
  );

  /// Sign in with Google and return the access token
  /// For web, uses the modern renderButton approach
  /// For mobile, uses the traditional signIn method
  static Future<GoogleSignInResult?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // For web, try silent sign-in first
        print('Attempting silent sign-in for web...');
        GoogleSignInAccount? googleUser = await _googleSignIn.signInSilently();
        
        if (googleUser == null) {
          print('Silent sign-in failed, attempting interactive sign-in...');
          // If silent sign-in fails, try interactive sign-in
          googleUser = await _googleSignIn.signIn();
        }
        
        if (googleUser == null) {
          print('User cancelled the sign-in or popup was blocked');
          return null;
        }

        print('Google user obtained: ${googleUser.email}');
        
        // Obtain the auth details from the request
        print('Getting authentication details...');
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        // Get the access token
        final String? accessToken = googleAuth.accessToken;
        final String? idToken = googleAuth.idToken;

        if (accessToken == null) {
          print('Failed to get access token from Google');
          throw Exception('Failed to get access token from Google');
        }

        print('Google Sign-In successful!');
        print('Access Token: ${accessToken.substring(0, 20)}...');
        print('ID Token: ${idToken?.substring(0, 20) ?? 'null'}...');
        print('User Email: ${googleUser.email}');
        print('User Name: ${googleUser.displayName}');

        return GoogleSignInResult(
          accessToken: accessToken,
          idToken: idToken,
          user: googleUser,
        );
      } else {
        // For mobile platforms, use the traditional method
        print('Using mobile sign-in method...');
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        
        if (googleUser == null) {
          print('User cancelled the sign-in');
          return null;
        }

        print('Google user obtained: ${googleUser.email}');
        
        // Obtain the auth details from the request
        print('Getting authentication details...');
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        // Get the access token
        final String? accessToken = googleAuth.accessToken;
        final String? idToken = googleAuth.idToken;

        if (accessToken == null) {
          print('Failed to get access token from Google');
          throw Exception('Failed to get access token from Google');
        }

        print('Google Sign-In successful!');
        print('Access Token: ${accessToken.substring(0, 20)}...');
        print('ID Token: ${idToken?.substring(0, 20) ?? 'null'}...');
        print('User Email: ${googleUser.email}');
        print('User Name: ${googleUser.displayName}');

        return GoogleSignInResult(
          accessToken: accessToken,
          idToken: idToken,
          user: googleUser,
        );
      }
    } catch (error) {
      print('Google Sign-In Error: $error');
      
      // Provide more specific error messages
      if (error.toString().contains('popup_closed')) {
        print('Popup was closed or blocked. This might be due to browser security settings.');
        throw Exception('Google sign-in popup was closed. Please allow popups for this site and try again.');
      } else if (error.toString().contains('network')) {
        throw Exception('Network error during Google sign-in. Please check your internet connection.');
      } else {
        throw Exception('Google sign-in failed: $error');
      }
    }
  }

  /// Sign out from Google
  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      print('Google Sign-Out successful');
    } catch (error) {
      print('Google Sign-Out Error: $error');
    }
  }

  /// Check if user is already signed in
  static Future<GoogleSignInAccount?> getCurrentUser() async {
    try {
      return await _googleSignIn.signInSilently();
    } catch (error) {
      print('Google Silent Sign-In Error: $error');
      return null;
    }
  }

  /// Disconnect from Google (revoke access)
  static Future<void> disconnect() async {
    try {
      await _googleSignIn.disconnect();
      print('Google Disconnect successful');
    } catch (error) {
      print('Google Disconnect Error: $error');
    }
  }
}

/// Result class for Google Sign-In
class GoogleSignInResult {
  final String accessToken;
  final String? idToken;
  final GoogleSignInAccount user;

  GoogleSignInResult({
    required this.accessToken,
    this.idToken,
    required this.user,
  });
}