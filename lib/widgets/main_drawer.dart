import 'package:flutter/material.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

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
              Navigator.pushReplacementNamed(context, '/deposit'); // <-- Update this route to your Deposit page route
            }, // Add navigation logic
          ),
          ListTile(
            leading: const Icon(Icons.money_off, color: Colors.blueAccent),
            title: const Text('Withdraw'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/withdraw'); // <-- Update this route to your Withdraw page route 
            },
          ),
          ListTile(
            leading: const Icon(Icons.savings, color: Colors.blueAccent),
            title: const Text('FDR'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/fdr_plan'); // <-- Update this route to your FDR Plan page route  
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance, color: Colors.blueAccent),
            title: const Text('DPS'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/dps_plan'); // <-- Update this route to your DPS Plan page route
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
            onTap: () {},
          ),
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