import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/loan_models.dart';

class LoanListScreen extends StatefulWidget {
  LoanListScreen({super.key});

  @override
  State<LoanListScreen> createState() => _LoanListScreenState();
}

class _LoanListScreenState extends State<LoanListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<LoanApplication> _applications = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLoanApplications();
  }

  Future<void> _loadLoanApplications() async {
    try {
      final response = await ApiService.getLoanList();
      if (response['success']) {
        final applicationsList = response['applications'] as List;
        setState(() {
          _applications = applicationsList.map((json) => LoanApplication.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load loan applications';
          _isLoading = false;
          // Keep empty list for no data
          _applications = [];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error occurred';
        _isLoading = false;
        // Keep empty list for no data
        _applications = [];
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
            const HeaderImageTitle(title: 'My Loan List'),
            Container(
              color: const Color(0xFF22335C),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('Loan Plans', style: TextStyle(color: Colors.white70)),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('My Loan List', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                                  hintText: 'Loan No.',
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
                                  hintText: 'Loan No.',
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
    if (_applications.isEmpty) {
      return isMobile
                  ? Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Center(
                          child: Text(
                    'No loan applications found',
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
                          DataColumn(label: Text('Loan No.', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Rate', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Per Installment', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Total', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Given', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Next Installment', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Loan Amount', style: TextStyle(color: Colors.white))),
                  DataColumn(label: Text('Remaining Amount', style: TextStyle(color: Colors.white))),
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
      children: _applications.map((application) => _buildMobileCard(application)).toList(),
    );
  }

  Widget _buildMobileCard(LoanApplication application) {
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
                  'Loan #${application.loanNo}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Chip(
                  label: Text(
                    application.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(application.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Account No.', application.accountNo),
            _buildInfoRow('Plan Name', application.planName),
            _buildInfoRow('Loan Amount', application.amountText),
            _buildInfoRow('Interest Rate', application.interestRateText),
            _buildInfoRow('Monthly Installment', application.monthlyInstallmentText),
            _buildInfoRow('Total Installments', '${application.totalInstallments}'),
            _buildInfoRow('Given Installments', '${application.givenInstallments}'),
            _buildInfoRow('Next Installment', application.nextInstallmentText),
            _buildInfoRow('Remaining Amount', application.remainingAmountText),
            _buildInfoRow('Applied At', application.appliedAtText),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showActionMenu(application),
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
          DataColumn(label: Text('Loan No.', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Rate', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Per Installment', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Total', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Given', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Next Installment', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Loan Amount', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Remaining Amount', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Status', style: TextStyle(color: Colors.white))),
          DataColumn(label: Text('Action', style: TextStyle(color: Colors.white))),
        ],
        rows: _applications.map((application) {
          return DataRow(
            cells: [
              DataCell(Text(application.accountNo)),
              DataCell(Text(application.loanNo)),
              DataCell(Text(application.interestRateText)),
              DataCell(Text(application.monthlyInstallmentText)),
              DataCell(Text('${application.totalInstallments}')),
              DataCell(Text('${application.givenInstallments}')),
              DataCell(Text(application.nextInstallmentText)),
              DataCell(Text(application.amountText)),
              DataCell(Text(application.remainingAmountText)),
              DataCell(
                Chip(
                  label: Text(
                    application.status,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: _getStatusColor(application.status),
                ),
              ),
              DataCell(
                ElevatedButton(
                  onPressed: () => _showActionMenu(application),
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
      case 'approved':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  void _showActionMenu(LoanApplication application) {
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
                _viewDetails(application);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('View Installments'),
              onTap: () {
                Navigator.pop(context);
                _viewInstallments(application);
              },
            ),
            if (application.status.toLowerCase() == 'active')
              ListTile(
                leading: const Icon(Icons.payment),
                title: const Text('Pay Installment'),
                onTap: () {
                  Navigator.pop(context);
                  _payInstallment(application);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _viewDetails(LoanApplication application) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Loan Details - ${application.loanNo}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailItem('Account No.', application.accountNo),
              _buildDetailItem('Plan Name', application.planName),
              _buildDetailItem('Loan Amount', application.amountText),
              _buildDetailItem('Interest Rate', application.interestRateText),
              _buildDetailItem('Monthly Installment', application.monthlyInstallmentText),
              _buildDetailItem('Total Installments', '${application.totalInstallments}'),
              _buildDetailItem('Given Installments', '${application.givenInstallments}'),
              _buildDetailItem('Next Installment', application.nextInstallmentText),
              _buildDetailItem('Total Amount', application.totalAmountText),
              _buildDetailItem('Remaining Amount', application.remainingAmountText),
              _buildDetailItem('Status', application.status),
              _buildDetailItem('Applied At', application.appliedAtText),
              if (application.approvedAt != null)
                _buildDetailItem('Approved At', application.approvedAtText),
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

  void _viewInstallments(LoanApplication application) {
    // TODO: Navigate to installments screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Installments view will be implemented'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _payInstallment(LoanApplication application) {
    // TODO: Implement payment functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment functionality will be implemented'),
        backgroundColor: Colors.green,
      ),
    );
  }
}