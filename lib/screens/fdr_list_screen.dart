import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/fdr_models.dart';
import 'fdr_details_screen.dart';

class FdrListScreen extends StatefulWidget {
  FdrListScreen({super.key});

  @override
  State<FdrListScreen> createState() => _FdrListScreenState();
}

class _FdrListScreenState extends State<FdrListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<FdrInvestment> _fdrInvestments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFdrList();
  }

  Future<void> _loadFdrList() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getFdrList();
      if (response['success']) {
        final List<dynamic> investmentsData = response['investments'] ?? [];
        setState(() {
          _fdrInvestments = investmentsData.map((investment) => FdrInvestment.fromJson(investment)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load FDR list';
          _isLoading = false;
          // Fallback to sample data if API fails
          _fdrInvestments = _getFallbackData();
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error occurred';
        _isLoading = false;
        // Fallback to sample data if API fails
        _fdrInvestments = _getFallbackData();
      });
    }
  }

  List<FdrInvestment> _getFallbackData() {
    return [
      FdrInvestment(
        id: '1',
        fdrNo: '#SD1BWMJHT944',
        accountNo: 'BG74TRUD40050124790Q7',
        planName: 'Brutal plan',
        rate: 10.0,
        amount: 3000000.00,
        installmentAmount: 300000.00,
        installmentPeriod: '60 Days',
        nextInstallment: DateTime(2025, 9, 14),
        lockInPeriod: DateTime(2026, 6, 30),
        status: 'running',
        openedAt: DateTime(2025, 6, 30, 23, 59),
      ),
    ];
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
            const HeaderImageTitle(title: 'My FDR List'),
            // Tab bar for FDR Plans / My FDR List
            Container(
              color: const Color(0xFF22335C),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/fdr_plan');
                      },
                      child: const Text(
                        'FDR Plans',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'My FDR List',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Filter/search bar (column for mobile)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'FDR No.',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.lightBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  elevation: 0,
                                ),
                                child: const Icon(Icons.search),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Start Date - End Date',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.lightBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  elevation: 0,
                                ),
                                child: const Icon(Icons.search),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'all', child: Text('All Accounts')),
                          ],
                          onChanged: (value) {},
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'FDR No.',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.lightBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  elevation: 0,
                                ),
                                child: const Icon(Icons.search),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Start Date - End Date',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.lightBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  elevation: 0,
                                ),
                                child: const Icon(Icons.search),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'all', child: Text('All Accounts')),
                                ],
                                onChanged: (value) {},
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : _errorMessage != null
                      ? Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16.0),
                              margin: const EdgeInsets.only(bottom: 16.0),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.orange.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.warning, color: Colors.orange.shade700),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'API Error: $_errorMessage\nShowing sample data.',
                                      style: TextStyle(color: Colors.orange.shade700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ..._buildFdrList(isMobile),
                          ],
                        )
                      : _fdrInvestments.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    Icon(Icons.account_balance_wallet_outlined, size: 64, color: Colors.grey),
                                    SizedBox(height: 16),
                                    Text(
                                      'No FDR investments found',
                                      style: TextStyle(fontSize: 16, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Column(children: _buildFdrList(isMobile)),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFdrList(bool isMobile) {
    return _fdrInvestments.map((investment) {
      if (isMobile) {
        return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                _fdrRow('Account No.', investment.accountNo),
                _fdrRow('FDR No.', investment.fdrNo),
                _fdrRow('Plan', investment.planName),
                _fdrRow('Rate', '${investment.rate.toStringAsFixed(1)}%'),
                _fdrRow('Amount', '${investment.amount.toStringAsFixed(2)} EUR', bold: true),
                _fdrRow('Installment', '${investment.installmentAmount.toStringAsFixed(2)} EUR /${investment.installmentPeriod}'),
                if (investment.nextInstallment != null)
                  _fdrRow('Next Installment', _formatDate(investment.nextInstallment!)),
                if (investment.lockInPeriod != null)
                  _fdrRow('Lock In Period', _formatDate(investment.lockInPeriod!)),
                            Row(
                              children: [
                                const Text('Status: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                Chip(
                      label: Text(
                        investment.statusText,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      backgroundColor: _getStatusColor(investment.status),
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                ),
                              ],
                            ),
                if (investment.openedAt != null)
                  _fdrRow('Opened At', _formatDateTime(investment.openedAt!)),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                icon: const Icon(Icons.more_vert),
                    onPressed: () => _showFdrActions(investment),
                              ),
                            ),
                          ],
                        ),
                      ),
        );
      } else {
        // Desktop table view - would need to be implemented
        return Container(); // Placeholder for now
      }
    }).toList();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')} ${_getMonthName(date.month)}, ${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'PM' : 'AM'}';
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'running':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'closed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showFdrActions(FdrInvestment investment) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility),
              title: const Text('View Details'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => FdrDetailsScreen(investment: investment),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('View Installments'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => FdrInstallmentsScreen(investment: investment),
                  ),
                );
              },
            ),
            if (investment.isRunning)
              ListTile(
                leading: const Icon(Icons.close, color: Colors.red),
                title: const Text('Close FDR', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showCloseFdrDialog(investment);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showCloseFdrDialog(FdrInvestment investment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close FDR'),
        content: Text('Are you sure you want to close FDR ${investment.fdrNo}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('FDR close request submitted'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Close FDR', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _fdrRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}