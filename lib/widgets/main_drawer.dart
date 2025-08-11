import 'package:flutter/material.dart';
import 'logo_widget.dart';
import '../services/auth_service.dart';

class MainDrawer extends StatefulWidget {
  const MainDrawer({super.key});

  @override
  State<MainDrawer> createState() => _MainDrawerState();
}

class _MainDrawerState extends State<MainDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header with Logo
          Container(
            height: 120,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF14233D), Color(0xFF22335C)],
              ),
            ),
            child: const SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: LogoWidget(
                  width: 50,
                  height: 50,
                  showText: true,
                  textColor: Colors.white,
                  textSize: 20,
                ),
              ),
            ),
          ),
          
          // Main Navigation
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildSection('MAIN SERVICES', [
                  _buildMenuItem(Icons.dashboard, 'Dashboard', '/dashboard', isHome: true),
                  _buildMenuItem(Icons.account_balance_wallet, 'Deposit', '/deposit'),
                  _buildMenuItem(Icons.money_off, 'Withdraw', '/withdraw'),
                  _buildMenuItem(Icons.savings, 'FDR', '/fdr_plan'),
                  _buildMenuItem(Icons.account_balance, 'DPS', '/dps_plan'),
                  _buildMenuItem(Icons.credit_card, 'Loan', '/loan_plan'),
                ]),
                
                _buildSection('TRANSFERS', [
                  _buildMenuItem(Icons.history, 'Transfer History', '/transfer-history'),
                  _buildMenuItem(Icons.swap_horizontal_circle, 'Within Gio Money', '/transfer_internal'),
                  _buildMenuItem(Icons.send, 'Other Banks', '/transfer_external'),
                  _buildMenuItem(Icons.cable, 'Wire Transfer', '/wire_transfer'),
                  _buildMenuItem(Icons.people, 'Beneficiaries', '/beneficiaries'),
                ]),
                
                _buildSection('TRADING & SERVICES', [
                  _buildMenuItem(Icons.currency_bitcoin, 'Crypto Trading', '/crypto'),
                  _buildMenuItem(Icons.business_center, 'Services', '/services'),
                  _buildMenuItem(Icons.credit_card, 'Card Management', '/card_management'),
                  _buildMenuItem(Icons.payment, 'Payment Methods', '/payment_methods'),
                ]),
                
                _buildSection('ACCOUNT', [
                  _buildMenuItem(Icons.person, 'Profile Settings', '/profile-settings'),
                  _buildMenuItem(Icons.settings, 'Account Settings', '/account_settings'),
                  _buildMenuItem(Icons.verified_user, 'KYC Verification', '/kyc'),
                  _buildMenuItem(Icons.notifications, 'Notifications', '/notifications'),
                ]),
                
                _buildSection('SUPPORT & INFO', [
                  _buildMenuItem(Icons.help, 'Help & Support', '/support-email'),
                  _buildMenuItem(Icons.help_outline, 'How It Works', '/how_it_works'),
                  _buildMenuItem(Icons.info, 'About Us', '/about-us'),
                  _buildMenuItem(Icons.location_on, 'Branches', '/branches'),
                  _buildMenuItem(Icons.contact_support, 'Contact', '/contact'),
                  _buildMenuItem(Icons.bar_chart, 'Global Stats', '/global_stats'),
                  _buildMenuItem(Icons.policy, 'Policies', '/privacy-policy'),
                ]),
              ],
            ),
          ),
          
          // Logout Section
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
              child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () async {
                // Show confirmation dialog
                final shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Logout', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                );
                
                if (shouldLogout == true) {
                  await AuthService.logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/login');
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        ...items,
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String route, {bool isHome = false}) {
    return ListTile(
      leading: Icon(
        icon,
        color: isHome ? const Color(0xFF14233D) : Colors.grey.shade700,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: isHome ? FontWeight.w600 : FontWeight.w400,
          color: isHome ? const Color(0xFF14233D) : Colors.grey.shade800,
        ),
      ),
      onTap: () {
        Navigator.pop(context); // Close drawer
        if (isHome) {
          Navigator.pushReplacementNamed(context, route);
        } else {
          Navigator.pushNamed(context, route);
        }
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      visualDensity: VisualDensity.compact,
    );
  }
}