import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // Balance data
  double _balance = 0.0;
  bool _isLoadingBalance = true;
  String? _balanceError;
  String _accountNumber = 'BG74TRHU0405012479097V'; // Default account number

  @override
  void initState() {
    super.initState();
    _fetchBalance();
  }

  Future<void> _fetchBalance() async {
    setState(() {
      _isLoadingBalance = true;
      _balanceError = null;
    });

    try {
      final result = await ApiService.getBalance();
      
      if (result['success']) {
        setState(() {
          _balance = (result['balance'] as num).toDouble();
          _isLoadingBalance = false;
        });
        print('Fetched balance: $_balance');
        
        // Show fallback message if using fallback balance
        if (result['isFallback'] == true && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Balance API not ready yet. Showing fallback balance.'),
              backgroundColor: Colors.blue,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        setState(() {
          _isLoadingBalance = false;
        });
        
        // Handle verification required error
        if (result['error'] == 'verification_required') {
          _balanceError = 'Account verification required';
          // Show toast message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'You need to verify your account first. Please logout and re-login'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 5),
                action: SnackBarAction(
                  label: 'Logout',
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
              ),
            );
          }
        } else {
          _balanceError = result['message'] ?? 'Failed to fetch balance';
        }
      }
    } catch (e) {
      setState(() {
        _balanceError = 'An error occurred while fetching balance';
        _isLoadingBalance = false;
      });
      print('Error fetching balance: $e');
    }
  }

  String _formatBalance(double balance) {
    // Format balance with commas for thousands and 2 decimal places
    return balance.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match match) => '${match[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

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
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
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
            const HeaderImageTitle(title: 'Dashboard'),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  // Create New Account Button
                  Container(
                    width: double.infinity,
                    padding: isMobile
                        ? const EdgeInsets.symmetric(vertical: 16, horizontal: 12)
                        : const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14233D),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Create New Account', style: TextStyle(color: Colors.white, fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  // Balance Card
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: isMobile
                          ? const EdgeInsets.all(16)
                          : const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF22335C),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_isLoadingBalance)
                            const Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Loading balance...',
                                  style: TextStyle(color: Colors.white, fontSize: 18),
                                ),
                              ],
                            )
                          else if (_balanceError != null)
                            Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.orange, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _balanceError!,
                                    style: const TextStyle(color: Colors.orange, fontSize: 16),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.refresh, color: Colors.white),
                                  onPressed: _fetchBalance,
                                  tooltip: 'Refresh Balance',
                                ),
                              ],
                            )
                          else
                            Text(
                              '${_formatBalance(_balance)} EUR',
                              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                          const SizedBox(height: 8),
                          Text(_accountNumber, style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                  // Referral Link
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                    ),
                    child: Row(
                      children: [
                        const Expanded(child: Text('https://www.gio.money?referance=exkpeter', style: TextStyle(fontSize: 13))),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          child: const Text('Copy', style: TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                  // Latest Credits Table
                  const Text('Latest Credits', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  isMobile
                      ? Column(
                          children: _mobileTable([
                            ['#D6VKETC3UTZ', 'BG74TRHU0405012479097V', '1,000.00 EUR', '27 Jul, 2025 01:36 AM'],
                            ['#NT8LSG3SPUJ', 'BG74TRHU0405012479097V', '12,500.00 EUR', '25 Jul, 2025 08:19 PM'],
                            ['#P4SNLG81NM1', 'BG74TRHU0405012479097V', '2,400.00 EUR', '21 Jul, 2025 09:11 PM'],
                            ['#QLFVZ097SNU', 'BG74TRHU0405012479097V', '5,050.00 EUR', '16 Jul, 2025 11:14 PM'],
                            ['#34E9SJ0HJ2D', 'BG74TRHU0405012479097V', '3,655.00 EUR', '16 Jul, 2025 11:13 PM'],
                          ]),
                        )
                      : _buildTable([
                          ['#D6VKETC3UTZ', 'BG74TRHU0405012479097V', '1,000.00 EUR', '27 Jul, 2025 01:36 AM'],
                          ['#NT8LSG3SPUJ', 'BG74TRHU0405012479097V', '12,500.00 EUR', '25 Jul, 2025 08:19 PM'],
                          ['#P4SNLG81NM1', 'BG74TRHU0405012479097V', '2,400.00 EUR', '21 Jul, 2025 09:11 PM'],
                          ['#QLFVZ097SNU', 'BG74TRHU0405012479097V', '5,050.00 EUR', '16 Jul, 2025 11:14 PM'],
                          ['#34E9SJ0HJ2D', 'BG74TRHU0405012479097V', '3,655.00 EUR', '16 Jul, 2025 11:13 PM'],
                        ]),
                  const SizedBox(height: 16),
                  // Latest Debits Table
                  const Text('Latest Debits', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  isMobile
                      ? Column(
                          children: _mobileTable([
                            ['#D6VKETC3UTZ', 'BG74TRHU0405012479097V', '1,000.00 EUR', '26 Jul, 2025 10:41 PM'],
                            ['#LSW5H8FX0DC', 'BG74TRHU0405012479097V', '99,999.00 EUR', '16 Jul, 2025 02:02 PM'],
                            ['#34E9SJ0HJ2D', 'BG74TRHU0405012479097V', '3,655.00 EUR', '16 Jul, 2025 05:49 PM'],
                            ['#QLFVZ097SNU', 'BG74TRHU0405012479097V', '5,050.00 EUR', '16 Jul, 2025 05:44 PM'],
                            ['#SD1BW4LHT644', 'BG74TRHU0405012479097V', '3,000,000.00 EUR', '30 Jun, 2025 01:33 PM'],
                          ]),
                        )
                      : _buildTable([
                          ['#D6VKETC3UTZ', 'BG74TRHU0405012479097V', '1,000.00 EUR', '26 Jul, 2025 10:41 PM'],
                          ['#LSW5H8FX0DC', 'BG74TRHU0405012479097V', '99,999.00 EUR', '16 Jul, 2025 02:02 PM'],
                          ['#34E9SJ0HJ2D', 'BG74TRHU0405012479097V', '3,655.00 EUR', '16 Jul, 2025 05:49 PM'],
                          ['#QLFVZ097SNU', 'BG74TRHU0405012479097V', '5,050.00 EUR', '16 Jul, 2025 05:44 PM'],
                          ['#SD1BW4LHT644', 'BG74TRHU0405012479097V', '3,000,000.00 EUR', '30 Jun, 2025 01:33 PM'],
                        ]),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable(List<List<String>> rows) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF22335C),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(const Color(0xFF22335C)),
          dataRowColor: MaterialStateProperty.all(const Color(0xFF22335C)),
          columnSpacing: 16,
          columns: const [
            DataColumn(label: Text('Trx', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Account No.', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Amount', style: TextStyle(color: Colors.white))),
            DataColumn(label: Text('Time', style: TextStyle(color: Colors.white))),
          ],
          rows: rows
              .map(
                (row) => DataRow(
                  cells: row.map((cell) => DataCell(Text(cell, style: const TextStyle(color: Colors.white70)))).toList(),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static List<Widget> _mobileTable(List<List<String>> rows) {
    return rows
        .map(
          (row) => Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            color: const Color(0xFF22335C),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _mobileRow('Trx', row[0]),
                  _mobileRow('Account No.', row[1]),
                  _mobileRow('Amount', row[2]),
                  _mobileRow('Time', row[3]),
                ],
              ),
            ),
          ),
        )
        .toList();
  }

  static Widget _mobileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white70),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}