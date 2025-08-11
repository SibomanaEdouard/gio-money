import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/withdraw_models.dart';
import 'withdraw_new_screen.dart';
import 'withdraw_details_screen.dart';
import 'dart:async';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  
  // State variables
  bool _isLoading = false;
  List<WithdrawHistory> _withdrawHistory = [];
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadWithdrawHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWithdrawHistory() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getWithdrawHistory();
      if (result['success'] && result['withdraws'] != null) {
        setState(() {
          _withdrawHistory = (result['withdraws'] as List)
              .map((json) => WithdrawHistory.fromJson(json))
              .toList();
        });
      } else {
        // Don't show error for empty history, just keep empty list
        if (result['message']?.toLowerCase().contains('not found') != true) {
          _showErrorSnackBar(result['message'] ?? 'Failed to load withdraw history');
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error loading withdraw history: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToNewWithdraw() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const WithdrawNewScreen(),
      ),
    );
    
    // Refresh history if withdrawal was successful
    if (result == true) {
      _loadWithdrawHistory();
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showWithdrawDetails(WithdrawHistory withdraw) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WithdrawDetailsScreen(withdraw: withdraw),
      ),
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
            icon: const Icon(Icons.menu),
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
          ),
        ],
      ),
      endDrawer: const MainDrawer(),
      body: Column(
          children: [
            const HeaderImageTitle(title: 'Withdrawal History'),
          // Tab Bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF14233D),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.lightBlue,
              tabs: const [
                Tab(text: 'Withdraw History'),
                Tab(text: 'New Withdrawal'),
              ],
            ),
          ),
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildWithdrawHistory(isMobile),
                _buildNewWithdrawTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawHistory(bool isMobile) {
    return Column(
      children: [
        // Search and Withdraw Button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                      onPressed: _navigateToNewWithdraw,
                          icon: const Icon(Icons.add),
                          label: const Text('Withdraw Money'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                      controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'TRX No./Account No.',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search, color: Colors.lightBlue),
                          onPressed: () => _loadWithdrawHistory(),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        ElevatedButton.icon(
                      onPressed: _navigateToNewWithdraw,
                          icon: const Icon(Icons.add),
                          label: const Text('Withdraw Money'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 250,
                          child: TextField(
                        controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'TRX No./Account No.',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.search, color: Colors.lightBlue),
                            onPressed: () => _loadWithdrawHistory(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
        
        // History List
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _withdrawHistory.isEmpty
                  ? const Center(
                      child: Text(
                        'No withdrawal history found',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : isMobile
                      ? _buildMobileHistoryList()
                      : _buildDesktopHistoryTable(),
        ),
      ],
    );
  }

  Widget _buildNewWithdrawTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'Create New Withdrawal',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Click the button below to start a new withdrawal',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _navigateToNewWithdraw,
            icon: const Icon(Icons.add),
            label: const Text('New Withdrawal'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileHistoryList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _withdrawHistory.length,
      itemBuilder: (context, index) {
        final withdraw = _withdrawHistory[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
            padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                    Text(
                      'TRX: ${withdraw.trxId}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: withdraw.statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        withdraw.statusText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                Text('Account: ${withdraw.accountNumber}'),
                Text('Amount: ${withdraw.amount.toStringAsFixed(2)} EUR'),
                Text('Charge: ${withdraw.charge.toStringAsFixed(2)} EUR'),
                Text('After Charge: ${withdraw.afterCharge.toStringAsFixed(2)} EUR'),
                Text('Method: ${withdraw.method}'),
                Text('Date: ${withdraw.initiatedAt}'),
                const SizedBox(height: 12),
                                      Align(
                                        alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => _showWithdrawDetails(withdraw),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.blue),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    ),
                    child: const Text('Details', style: TextStyle(color: Colors.blue, fontSize: 12)),
                  ),
                                      ),
                                    ],
                                  ),
                                ),
        );
      },
    );
  }

  Widget _buildDesktopHistoryTable() {
    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(const Color(0xFF22335C)),
                        dataRowColor: MaterialStateProperty.all(Colors.white),
                        columns: const [
                          DataColumn(label: Text('Account No.', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('TRX No.', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Amount', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Charge', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('After Charge', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Initiated At', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Method', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Status', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Action', style: TextStyle(color: Colors.white))),
                        ],
        rows: _withdrawHistory.map((withdraw) {
          return DataRow(
                                cells: [
              DataCell(Text(withdraw.accountNumber)),
              DataCell(Text(withdraw.trxId)),
              DataCell(Text('${withdraw.amount.toStringAsFixed(2)} EUR')),
              DataCell(Text('${withdraw.charge.toStringAsFixed(2)} EUR')),
              DataCell(Text('${withdraw.afterCharge.toStringAsFixed(2)} EUR')),
              DataCell(Text(withdraw.initiatedAt)),
              DataCell(Text(withdraw.method, style: const TextStyle(color: Colors.blue))),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: withdraw.statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
            child: Text(
                    withdraw.statusText,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
              DataCell(
                OutlinedButton(
                  onPressed: () => _showWithdrawDetails(withdraw),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.blue),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      ),
      child: const Text('Details', style: TextStyle(color: Colors.blue, fontSize: 12)),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}