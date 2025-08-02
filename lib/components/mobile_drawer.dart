import 'package:flutter/material.dart';

class MobileDrawer extends StatelessWidget {
  final String activeNavItem;
  final Function(String)? onNavItemChanged;

  const MobileDrawer({
    super.key,
    this.activeNavItem = 'Transfer',
    this.onNavItemChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header with Logo
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF14233D)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/image.png',
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gio',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'money',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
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
              ],
            ),
          ),
          // Navigation Links
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildNavTile(context, 'Deposit', Icons.account_balance),
                _buildNavTile(context, 'Withdraw', Icons.money_off),
                _buildNavTile(context, 'FDR', Icons.savings),
                _buildNavTile(context, 'DPS', Icons.account_balance_wallet),
                _buildNavTile(context, 'Loan', Icons.credit_card),
                _buildNavTile(context, 'Transfer', Icons.swap_horiz),
                _buildNavTile(context, 'More', Icons.more_horiz),
              ],
            ),
          ),
          // Footer with Auth Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Color(0xFF14233D)),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.lightBlue),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Dashboard',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Logout',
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

  Widget _buildNavTile(BuildContext context, String title, IconData icon) {
    final isSelected = activeNavItem == title;

    return ListTile(
      leading: Icon(icon, color: Color(0xFF1E3A8A)),
      title: Text(title),
      selected: isSelected,
      onTap: () {
        onNavItemChanged?.call(title);
        Navigator.pop(context);
      },
    );
  }
}
