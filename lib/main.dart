import 'package:flutter/material.dart';
import 'screens/fdr_preview_screen.dart';
import 'screens/support_email_screen.dart';
import 'screens/transfer_history_screen.dart';
import 'screens/beneficiaries_screen.dart';
import 'screens/wire_transfer_screen.dart';
import 'package:gio_money_app/screens/loan_list_screen.dart';
import 'screens/registration_screen.dart'; // Import the RegistrationScreen
import 'screens/login_screen.dart'; // Import the LoginScreen
import 'screens/home_screen.dart'; // Import the HomeScreen
import 'screens/about_us_screen.dart'; // Import the AboutUsScreen
import 'screens/company_policy_screen.dart'; // Import the CompanyPolicyScreen
import 'screens/privacy_policy_screen.dart'; // Import the PrivacyPolicyScreen
import 'screens/terms_of_service_screen.dart'; // Import the TermsOfServiceScreen
import 'screens/branches_screen.dart'; // Import the BranchesScreen
import 'screens/acceptance_contract_screen.dart'; // Import the AcceptanceContractScreen
import 'screens/contact_screen.dart'; // Import the ContactScreen
import 'screens/dashboard_screen.dart';
import 'screens/dps_plan_screen.dart'; // Import the DpsPlanScreen
import 'screens/dps_list_screen.dart'; // Import the DpsListScreen
import 'screens/loan_plan_screen.dart';
import 'screens/fdr_list_screen.dart';
import 'screens/fdr_plan_screen.dart'; // Import the FdrPlanScreen
import 'screens/withdraw_screen.dart'; // Import the WithdrawScreen
import 'screens/deposit.dart'; // Import the Deposit screen
import 'screens/faq_screen.dart'; // Import the FaqScreen
import 'screens/profile_settings_screen.dart';
import 'screens/services_screen.dart';
import 'screens/crypto_trading_screen.dart';
import 'screens/transfer_internal_screen.dart';
import 'screens/transfer_external_screen.dart';
import 'screens/global_stats_screen.dart';
import 'screens/payment_methods_screen.dart';
import 'screens/how_it_works_screen.dart';
import 'screens/account_settings_screen.dart';
import 'screens/card_management_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/kyc_screen.dart';
import 'screens/kyc_verification_screen.dart';

import 'screens/email_verification_screen.dart';
import 'screens/mobile_verification_screen.dart';
import 'screens/verification_status_screen.dart';
import 'screens/profile_completion_screen.dart';
import 'widgets/auth_wrapper.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gio.money', // Update the app title here
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const AuthWrapper(),
      routes: {
        '/home': (context) => const HomeScreen(), // Define Home route
        '/login': (context) => const LoginScreen(),
        '/registration': (context) => const RegistrationScreen(), // Define route
        '/about-us': (context) => const AboutUsScreen(), // Define About Us route
        '/company-policy': (context) => const CompanyPolicyScreen(), // Define Company Policy route
        '/privacy-policy': (context) => const PrivacyPolicyScreen(), // Define Privacy Policy route
        '/terms-of-service': (context) => const TermsOfServiceScreen(), // Define Terms of Service route
        '/branches': (context) => const BranchesScreen(), // Define Branches route
        '/acceptance-contract': (context) => const AcceptanceContractScreen(), // Define Acceptance Contract route
        '/contact': (context) => const ContactScreen(), // Define Contact route
        '/dashboard': (context) => DashboardScreen(),
        '/dps_plan': (context) => DpsPlanScreen(),
        '/dps_list': (context) => DpsListScreen(),
        '/loan_plan': (context) => LoanPlanScreen(),
        '/loan_list': (context) => LoanListScreen(),
        '/fdr_plan': (context) => FdrPlanScreen(),
        '/fdr_list': (context) => FdrListScreen(),
        '/fdr_preview': (context) {
          final verificationId = (ModalRoute.of(context)?.settings.arguments ?? '').toString();
          return FdrPreviewScreen(verificationId: verificationId);
        },
        '/withdraw': (context) => WithdrawScreen(), // Define Withdraw route
        '/deposit': (context) => DepositScreen(), // Define Deposit route
        '/faq': (context) => const FaqScreen(), // Define FAQ route
        '/support-email': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          String? subject;
          String? body;
          if (args is Map) {
            subject = args['subject']?.toString();
            body = args['body']?.toString();
          }
          return SupportEmailScreen(prefillSubject: subject, prefillBody: body);
        },
        '/transfer-history': (context) => const TransferHistoryScreen(),
        '/beneficiaries': (context) => const BeneficiariesScreen(),
        '/wire_transfer': (context) => const WireTransferScreen(),
        '/profile-settings': (context) => const ProfileSettingsScreen(),
        '/services': (context) => ServicesScreen(),
        '/crypto': (context) => CryptoTradingScreen(),
        '/transfer_internal': (context) => const TransferInternalScreen(),
        '/transfer_external': (context) => const TransferExternalScreen(),
        '/global_stats': (context) => GlobalStatsScreen(),
        '/payment_methods': (context) => PaymentMethodsScreen(),
        '/how_it_works': (context) => HowItWorksScreen(),
        '/account_settings': (context) => const AccountSettingsScreen(),
        '/card_management': (context) => const CardManagementScreen(),
        '/notifications': (context) => NotificationsScreen(),
        '/kyc': (context) => const KYCScreen(),
        '/kyc-verification': (context) {
          final sessionUrl = ModalRoute.of(context)?.settings.arguments as String?;
          return KycVerificationScreen(sessionUrl: sessionUrl);
        },

        '/email-verification': (context) {
          final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
          return EmailVerificationScreen(email: email);
        },
        '/mobile-verification': (context) {
          final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
          return MobileVerificationScreen(email: email);
        },
        '/verification-status': (context) => const VerificationStatusScreen(),
        '/profile-completion': (context) {
          final email = ModalRoute.of(context)?.settings.arguments as String? ?? '';
          return ProfileCompletionScreen(email: email);
        },

      },
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sign in to Gio.money',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'E-Mail Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Handle sign-in logic
                },
                child: const Text('Sign In'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/registration'); // Navigate to RegistrationScreen
                },
                child: const Text('Create New Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}