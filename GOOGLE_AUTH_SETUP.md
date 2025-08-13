# Google Authentication Setup Guide

This guide will help you set up Google OAuth2 authentication for the Gio Money app.

## Prerequisites

1. **Google Cloud Console Project**: You need a Google Cloud Console project
2. **OAuth 2.0 Credentials**: You need to create OAuth 2.0 client IDs for your platforms

## Step 1: Google Cloud Console Setup

### 1.1 Create/Select Project
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Note down your **Project ID** and **Project Number**

### 1.2 Enable Google Sign-In API
1. Go to **APIs & Services > Library**
2. Search for "Google Sign-In API" and enable it
3. Also enable "Google+ API" if available

### 1.3 Configure OAuth Consent Screen
1. Go to **APIs & Services > OAuth consent screen**
2. Choose **External** user type (unless you have a Google Workspace)
3. Fill in required fields:
   - App name: "Gio Money"
   - User support email: your email
   - Developer contact information: your email
4. Add scopes: `email`, `profile`, `openid`
5. Save and continue

### 1.4 Create OAuth 2.0 Credentials

#### For Android:
1. Go to **APIs & Services > Credentials**
2. Click **Create Credentials > OAuth 2.0 Client ID**
3. Select **Android** as application type
4. Package name: `com.example.gio_money_app` (or your actual package name)
5. SHA-1 certificate fingerprint: 
   - For debug: Run `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`
   - For release: Use your release keystore SHA-1
6. Click **Create**
7. Note down the **Client ID**

#### For iOS:
1. Create another OAuth 2.0 Client ID
2. Select **iOS** as application type
3. Bundle ID: `com.example.gioMoneyApp` (or your actual bundle ID from ios/Runner/Info.plist)
4. Click **Create**
5. Note down the **Client ID**

#### For Web (if needed):
1. Create another OAuth 2.0 Client ID
2. Select **Web application** as application type
3. Add authorized origins if needed
4. Click **Create**

## Step 2: Download Configuration Files

### 2.1 For Android:
1. In Google Cloud Console, go to **APIs & Services > Credentials**
2. Find your Android OAuth 2.0 client ID
3. Download the `google-services.json` file
4. Place it in `android/app/google-services.json`

### 2.2 For iOS:
1. In Google Cloud Console, go to **APIs & Services > Credentials**
2. Find your iOS OAuth 2.0 client ID
3. Download the `GoogleService-Info.plist` file
4. Place it in `ios/Runner/GoogleService-Info.plist`

## Step 3: Update App Configuration

### 3.1 Android Configuration
Add this to `android/app/build.gradle` (if not already present):
```gradle
plugins {
    id 'com.google.gms.google-services'
}
```

Add this to `android/build.gradle` (project level):
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

### 3.2 iOS Configuration
1. Open `ios/Runner.xcworkspace` in Xcode
2. Right-click on Runner and select "Add Files to Runner"
3. Select the `GoogleService-Info.plist` file you downloaded
4. Make sure it's added to the Runner target

Add this to `ios/Runner/Info.plist` inside `<dict>`:
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>REVERSED_CLIENT_ID from GoogleService-Info.plist</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>REVERSED_CLIENT_ID from GoogleService-Info.plist</string>
        </array>
    </dict>
</array>
```

## Step 4: Update Flutter Code

The Google Sign-In service is already implemented in `lib/services/google_auth_service.dart`. You may need to add specific client IDs if you want to be more explicit:

```dart
static final GoogleSignIn _googleSignIn = GoogleSignIn(
  clientId: 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com', // Optional: for web
  scopes: [
    'email',
    'profile',
    'openid',
  ],
);
```

## Step 5: Test the Implementation

1. Run `flutter clean && flutter pub get`
2. Build and run the app on a device (not emulator for best results)
3. Try the Google Sign-In flow
4. Check the console logs for the access token

## How the Access Token Works

1. **User taps "Continue with Google"**
2. **Google Sign-In SDK** opens Google's authentication flow
3. **User authenticates** with Google
4. **Google returns** an access token and user info
5. **Your app sends** the access token to your backend via `ApiService.socialLogin()`
6. **Your backend verifies** the token with Google's servers
7. **Your backend returns** your own JWT token for the user

## Troubleshooting

### Common Issues:

1. **"Sign in failed"**: Check SHA-1 fingerprint matches
2. **"Package name mismatch"**: Ensure package name in Google Console matches your app
3. **"Bundle ID mismatch"**: Ensure bundle ID in Google Console matches your iOS app
4. **Configuration files missing**: Ensure `google-services.json` and `GoogleService-Info.plist` are in correct locations

### Debug Tips:

1. Check console logs for detailed error messages
2. Verify configuration files are properly placed
3. Test on physical device rather than emulator
4. Ensure all required APIs are enabled in Google Cloud Console

## Security Notes

1. **Never commit** `google-services.json` or `GoogleService-Info.plist` to public repositories
2. **Use different projects** for development and production
3. **Rotate keys** regularly for production apps
4. **Verify tokens** on your backend server, never trust client-side tokens alone

## Backend Integration

Your backend should verify the Google access token by calling:
```
https://www.googleapis.com/oauth2/v1/tokeninfo?access_token=ACCESS_TOKEN
```

This returns user information that you can use to create/authenticate the user in your system.