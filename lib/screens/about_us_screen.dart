import 'package:flutter/material.dart';
import '../widgets/about_us_footer.dart';
import '../widgets/logo_widget.dart';
import '../widgets/language_selector.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LogoWidget(),
        backgroundColor: const Color(0xFF14233D), // Dark blue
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
          children: [
            // Hero Section
            _buildHeroSection(),
            
            // Mission, Vision, Goal Section
            _buildMissionSection(),
            
            // Services Section
            _buildServicesSection(),
            
            // Statistics Section
            _buildStatisticsSection(),
            
            // Testimonials Section
            _buildTestimonialsSection(),
            
            // Partners Section
            _buildPartnersSection(),
            
            // Newsletter Section
            _buildNewsletterSection(),
            
            // Footer Section
            _buildFooterSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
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
            'About Us',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMissionSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 3,
            color: const Color(0xFF00A3F5),
          ),
          const SizedBox(height: 10),
          const Text(
            'About Us',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF00A3F5),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'We care about your money and safety.',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 30),
          
          // Mission
          _buildInfoCard(
            icon: Icons.work,
            title: 'Our Mission',
            content: 'At Gio.Money, our mission is simple: Break the barriers of traditional banking and give people full control over their money — globally, securely, and without compromise. We\'re not here to play safe. We\'re here to redefine how finance works in the digital era.',
          ),
          
          const SizedBox(height: 20),
          
          // Vision
          _buildInfoCard(
            icon: Icons.visibility,
            title: 'Our Vision',
            content: 'Gio.Bank will serve all over the world and become the most popular Bank in the universe.',
          ),
          
          const SizedBox(height: 20),
          
          // Goal
          _buildInfoCard(
            icon: Icons.public,
            title: 'Our Goal',
            content: 'agile, and accessible digital banking ecosystem on the planet — one that adapts to people, not the other way around. We aim to eliminate borders, delays, and outdated systems that slow down the financial world.',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF00A3F5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 15),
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
                content,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServicesSection() {
    return Container(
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
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          const Text(
            'Our Services',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'We make your life comfortable with our services.',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 30),
          
          // Services Grid
          Column(
            children: [
              _buildServiceCard(
                icon: Icons.currency_bitcoin,
                title: 'Crypto',
                content: 'Friends of the cryptocurrencies, Trade your Crypto with us without any hassle.',
              ),
              const SizedBox(height: 20),
              _buildServiceCard(
                icon: Icons.swap_horiz,
                title: 'Fast Transfer',
                content: 'Gio.Money transfer system is a secure and easy. Send your funds to your beneficiaries within Gio.Bank or to other banks.',
              ),
              const SizedBox(height: 20),
              _buildServiceCard(
                icon: Icons.payment,
                title: 'Payment',
                content: 'Account holders of Gio.Bank are able to deposit their money through our several payment systems.',
              ),
              const SizedBox(height: 20),
              _buildServiceCard(
                icon: Icons.account_balance_wallet,
                title: 'Withdraw Funds',
                content: 'Account holders of Gio.Bank are able to withdraw money from other account without verification.',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF00A3F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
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
                  content,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF00A3F5).withOpacity(0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'We provide our banking services all over the world',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Gio Money is a secure and robust e-Banking system getting popular all over the world nowadays. We offer the best FDR, DPS & Loan plans to our account holders',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 30),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.people,
                        number: '24M',
                        label: 'Active Users',
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.account_balance,
                        number: '30',
                        label: 'Total Branches',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.location_on,
                        number: '120',
                        label: 'Total Branches',
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.public,
                        number: '240+',
                        label: 'Countries We Support',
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

  Widget _buildStatCard({
    required IconData icon,
    required String number,
    required String label,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 40,
          color: const Color(0xFF00A3F5),
        ),
        const SizedBox(height: 10),
        Text(
          number,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF14233D),
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTestimonialsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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

  Widget _buildPartnersSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Our Partners',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A8A),
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildPartnerLogo('Partner 1'),
              _buildPartnerLogo('Partner 2'),
              _buildPartnerLogo('Partner 3'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerLogo(String name) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          name,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildNewsletterSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF14233D),
      ),
      child: Column(
        children: [
          const Text(
            'Subscribe our newsletter and stay',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Enter email address',
                    hintStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.email, color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
                                    ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A3F5),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                        ),
                        child: const Text(
                          'Subscribe',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterSection(BuildContext context) {
    return Container(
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'At Gio.Money, we are redefining the future of digital finance. As a flagship product of the investment group Gio Financial, our mission is clear: to deliver seamless, transparent, and secure financial services to individuals and businesses across the globe.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          
          const Text(
            'Contact Us',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(Icons.location_on, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  '1901, Carter Street, George Town, Exon',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Row(
            children: [
              Icon(Icons.email, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text(
                'hello@GIO.MONEY',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const Row(
            children: [
              Icon(Icons.phone, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text(
                '+180012345678',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Quick Links
          const Text(
            'Quick Links',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, '/company-policy');
            },
            child: const Text(
              'Company Policy',
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // About Us Footer
          const AboutUsFooter(),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header with Logo
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF14233D),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // Actual logo image
                        Image.asset(
                          'assets/images/image.png',
                          width: 70,
                          height: 70,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                         
                        ),
                      ],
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
          // Navigation Links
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
                    // TODO: Add Services page later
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
          // Footer with Language Selector and Auth Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF14233D),
            ),
            child: Column(
              children: [
                // Language Selector
                LanguageSelector(
                  onLanguageChanged: (String language) {
                    // Handle language change
                    print('Language changed to: $language');
                    // Here you can implement actual language switching logic
                  },
                ),
                const SizedBox(height: 16),
                // Auth Buttons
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
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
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
                          style: TextStyle(
                            fontSize: 14,
                          ),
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