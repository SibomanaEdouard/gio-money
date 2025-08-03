import 'package:flutter/material.dart';

class MainDrawer extends StatefulWidget {
  const MainDrawer({super.key});

  @override
  State<MainDrawer> createState() => _MainDrawerState();
}

class _MainDrawerState extends State<MainDrawer> {
  bool _showMoreOptions = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF22335C),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: const [
                Icon(Icons.account_balance_wallet, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Text('Gio Money', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet, color: Colors.blueAccent),
            title: const Text('Deposit'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/deposit');
            },
          ),
          ListTile(
            leading: const Icon(Icons.money_off, color: Colors.blueAccent),
            title: const Text('Withdraw'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/withdraw');
            },
          ),
          ListTile(
            leading: const Icon(Icons.savings, color: Colors.blueAccent),
            title: const Text('FDR'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/fdr_plan');
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance, color: Colors.blueAccent),
            title: const Text('DPS'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/dps_plan');
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance, color: Colors.blueAccent),
            title: const Text('Loan'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/loan_plan');
            },
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz, color: Colors.blueAccent),
            title: const Text('Transfer'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.more_horiz, color: Colors.blueAccent),
            title: const Text('More'),
            trailing: Icon(
              _showMoreOptions ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: Colors.blueAccent,
            ),
            onTap: () {
              setState(() {
                _showMoreOptions = !_showMoreOptions;
              });
            },
          ),
          if (_showMoreOptions) ...[
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: ListTile(
                leading: const Icon(Icons.person, color: Colors.blueAccent, size: 20),
                title: const Text('Profile Complete', style: TextStyle(fontSize: 14)),
                onTap: () {
                  Navigator.pushNamed(context, '/profile-settings');
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: ListTile(
                leading: const Icon(Icons.settings, color: Colors.blueAccent, size: 20),
                title: const Text('Settings', style: TextStyle(fontSize: 14)),
                onTap: () {
                  // TODO: Navigate to Settings
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: ListTile(
                leading: const Icon(Icons.help, color: Colors.blueAccent, size: 20),
                title: const Text('Help & Support', style: TextStyle(fontSize: 14)),
                onTap: () {
                  Navigator.pushNamed(context, '/faq');
                },
              ),
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.blueAccent),
            title: const Text('Dashboard'),
            onTap: () => Navigator.pushReplacementNamed(context, '/dashboard'),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Logout'),
            onTap: () {}, // Add logout logic
          ),
        ],
      ),
    );
  }
}