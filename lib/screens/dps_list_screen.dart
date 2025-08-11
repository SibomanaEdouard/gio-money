import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/dps_models.dart';

class DpsListScreen extends StatefulWidget {
  DpsListScreen({super.key});

  @override
  State<DpsListScreen> createState() => _DpsListScreenState();
}

class _DpsListScreenState extends State<DpsListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<DpsInvestment> _investments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDpsInvestments();
  }

  Future<void> _loadDpsInvestments() async {
    try {
      final response = await ApiService.getDpsList();
      if (response['success']) {
        final investmentsList = response['investments'] as List;
        setState(() {
          _investments = investmentsList.map((json) => DpsInvestment.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load DPS investments';
          _isLoading = false;
          // Keep empty list for no data
          _investments = [];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error occurred';
        _isLoading = false;
        // Keep empty list for no data
        _investments = [];
      });
    }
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
            const HeaderImageTitle(title: 'My DPS List'),
            Container(
              color: const Color(0xFF22335C),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('DPS Plans', style: TextStyle(color: Colors.white70)),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('My DPS List', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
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
                                  hintText: 'DPS No.',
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
                                  hintText: 'DPS No.',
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.all(8),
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
                                      _errorMessage!,
                                      style: TextStyle(color: Colors.orange.shade700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _buildContent(isMobile),
                          ],
                        )
                      : _buildContent(isMobile),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(bool isMobile) {
    if (_investments.isEmpty) {
      return isMobile
                  ? Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Center(
                          child: Text(
                    'No DPS investments found',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(const Color(0xFF22335C)),
                        dataRowColor: MaterialStateProperty.all(Colors.white),
                        columns: const [
                          DataColumn(label: Text('Account No.', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('DPS No.', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Rate', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Per Installment', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Total', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Given', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Next Installment', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('DPS Amount', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Maturity Amount', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Status', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Action', style: TextStyle(color: Colors.white))),
                        ],
                        rows: const [
                          DataRow(
                            cells: [
                      DataCell(Text('No data found', style: TextStyle(color: Colors.black54))),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                            ],
                          ),
                        ],
                      ),
            );
    }

    return isMobile ? _buildMobileList() : _buildDesktopTable();
  }

  Widget _buildMobileList() {
    return Column(
      children: _investments.map((investment) => _buildMobileCard(investment)).toList(),
    );
  }

  Widget _buildMobileCard(DpsInvestment investment) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'DPS #${investment.dpsNo}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Chip(
                  label: Text(
                    investment.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(investment.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Account No.', investment.accountNo),
            _buildInfoRow('Plan Name', investment.planName),
            _buildInfoRow('Rate', investment.rateText),
            _buildInfoRow('Per Installment', investment.perInstallmentText),
            _buildInfoRow('Total Installments', '${investment.totalInstallments}'),
            _buildInfoRow('Given Installments', '${investment.givenInstallments}'),
            _buildInfoRow('Next Installment', investment.nextInstallmentText),
            _buildInfoRow('DPS Amount', investment.dpsAmountText),
            _buildInfoRow('Maturity Amount', investment.maturityAmountText),
            _buildInfoRow('Opened At', investment.openedAtText),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showActionMenu(investment),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22335C),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Actions'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(const Color(0xFF22335C)),
        dataRowColor: MaterialStateProperty.all(Colors.white),
        columns: const [
          DataColumn(label: Text('Account No.', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('DPS No.', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Rate', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Per Installment', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Total', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Given', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Next Installment', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('DPS Amount', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Maturity Amount', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Status', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Action', style: TextStyle(color: Colors.white))),
        ],
        rows: _investments.map((investment) {
          return DataRow(
            cells: [
              DataCell(Text(investment.accountNo)),
              DataCell(Text(investment.dpsNo)),
              DataCell(Text(investment.rateText)),
              DataCell(Text(investment.perInstallmentText)),
              DataCell(Text('${investment.totalInstallments}')),
              DataCell(Text('${investment.givenInstallments}')),
              DataCell(Text(investment.nextInstallmentText)),
              DataCell(Text(investment.dpsAmountText)),
              DataCell(Text(investment.maturityAmountText)),
              DataCell(
                Chip(
                  label: Text(
                    investment.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(investment.status),
                ),
              ),
              DataCell(
                ElevatedButton(
                  onPressed: () => _showActionMenu(investment),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22335C),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Actions'),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'matured':
        return Colors.blue;
      case 'closed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showActionMenu(DpsInvestment investment) {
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
                _viewDetails(investment);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('View Installments'),
              onTap: () {
                Navigator.pop(context);
                _viewInstallments(investment);
              },
            ),
            if (investment.status.toLowerCase() == 'active')
              ListTile(
                leading: const Icon(Icons.money_off),
                title: const Text('Withdraw DPS'),
                onTap: () {
                  Navigator.pop(context);
                  _withdrawDps(investment);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _viewDetails(DpsInvestment investment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('DPS Details - ${investment.dpsNo}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailItem('Account No.', investment.accountNo),
              _buildDetailItem('Plan Name', investment.planName),
              _buildDetailItem('Interest Rate', investment.rateText),
              _buildDetailItem('Per Installment', investment.perInstallmentText),
              _buildDetailItem('Total Installments', '${investment.totalInstallments}'),
              _buildDetailItem('Given Installments', '${investment.givenInstallments}'),
              _buildDetailItem('Next Installment', investment.nextInstallmentText),
              _buildDetailItem('DPS Amount', investment.dpsAmountText),
              _buildDetailItem('Maturity Amount', investment.maturityAmountText),
              _buildDetailItem('Status', investment.status),
              _buildDetailItem('Opened At', investment.openedAtText),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _viewInstallments(DpsInvestment investment) {
    // TODO: Navigate to installments screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Installments view will be implemented'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _withdrawDps(DpsInvestment investment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Withdraw DPS - ${investment.dpsNo}'),
        content: const Text('Are you sure you want to withdraw this DPS? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processWithdraw(investment);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Withdraw', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _processWithdraw(DpsInvestment investment) {
    // TODO: Implement withdraw API call
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('DPS withdrawal will be implemented'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}