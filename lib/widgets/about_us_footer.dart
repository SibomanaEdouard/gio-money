import 'package:flutter/material.dart';

class AboutUsFooter extends StatelessWidget {
  const AboutUsFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF14233D),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // About Us Section
          const Text(
            'About Us',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'At Gio.Money, we are redefining the future of digital finance. As a flagship product of the investment group Gio Financial, our mission is clear: to deliver seamless, transparent, and secure financial services to individuals and businesses across the globe.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Backed by the strength and expertise of Gio Financial, Gio.Money offers a robust ecosystem that includes money transfers, crypto exchanges, asset management, and more — all integrated into a sleek and intuitive platform built for performance.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          
          // Our Mission
          const Text(
            'Our Mission',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'To bridge the gap between traditional banking and the modern digital economy. We believe financial freedom should be accessible, efficient, and borderless — and we\'re here to make that a reality.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          
          // Our Technology
          const Text(
            'Our Technology',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Every transaction on Gio.Money is powered by cutting-edge systems designed for speed, security, and reliability. From real-time analytics to advanced fraud detection and blockchain integration, we ensure our users are always protected and in control.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          
          // Our Core Values
          const Text(
            'Our Core Values',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          _buildCoreValue('Trust & Security', 'Your money and data are protected with bank-grade encryption and continuous monitoring.'),
          _buildCoreValue('Simplicity', 'We remove complexity, so you can focus on what matters.'),
          _buildCoreValue('Transparency', 'No hidden fees. No tricks. Just clean, honest financial tools.'),
          _buildCoreValue('Innovation', 'Constant updates, new features, and smarter tools driven by user needs.'),
          const SizedBox(height: 16),
          
          // The Gio Financial Legacy
          const Text(
            'The Gio Financial Legacy',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'As part of Gio Financial, Gio.Money inherits the vision of a diversified investment powerhouse focused on growth, digital transformation, and ethical finance. Our group\'s commitment to excellence drives every product we build.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          
          // Why Choose Gio.Money
          const Text(
            'Why Choose Gio.Money?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Because we combine the trust of an established financial group with the innovation of a fintech startup. We\'re not just keeping up with the future — we\'re helping to shape it.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Join thousands of users who trust Gio.Money for their digital financial needs. Welcome to the smarter side of money. Welcome to Gio.Money.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          
          // Contact Us Section
          const Text(
            'Contact Us',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          _buildContactItem(Icons.location_on, '# 10 Clarke Street, Orange Walk, Belize'),
          const SizedBox(height: 8),
          _buildContactItem(Icons.email, 'gio@gio.money'),
          const SizedBox(height: 8),
          _buildContactItem(Icons.phone, '+454512418544'),
          const SizedBox(height: 24),
          
          // Quick Links
          const Text(
            'Quick Links',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          _buildQuickLink(context, 'Register', '/registration'),
          _buildQuickLink(context, 'Our Branches', '/branches'),
          _buildQuickLink(context, 'Contact', '/contact'),
          const SizedBox(height: 24),
          
          // Page Links
          const Text(
            'Page',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          _buildQuickLink(context, 'Company Policy', '/company-policy'),
          _buildQuickLink(context, 'Privacy Policy', '/privacy-policy'),
          _buildQuickLink(context, 'Terms of Service', '/terms-of-service'),
          _buildQuickLink(context, 'Acceptance Contract', '/acceptance-contract'),
          const SizedBox(height: 24),
          
          // Copyright
          Center(
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'Gio',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Copyright © 2025 Gio Money All Right Reserved',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoreValue(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8, right: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickLink(BuildContext context, String text, String route) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, route);
        },
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white70,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
} 