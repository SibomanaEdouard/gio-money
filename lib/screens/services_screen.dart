import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../widgets/about_us_footer.dart';

class ServicesScreen extends StatelessWidget {
  ServicesScreen({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const LogoWidget(),
        backgroundColor: const Color(0xFF14233D),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
          ),
        ],
      ),
      endDrawer: const MainDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeaderImageTitle(title: 'Our Services'),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'We make your life comfortable with our services.',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14233D),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  
                  // Services Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 2 : 1,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    children: [
                      _ServiceCard(
                        icon: Icons.currency_bitcoin,
                        title: 'Cryptocurrency Trading',
                        description: 'Friends of the cryptocurrencies. Trade your cryptos with us without any hassle',
                        color: Colors.orange,
                        onTap: () => Navigator.pushNamed(context, '/crypto'),
                      ),
                      _ServiceCard(
                        icon: Icons.flash_on,
                        title: 'Fast Transfer',
                        description: 'Our Money transfer system is secure and easy. Send your funds to your beneficiaries within Gio Money or to other banks. Transfer within Gio Money is instant and to other banks may take 24 hours.',
                        color: Colors.blue,
                        onTap: () => Navigator.pushNamed(context, '/transfer_internal'),
                      ),
                      _ServiceCard(
                        icon: Icons.account_balance_wallet,
                        title: 'Deposit Funds',
                        description: 'Account-holders of Gio Money are able to deposit their money through our several payment systems. We have online payment services like PayPal, Stripe, Paystack, Skrill, Flutterwave, Mollie, Payeer, etc.',
                        color: Colors.green,
                        onTap: () => Navigator.pushNamed(context, '/deposit'),
                      ),
                      _ServiceCard(
                        icon: Icons.money_off,
                        title: 'Withdraw Funds',
                        description: 'Account-holders of Gio Money are able to withdraw money from their account. Without verification, any withdrawal won\'t be completed, so you can trust Gio Money.',
                        color: Colors.red,
                        onTap: () => Navigator.pushNamed(context, '/withdraw'),
                      ),
                      _ServiceCard(
                        icon: Icons.savings,
                        title: 'Fixed Deposit Receipt',
                        description: 'Invest in our FDR schemes with competitive interest rates. Choose from Winner Deposit (6%), God Plan (8%), or Brutal Plan (10%).',
                        color: Colors.purple,
                        onTap: () => Navigator.pushNamed(context, '/fdr_plan'),
                      ),
                      _ServiceCard(
                        icon: Icons.account_balance,
                        title: 'Deposit Pension Scheme',
                        description: 'Grow your deposit with us through our DPS plans. StartPlan 25K, AdvancePlan 100K, or ElitePlan 1M with excellent returns.',
                        color: Colors.teal,
                        onTap: () => Navigator.pushNamed(context, '/dps_plan'),
                      ),
                      _ServiceCard(
                        icon: Icons.payment,
                        title: 'Take Loan',
                        description: 'We have several plans to apply for a loan. You may apply to our loan plans by submitting some of your valid information.',
                        color: Colors.indigo,
                        onTap: () => Navigator.pushNamed(context, '/loan_plan'),
                      ),
                      _ServiceCard(
                        icon: Icons.security,
                        title: 'Secure Service',
                        description: 'Every balance subtracting transaction needs OTP verification so you can feel safe about your funds. Also, you can use the Google Authenticator app on your cellphone and enable 2FA security.',
                        color: Colors.green.shade700,
                        onTap: () => Navigator.pushNamed(context, '/profile-settings'),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Why Choose Us Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14233D),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Why Choose Us?',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'We are giving you the best services',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Expanded(
                              child: _FeatureCard(
                                icon: Icons.security,
                                title: 'Secure Service',
                                description: 'OTP verification for all transactions with 2FA support',
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: _FeatureCard(
                                icon: Icons.money,
                                title: 'Lowest Transaction Fee',
                                description: 'Much lower fees compared to other banks',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/registration'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A3F5),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Get Started', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const AboutUsFooter(),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14233D),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF00A3F5), size: 40),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}