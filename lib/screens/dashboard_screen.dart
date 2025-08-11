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
  String _referralLink = '';

  // Latest transactions
  bool _isLoadingTx = true;
  String? _txError;
  List<Map<String, dynamic>> _latestCredits = [];
  List<Map<String, dynamic>> _latestDebits = [];

  @override
  void initState() {
    super.initState();
    _fetchBalance();
    _prefillAccountNumber();
    _fetchTransactions();
  }

  Future<void> _fetchBalance() async {
    setState(() {
      _isLoadingBalance = true;
      _balanceError = null;
    });

    try {
      // Prefer dashboard endpoint for balance; fallback to balance endpoint
      var result = await ApiService.getDashboard();
      if (!(result['success'] == true)) {
        result = await ApiService.getBalance();
      }
      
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

  Future<void> _prefillAccountNumber() async {
    try {
      final info = await ApiService.getUserInfo();
      if (info['success'] == true) {
        final data = info['data'] ?? {};
        final user = data['user'] ?? data; // handle both shapes
        final acc = user['account_number'] ?? user['accountNumber'];
        final ref = data['referral_link'];
        if (acc != null && mounted) {
          setState(() {
            _accountNumber = acc.toString();
          });
        }
        if (ref != null && mounted) {
          setState(() {
            _referralLink = ref.toString();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _fetchTransactions() async {
    setState(() {
      _isLoadingTx = true;
      _txError = null;
      _latestCredits.clear();
      _latestDebits.clear();
    });
    try {
      final res = await ApiService.getTransactions();
      if (res['success'] == true) {
        final List list = (res['transactions'] ?? []) as List;
        // Split by trx_type: '+' for credit, '-' for debit
        final credits = list.where((t) => (t['trx_type']?.toString() ?? '+') == '+').take(5).toList();
        final debits = list.where((t) => (t['trx_type']?.toString() ?? '-') == '-').take(5).toList();
        setState(() {
          _latestCredits = credits.cast<Map<String, dynamic>>();
          _latestDebits = debits.cast<Map<String, dynamic>>();
          _isLoadingTx = false;
        });
      } else {
        setState(() {
          _txError = res['message'] ?? 'Failed to fetch transactions';
          _isLoadingTx = false;
        });
      }
    } catch (e) {
      setState(() {
        _txError = 'An error occurred while fetching transactions';
        _isLoadingTx = false;
      });
    }
  }

  String _formatDateTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month-1]}, ${dt.year} ${h}:${m} $ampm';
  }

  String _formatAmountStr(dynamic amount, String? currency) {
    double v;
    if (amount is num) {
      v = amount.toDouble();
    } else {
      v = double.tryParse(amount.toString()) ?? 0.0;
    }
    return '${_formatBalance(v)} ${currency ?? 'EUR'}';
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
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Create New Account'),
                                content: const Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.account_balance, size: 50, color: Color(0xFF00A3F5)),
                                    SizedBox(height: 15),
                                    Text('Additional account creation feature will be available soon.'),
                                    Text('For now, you can manage your current account through Profile Settings.'),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Close'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      Navigator.pushNamed(context, '/profile-settings');
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00A3F5)),
                                    child: const Text('Go to Profile', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            );
                          },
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
                  // Referral Link (from user-info)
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
                        Expanded(child: Text(_referralLink.isEmpty ? 'https://www.gio.money' : _referralLink, style: const TextStyle(fontSize: 13))),
                        ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Referral link copied to clipboard!'),
                                backgroundColor: Colors.blue,
                              ),
                            );
                          },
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
                  if (_isLoadingTx)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    )
                  else if (_txError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        const Icon(Icons.error_outline, color: Colors.orange, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_txError!, style: const TextStyle(color: Colors.orange))),
                        IconButton(onPressed: _fetchTransactions, icon: const Icon(Icons.refresh))
                      ]),
                    )
                  else
                    (isMobile
                        ? Column(children: _mobileTable(_latestCredits.map((t) => [
                              '#${t['trx']}'.toString(),
                              (t['account_number'] ?? _accountNumber).toString(),
                              _formatAmountStr(t['amount'], t['account_currency'] ?? 'EUR').toString(),
                              _formatDateTime(t['created_at'] ?? '').toString(),
                            ]).map((e) => e.cast<String>()).toList()))
                        : _buildTable(_latestCredits.map((t) => [
                              '#${t['trx']}'.toString(),
                              (t['account_number'] ?? _accountNumber).toString(),
                              _formatAmountStr(t['amount'], t['account_currency'] ?? 'EUR').toString(),
                              _formatDateTime(t['created_at'] ?? '').toString(),
                            ]).map((e) => e.cast<String>()).toList())),
                  const SizedBox(height: 16),
                  // Latest Debits Table
                  const Text('Latest Debits', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  if (_isLoadingTx)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    )
                  else if (_txError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        const Icon(Icons.error_outline, color: Colors.orange, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_txError!, style: const TextStyle(color: Colors.orange))),
                        IconButton(onPressed: _fetchTransactions, icon: const Icon(Icons.refresh))
                      ]),
                    )
                  else
                    (isMobile
                        ? Column(children: _mobileTable(_latestDebits.map((t) => [
                              '#${t['trx']}'.toString(),
                              (t['account_number'] ?? _accountNumber).toString(),
                              _formatAmountStr(t['amount'], t['account_currency'] ?? 'EUR').toString(),
                              _formatDateTime(t['created_at'] ?? '').toString(),
                            ]).map((e) => e.cast<String>()).toList()))
                        : _buildTable(_latestDebits.map((t) => [
                              '#${t['trx']}'.toString(),
                              (t['account_number'] ?? _accountNumber).toString(),
                              _formatAmountStr(t['amount'], t['account_currency'] ?? 'EUR').toString(),
                              _formatDateTime(t['created_at'] ?? '').toString(),
                            ]).map((e) => e.cast<String>()).toList())),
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