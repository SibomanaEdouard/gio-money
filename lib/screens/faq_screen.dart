import 'package:flutter/material.dart';
import '../widgets/about_us_footer.dart';
import '../widgets/logo_widget.dart';
import '../widgets/language_selector.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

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
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Section with building image background
            Container(
              width: double.infinity,
              height: 200,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/building_hero.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.6),
                    ],
                  ),
                ),
                child: const Center(
                  child: Text(
                    'FAQ',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            // FAQ Section
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14233D),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Though we have provided lots of information about us and how we serve what is our working process our terms and conditions our policies etc.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // FAQ Items with expandable dropdowns
                  _buildFaqDropdown(
                    'Is opening an account is free?',
                    'Yes, we don\'t take any fees for opening an account. Depending on the plan you answer, a minimum deposit will be required that will be deposited in your initial account and that you can withdraw at any time.',
                  ),
                  _buildFaqDropdown(
                    'Is it possible to send money from Gio Money to another bank?',
                    'Yes, you can send money from Gio Money to another bank?',
                  ),
                  _buildFaqDropdown(
                    'How to open an account?',
                    'Get the registration form by clicking on the Sing Up button on the top bar. Provide all information and click on the Sign Up button.',
                  ),
                  _buildFaqDropdown(
                    'Does Gio Money share our information for advertisement?',
                    'No, we don\'t provide our account holder\'s information to any third-party organization.',
                  ),
                  _buildFaqDropdown(
                    'How to take a loan?',
                    'We have several loan plans. Choose the best plan suitable for you and just click on the Apply Now button and put the amount.',
                  ),
                  _buildFaqDropdown(
                    'How to open a FDR',
                    'We have several FDR plans. Choose the best plan suitable for you and just click on the Apply Now button and put the amount.',
                  ),
                ],
              ),
            ),

            // Services Section with solid sky blue background
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF00A3F5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 3,
                    color: const Color(0xFF00A3F5),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Our Services',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'We make your life comfortable with our services.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Services Grid with white cards
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,
                    children: [
                      _buildServiceCard(
                        '3',
                        'Friends of the cryocurrencies. Trade your cryptos with us without any hassle',
                        Icons.currency_bitcoin,
                      ),
                      _buildServiceCard(
                        'Fast Transfer',
                        'Our Money transfer system is secure and easy. Send your funds to your beneficiaries within Viserbank or to other banks. Transfer within Viserbank is instant and to other banks may take 24 hours.',
                        Icons.swap_horiz,
                      ),
                      _buildServiceCard(
                        'Deposit Funds',
                        'Account-holders of Viserbank are able to deposit their money through our several payment systems. We have online payment services like PayPal, Stripe, Paystack, Skrill, Flutterwave, Mollie, Payeer, etc.',
                        Icons.account_balance_wallet,
                      ),
                      _buildServiceCard(
                        'Withdraw Funds',
                        'Account-holders of Viserbank are able to withdraw money from their account. Without verification, any withdrawal won\'t be completed, so you can trust Viserbank.',
                        Icons.money_off,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Testimonials Section with dark blue background
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF14233D),
              ),
              child: Column(
                children: [
                  _buildReviewCard(
                    'I had opened an account 5 years ago, I feel safe keeping my funds in Gio Money . Their Deposit schemes plans are really helpful.',
                    'Adam Gilly',
                    'CTO, UYT',
                  ),
                  const SizedBox(height: 16),
                  _buildReviewCard(
                    'The is just awesome, best quality service ever I had. You can trust them and deposit your funds. Their Loan plans are really helpful',
                    'Maria Ahsan',
                    'Managing Director, YY',
                  ),
                  const SizedBox(height: 16),
                  _buildReviewCard(
                    'I had opened an account 3 years ago, I feel safe keeping my funds in Gio Money Their Deposit schemes plans are really helpful',
                    'Michel Johnson',
                    'Founder of ZZ',
                  ),
                  const SizedBox(height: 16),
                  _buildReviewCard(
                    'Best quality service ever I had. The money transfer system is just awesome. The beneficiary listing system makes it quite efficient.',
                    'John Smith',
                    'CEO of CY',
                  ),
                ],
              ),
            ),

            // Global Services Section with solid sky blue background
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF00A3F5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'We provide our banking services all over the world',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gio Money is a secure and robust e-Banking system getting popular all over the world nowadays. We offer the best FDR, DPS & Loan plans to our account holders',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Statistics Grid with white cards
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      _buildStatCard('24M', 'Account Holders', Icons.people),
                      _buildStatCard('3B', 'Total Transaction', Icons.account_balance),
                      _buildStatCard('120', 'Total Branches', Icons.location_on),
                      _buildStatCard('240+', 'Countries We Serve', Icons.public),
                    ],
                  ),
                ],
              ),
            ),

            // Newsletter Section with dark blue background
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF14233D),
              ),
              child: Column(
                children: [
                  const Text(
                    'Subscribe our newsletter and stay connected',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            hintText: 'Enter your email without space',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A3F5),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        child: const Text('Subscribe'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // About Us Section with dark blue background
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF14233D),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About Us',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'At Gio.Money, we are redefining the future of digital finance. As a flagship product of the investment group Gio Financial, our mission is clear: to deliver seamless, transparent, and secure financial services to individuals and businesses across the globe. Backed by the strength and expertise of Gio Financial, Gio.Money offers a robust ecosystem that includes money transfers, crypto exchanges, asset management, and more — all integrated into a sleek and intuitive platform built for performance.\n\nOur Mission\nTo bridge the gap between traditional banking and the modern digital economy. We believe financial freedom should be accessible, efficient, and borderless — and we\'re here to make that a reality.\n\nOur Technology\nEvery transaction on Gio.Money is powered by cutting-edge systems designed for speed, security, and reliability. From real-time analytics to advanced fraud detection and blockchain integration, we ensure our users are always protected and in control.\n\nOur Core Values\nTrust & Security – Your money and data are protected with bank-grade encryption and continuous monitoring.\nSimplicity – We remove complexity, so you can focus on what matters.\nTransparency – No hidden fees. No tricks. Just clean, honest financial tools.\nInnovation – Constant updates, new features, and smarter tools driven by user needs.\n\nThe Gio Financial Legacy\nAs part of Gio Financial, Gio.Money inherits the vision of a diversified investment powerhouse focused on growth, digital transformation, and ethical finance. Our group\'s commitment to excellence drives every product we build.\n\nWhy Choose Gio.Money?\nBecause we combine the trust of an established financial group with the innovation of a fintech startup. We\'re not just keeping up with the future — we\'re helping to shape it. Join thousands of users who trust Gio.Money for their digital financial needs. Welcome to the smarter side of money. Welcome to Gio.Money.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Footer
            const AboutUsFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqDropdown(String question, String answer) {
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

  Widget _buildReviewCard(String review, String name, String title) {
    return Container(
      width: double.infinity,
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

  Widget _buildServiceCard(String title, String description, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 40,
            color: const Color(0xFF00A3F5),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 32,
            color: const Color(0xFF00A3F5),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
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
                    Image.asset(
                      'assets/images/image.png',
                      width: 70,
                      height: 70,
                      fit: BoxFit.contain,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Digital Finance Platform',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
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
                  onTap: () {
                    Navigator.pushNamed(context, '/login');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info, color: Color(0xFF00A3F5)),
                  title: const Text('About Us'),
                  onTap: () {
                    Navigator.pushNamed(context, '/about-us');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.business, color: Color(0xFF00A3F5)),
                  title: const Text('Services'),
                  onTap: () {
                    // TODO: Navigate to Services page
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.help, color: Color(0xFF00A3F5)),
                  title: const Text('FAQ'),
                  onTap: () {
                    Navigator.pushNamed(context, '/faq');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.contact_support, color: Color(0xFF00A3F5)),
                  title: const Text('Contact'),
                  onTap: () {
                    Navigator.pushNamed(context, '/contact');
                  },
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
                    // Handle language change
                    print('Language changed to: $language');
                    // Here you can implement actual language switching logic
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/login');
                        },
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
                        onPressed: () {
                          Navigator.pushNamed(context, '/registration');
                        },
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

 