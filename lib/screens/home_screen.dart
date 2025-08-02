import 'package:flutter/material.dart';
import '../widgets/about_us_footer.dart';
import '../widgets/logo_widget.dart';
import '../widgets/language_selector.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LogoWidget(),
        backgroundColor: const Color(0xFF14233D),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () { Navigator.pop(context); },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () { Scaffold.of(context).openDrawer(); },
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero Section
            _buildHeroSection(),
            
            // About Us Section
            _buildAboutUsSection(),
            
            // Services Section
            _buildServicesSection(),
            
            // Why Choose Us Section
            _buildWhyChooseUsSection(),
            
            // How It Works Section
            _buildHowItWorksSection(),
            
            // Fixed Deposit Scheme Section
            _buildFixedDepositSection(),
            
            // Deposit Pension Scheme Section
            _buildDepositPensionSection(),
            
            // Statistics Section
            _buildStatisticsSection(),
            
            // Testimonials Section
            _buildTestimonialsSection(),
            
            // FAQ Section
            _buildFaqSection(),
            
            // Partners Section
            _buildPartnersSection(),
            
            // Newsletter Section
            _buildNewsletterSection(),
            
            // Footer
            const AboutUsFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Stack(
      children: [
        // Background image
        Container(
          width: double.infinity,
          height: 500,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/home_hero.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Semi-transparent dark overlay
        Container(
          width: double.infinity,
          height: 500,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.3),
                Colors.black.withOpacity(0.7),
              ],
            ),
          ),
        ),
        // Content directly on top of background
        Container(
          width: double.infinity,
          height: 500,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Welcome to the Largest E-banking System, Gio!',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              const Text(
                'Gio Money – Your Bank, Reimagined. Gio Money is a secure, ultra-fast, and intuitive digital banking platform. Access your account, manage your funds, and make transactions with total control — anytime, anywhere. Banking made smart, simple, and 100% yours. 24/7.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A3F5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Create an Account',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Wavy bottom border
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Image.asset(
            'assets/images/hero_wave.png',
            fit: BoxFit.fitWidth,
            height: 60,
          ),
        ),
      ],
    );
  }

  Widget _buildServicesSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF00A3F5),
      child: Column(
        children: [
          const Text(
            'Our Services',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            'We make your life comfortable with our services.',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildServiceCard('Online Payment', 'We have online payment services like PayPal, Stripe, Paystack, Skrill, Flutterwave, Mollie, Payeer, RazorPay, etc.', Icons.payment),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildServiceCard('Take Loan', 'We have several plans to apply for a loan. You may apply to our loan plans by submitting some of your valid information.', Icons.account_balance),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildServiceCard('Deposit Schemes', 'We have two deposit schemes for you, one is Deposit Pension Scheme and another one is the Fixed Deposit Receipt.', Icons.savings),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: _buildServiceCard('Transfer Money', 'You are able to transfer your funds within the Gio Money or other banks we support by adding your beneficiaries', Icons.swap_horiz),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(String title, String description, IconData icon) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 48,
            color: const Color(0xFF00A3F5),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Flexible(
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutUsSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Column(
        children: [
          const Text(
            'About Us',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            'We care about your money and safety.',
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Our Mission',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14233D),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'At Gio.Money, our mission is simple: Break the barriers of traditional banking and give people full control over their money — globally, securely, and without compromise. We\'re not here to play safe. We\'re here to redefine how finance works in the digital era. Powered by real infrastructure, shaped by decades of experience, and driven by the belief that financial freedom should be accessible to all — not just the privileged few. We\'re building a future where your funds move instantly, your data stays protected, and your opportunities aren\'t limited by borders or bureaucracy. Gio.Money exists for those who think different, act fast, and demand more.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF14233D),
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Our Vision',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14233D),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Viserbank will serve all over the world and becomes the most popular Bank in this universe.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF14233D),
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Our Goal',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14233D),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'agile, and accessible digital banking ecosystem on the planet — one that adapts to people, not the other way around. We aim to eliminate borders, delays, and outdated systems that slow down the financial world. Every tool we create, every service we launch, and every update we deploy serves one purpose: To give users total financial freedom, with speed, security, and zero bullshit. Whether you\'re moving millions or managing daily expenses, Gio.Money is built to scale with you — fast, clean, and ready for anything.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF14233D),
                  height: 1.6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWhyChooseUsSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Column(
        children: [
          const Text(
            'Why Choose Us?',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            'We are giving you the best services',
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              _buildFeatureCard('Secure Service', 'Every balance subtracting transactions need OTP verification so You can feel safe about your funds. Also, you can use the google authenticator app on your cellphone and enable 2FA security from the account menu.', Icons.security),
              _buildFeatureCard('Lowest Transaction Fee', 'Our transaction fee is much low comparing to other banks. You can deposit, transfer, and withdraw your funds with the lowest transaction charge. As our transfer system is secure and robust you can trust us.', Icons.account_balance_wallet),
            ],
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A3F5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Get Started',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(String title, String description, IconData icon) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF00A3F5),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              icon,
              size: 30,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 8),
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
        ],
      ),
    );
  }

  Widget _buildHowItWorksSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Column(
        children: [
          const Text(
            'How it works',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            "It's easy to join with Us",
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              _buildStepCard('1', 'Open an Account', 'To be an account holder you have to open an account first.'),
              _buildStepCard('2', 'Verification', 'After registration you need to verify your Email and Mobile Number.'),
              _buildStepCard('3', 'Get Service', 'Now you can get any of our services as our registered account-holder'),
              _buildStepCard('4', 'Deposit', 'Deposit some funds before applying on any FDR or DPS plans.'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepCard(String number, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF00A3F5),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 8),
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
        ],
      ),
    );
  }

  Widget _buildCallToActionSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF14233D),
      child: Column(
        children: [
          const Text(
            'Ready to Get Started?',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildFixedDepositSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Column(
        children: [
          const Text(
            'Fixed Deposit Scheme',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            'Efforts are our rewards are yours!',
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              _buildDepositCard(
                'Brutal plan',
                '10%/ 365 Days',
                [
                  'Lock in Period 365 Days',
                  'Get Profit Every 365 Days',
                  'Profit Rate 10%',
                  'Minimum €1,000,000.00',
                  'Maximum €100,000,000.00',
                ],
              ),
              const SizedBox(height: 20),
              _buildDepositCard(
                'God Plan',
                '8%/ 365 Days',
                [
                  'Lock in Period 180 Days',
                  'Get Profit Every 365 Days',
                  'Profit Rate 8%',
                  'Minimum €250,000.00',
                  'Maximum €5,000,000.00',
                ],
              ),
              const SizedBox(height: 20),
              _buildDepositCard(
                'Winner Deposit',
                '6%/ 180 Days',
                [
                  'Lock in Period 90 Days',
                  'Get Profit Every 180 Days',
                  'Profit Rate 6%',
                  'Minimum €1,000,000.00',
                  'Maximum €100,000,000.00',
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDepositCard(String title, String subtitle, List<String> features) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00A3F5), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF00A3F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_balance,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF00A3F5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...features.map((feature) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF00A3F5),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    feature,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF14233D),
                    ),
                  ),
                ),
              ],
            ),
          )),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A3F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Apply Now',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepositPensionSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF00A3F5),
      child: Column(
        children: [
          const Text(
            'Deposit Pension Scheme',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            'Grow your deposit with us.',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              _buildPensionCard(
                'StartPlan 25K',
                '€2500 /180 Days',
                '6%',
                '€2,500.00',
                '180 Days',
                '10',
                '€25,000.00',
                '€26,500.00',
              ),
              const SizedBox(height: 20),
              _buildPensionCard(
                'AdvancePlan 100K',
                '€10000 /180 Days',
                '8%',
                '€10,000.00',
                '180 Days',
                '10',
                '€100,000.00',
                '€108,000.00',
              ),
              const SizedBox(height: 20),
              _buildPensionCard(
                'ElitePlan 1M',
                '€100000 /180 Days',
                '10%',
                '€100,000.00',
                '180 Days',
                '10',
                '€1,000,000.00',
                '€1,100,000.00',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPensionCard(String title, String subtitle, String interestRate, 
      String perInstallment, String interval, String totalInstallments, 
      String deposit, String youWillGet) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF00A3F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF00A3F5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildPensionFeature('Interest Rate', interestRate),
          _buildPensionFeature('Per Installment', perInstallment),
          _buildPensionFeature('Installment Interval', interval),
          _buildPensionFeature('Total Installment', totalInstallments),
          _buildPensionFeature('Deposit', deposit),
          _buildPensionFeature('You Will Get', youWillGet),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A3F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Apply Now',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPensionFeature(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFF00A3F5),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label $value',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF14233D),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Column(
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              _buildFaqItem('Is opening an account is free?', 'Yes, we don\'t take any fees for opening an account. Depending on the plan you answer, a minimum deposit will be required that will be deposited in your initial account and that you can withdraw at any time.'),
              _buildFaqItem('Is it possible to send money from Gio Money to another bank?', 'Yes, you can send money from Gio Money to another bank.'),
              _buildFaqItem('How to open an account?', 'Get the registration form by clicking on the Sign Up button on the top bar. Provide all information and click on the Sign Up button.'),
              _buildFaqItem('Does Gio Money share our information for advertisement?', 'No, we don\'t provide our account holder\'s information to any third-party organization.'),
              _buildFaqItem('How to take a loan?', 'We have several loan plans. Choose the best plan suitable for you and just click on the Apply Now button and put the amount.'),
              _buildFaqItem('How to open a FDR?', 'We have several FDR plans. Choose the best plan suitable for you and just click on the Apply Now button and put the amount.'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF14233D),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            answer,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTestimonialsSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF14233D),
      child: Column(
        children: [
          const Text(
            'What Our Clients Say',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              _buildReviewCard('I had opened an account 5 years ago, I feel safe keeping my funds in Gio Money. Their Deposit schemes plans are really helpful.', 'Adam Gilly', 'CTO, UYT'),
              _buildReviewCard('The is just awesome, best quality service ever I had. You can trust them and deposit your funds. Their Loan plans are really helpful', 'Maria Ahsan', 'Managing Director, YY'),
              _buildReviewCard('I had opened an account 3 years ago, I feel safe keeping my funds in Gio Money Their Deposit schemes plans are really helpful', 'Michel Johnson', 'Founder of ZZ'),
              _buildReviewCard('Best quality service ever I had. The money transfer system is just awesome. The beneficiary listing system makes it quite efficient.', 'John Smith', 'CEO of CY'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(String review, String name, String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14233D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00A3F5),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) => const Icon(
              Icons.star,
              color: Colors.amber,
              size: 20,
            )),
          ),
          const SizedBox(height: 16),
          Text(
            review,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF00A3F5),
      child: Column(
        children: [
          const Text(
            'Our Plans',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              _buildPricingCard('BASIC', '\$20.00', '/month', ['Basic Features', 'Email Support', '1GB Storage', 'Basic Analytics']),
              _buildPricingCard('PREMIUM', '\$50.00', '/month', ['Premium Features', 'Priority Support', '10GB Storage', 'Advanced Analytics', 'Custom Reports']),
              _buildPricingCard('ENTERPRISE', '\$100.00', '/month', ['Enterprise Features', '24/7 Support', 'Unlimited Storage', 'Advanced Analytics', 'Custom Reports', 'API Access']),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard(String title, String price, String period, List<String> features) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00A3F5),
                ),
              ),
              Text(
                period,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          ...features.map((feature) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.check,
                  color: Color(0xFF00A3F5),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  feature,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF14233D),
                  ),
                ),
              ],
            ),
          )),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF00A3F5).withOpacity(0.08),
      child: Column(
        children: [
          const Text(
            'Our Statistics',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.5,
            children: [
              _buildStatCard('24M', 'Account Holders'),
              _buildStatCard('3B', 'Total Transaction'),
              _buildStatCard('120', 'Total Branches'),
              _buildStatCard('240+', 'Countries We Serve'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String number, String label) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00A3F5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF14233D),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNewsletterSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF14233D),
      child: Column(
        children: [
          const Text(
            'Subscribe to Our Newsletter',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Text(
            'Stay updated with our latest news and offers',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  ),
                ),
              ),
              const SizedBox(width: 15),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPartnersSection() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.white,
      child: Column(
        children: [
          const Text(
            'Our Partners',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.0,
            children: List.generate(6, (index) => Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.business,
                size: 40,
                color: Color(0xFF00A3F5),
              ),
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF14233D)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset('assets/images/image.png', width: 70, height: 70, fit: BoxFit.contain),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () { Navigator.pop(context); },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Digital Finance Platform',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.home, color: Color(0xFF00A3F5)),
                  title: const Text('Home'),
                  onTap: () { Navigator.pushNamed(context, '/home'); },
                ),
                ListTile(
                  leading: const Icon(Icons.info, color: Color(0xFF00A3F5)),
                  title: const Text('About Us'),
                  onTap: () { Navigator.pushNamed(context, '/about-us'); },
                ),
                ListTile(
                  leading: const Icon(Icons.business, color: Color(0xFF00A3F5)),
                  title: const Text('Services'),
                  onTap: () { /* TODO */ },
                ),
                ListTile(
                  leading: const Icon(Icons.help, color: Color(0xFF00A3F5)),
                  title: const Text('FAQ'),
                  onTap: () { Navigator.pushNamed(context, '/faq'); },
                ),
                ListTile(
                  leading: const Icon(Icons.contact_support, color: Color(0xFF00A3F5)),
                  title: const Text('Contact'),
                  onTap: () { Navigator.pushNamed(context, '/contact'); },
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Color(0xFF14233D)),
            child: Column(
              children: [
                LanguageSelector(
                  onLanguageChanged: (String language) {
                    print('Language changed to: $language');
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () { Navigator.pushNamed(context, '/login'); },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () { Navigator.pushNamed(context, '/registration'); },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A3F5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 