import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/deposit_models.dart';
import 'payment_preview_screen.dart';
import 'dart:async';


class DepositScreen extends StatefulWidget {
  const DepositScreen({super.key});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  
  // State variables
  bool _isLoading = false;
  List<PaymentMethod> _paymentMethods = [];
  List<DepositHistory> _depositHistory = [];
  PaymentMethod? _selectedMethod;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _selectedCurrency = 'EUR';
  String? _selectedAccount = 'all';
  
  // Calculation variables
  double _processingCharge = 0.0;
  double _totalAmount = 0.0;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    
    await Future.wait([
      _loadPaymentMethods(),
      _loadDepositHistory(),
    ]);
    
    setState(() => _isLoading = false);
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final result = await ApiService.getDepositMethods();
      if (result['success'] && result['methods'] != null) {
        setState(() {
          _paymentMethods = (result['methods'] as List)
              .map((json) => PaymentMethod.fromJson(json))
              .toList();
        });
      } else {
        _showErrorSnackBar(result['message'] ?? 'Failed to load payment methods');
        // Fallback to hardcoded methods if API fails
        _loadFallbackMethods();
      }
    } catch (e) {
      _showErrorSnackBar('Error loading payment methods: $e');
      // Fallback to hardcoded methods if API fails
      _loadFallbackMethods();
    }
  }

  void _loadFallbackMethods() {
    setState(() {
      _paymentMethods = [
        PaymentMethod(
          id: 5,
          name: 'Euro',
          currency: 'EUR',
          symbol: '€',
          methodCode: 114,
          gatewayAlias: 'StripeV3',
          minAmount: 1000.0,
          maxAmount: 25000.0,
          fixedCharge: 1.0,
          percentCharge: 1.0,
          rate: 1.04,
          image: '663a39afb519f1715091887.png',
          isCrypto: false,
          supportedCurrencies: {
            'USD': 'USD',
            'EUR': 'EUR',
            'GBP': 'GBP',
          },
        ),
        PaymentMethod(
          id: 11,
          name: 'BTC',
          currency: 'BTC',
          symbol: '₿',
          methodCode: 503,
          gatewayAlias: 'Coinpayments',
          minAmount: 1000.0,
          maxAmount: 500000.0,
          fixedCharge: 1.0,
          percentCharge: 1.0,
          rate: 1.0,
          image: '663a36a8d8e1d1715091112.png',
          isCrypto: true,
          supportedCurrencies: {
            'BTC': 'Bitcoin',
            'ETH': 'Ethereum',
            'LTC': 'Litecoin',
          },
        ),
      ];
    });
  }

  Future<void> _loadDepositHistory() async {
    try {
      final result = await ApiService.getDepositHistory();
      if (result['success'] && result['deposits'] != null) {
        setState(() {
          _depositHistory = (result['deposits'] as List)
              .map((json) => DepositHistory.fromJson(json))
              .toList();
        });
      } else {
        // Don't show error for empty history, just keep empty list
        if (result['message']?.toLowerCase().contains('not found') != true) {
          _showErrorSnackBar(result['message'] ?? 'Failed to load deposit history');
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error loading deposit history: $e');
    }
  }

  void _calculateCharges() {
    if (_selectedMethod == null || _amountController.text.isEmpty) {
      setState(() {
        _processingCharge = 0.0;
        _totalAmount = 0.0;
      });
      return;
    }

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final fixedCharge = _selectedMethod!.fixedCharge;
    final percentCharge = _selectedMethod!.percentCharge;
    
    _processingCharge = fixedCharge + (amount * percentCharge / 100);
    _totalAmount = amount + _processingCharge;
    
    setState(() {});
  }

  Future<void> _processDeposit() async {
    if (_selectedMethod == null) {
      _showErrorSnackBar('Please select a payment method');
      return;
    }
    
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showErrorSnackBar('Please enter a valid amount');
      return;
    }
    
    if (amount < _selectedMethod!.minAmount || amount > _selectedMethod!.maxAmount) {
      _showErrorSnackBar('Amount must be between ${_selectedMethod!.minAmount} and ${_selectedMethod!.maxAmount}');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.createDeposit(
        amount: amount,
        methodCode: _selectedMethod!.methodCode.toString(),
        currency: _selectedCurrency,
      );

      if (result['success']) {
        _showSuccessSnackBar('Deposit request created successfully');
        
        // Handle different payment methods
        if (_selectedMethod!.isCrypto || _selectedMethod!.gatewayAlias.toLowerCase().contains('coinpayments')) {
          // For crypto payments, show payment preview with QR code
          _navigateToPaymentPreview(result);
        } else if (_selectedMethod!.gatewayAlias.toLowerCase().contains('stripe')) {
          // For Stripe, handle the payment URL or show error
          if (result['payment_url'] != null) {
            _showPaymentUrlDialog(result['payment_url']);
          } else {
            _showErrorSnackBar('Payment URL not provided for Stripe payment');
          }
        }
        
        // Refresh deposit history
        await _loadDepositHistory();
        
        // Clear form
        _amountController.clear();
        _selectedMethod = null;
        _calculateCharges();
      } else {
        _showErrorSnackBar(result['message'] ?? 'Failed to create deposit');
      }
    } catch (e) {
      _showErrorSnackBar('Error creating deposit: $e');
    } finally {
      setState(() => _isLoading = false);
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

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _navigateToPaymentPreview(Map<String, dynamic> depositResult) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PaymentPreviewScreen(
          depositData: depositResult,
          paymentMethod: _selectedMethod!,
          amount: double.tryParse(_amountController.text) ?? 0.0,
        ),
      ),
    );
  }

  void _showPaymentUrlDialog(String paymentUrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Payment URL'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Please complete your payment using the following URL:'),
              const SizedBox(height: 12),
              SelectableText(
                paymentUrl,
                style: const TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                // Copy to clipboard
                Clipboard.setData(ClipboardData(text: paymentUrl));
                Navigator.of(context).pop();
                _showSuccessSnackBar('Payment URL copied to clipboard');
              },
              child: const Text('Copy URL'),
            ),
          ],
        );
      },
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
          const HeaderImageTitle(title: 'Deposit Money'),
          // Tab Bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF14233D),
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.lightBlue,
              tabs: const [
                Tab(text: 'New Deposit'),
                Tab(text: 'Deposit History'),
              ],
            ),
          ),
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDepositForm(isMobile),
                _buildDepositHistory(isMobile),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDepositForm(bool isMobile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Payment Methods Section
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Payment Method',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14233D),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_paymentMethods.isEmpty)
                    const Center(
                      child: Text(
                        'No payment methods available',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    _buildPaymentMethodsList(isMobile),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Amount and Account Section
          if (_selectedMethod != null) ...[
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Account Selection
                    const Text(
                      'Account',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedAccount,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('BG51INTF40012054249SXX2509203163G3'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedAccount = value);
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Amount Input
                    const Text(
                      'Amount',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                      ],
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        suffixText: _selectedCurrency,
                      ),
                      onChanged: (value) => _calculateCharges(),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      'Limit: ${_selectedMethod!.minAmount.toStringAsFixed(2)} ${_selectedMethod!.currency} - ${_selectedMethod!.maxAmount.toStringAsFixed(2)} ${_selectedMethod!.currency}',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Charges Summary
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Processing Charge',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          '${_processingCharge.toStringAsFixed(2)} $_selectedCurrency',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_totalAmount.toStringAsFixed(2)} $_selectedCurrency',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Confirm Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _processDeposit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightBlue,
                            foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Confirm Deposit',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsList(bool isMobile) {
    return Column(
      children: _paymentMethods.map((method) {
        final isSelected = _selectedMethod?.id == method.id;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedMethod = method;
                _selectedCurrency = method.currency;
                _calculateCharges();
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? Colors.lightBlue : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(8),
                color: isSelected ? Colors.lightBlue.shade50 : Colors.white,
              ),
              child: Row(
                children: [
                  Radio<int>(
                    value: method.id,
                    groupValue: _selectedMethod?.id,
                    onChanged: (value) {
                      setState(() {
                        _selectedMethod = method;
                        _selectedCurrency = method.currency;
                        _calculateCharges();
                      });
                    },
                    activeColor: Colors.lightBlue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              method.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.lightBlue : Colors.black,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              method.symbol,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Min: ${method.minAmount.toStringAsFixed(2)} ${method.currency} | Max: ${method.maxAmount.toStringAsFixed(2)} ${method.currency}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (method.fixedCharge > 0 || method.percentCharge > 0)
                          Text(
                            'Charge: ${method.fixedCharge.toStringAsFixed(2)} + ${method.percentCharge.toStringAsFixed(2)}%',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        Text(
                          'Gateway: ${method.gatewayAlias}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Payment method logo
                  Container(
                    width: 60,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: method.gatewayAlias.toLowerCase().contains('stripe')
                        ? Image.asset(
                            'assets/images/stripe_logo.png',
                            width: 60,
                            height: 40,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.payment, color: Colors.grey),
                          )
                        : method.gatewayAlias.toLowerCase().contains('coinpayments') || method.isCrypto
                            ? Image.asset(
                                'assets/images/coinpayments_logo.png',
                                width: 60,
                                height: 40,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                      method.currency == 'BTC' ? Icons.currency_bitcoin : Icons.monetization_on,
                                      color: Colors.grey,
                                    ),
                              )
                            : const Icon(Icons.payment, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDepositHistory(bool isMobile) {
    return Column(
      children: [
        // Search and Filter Controls
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: isMobile
              ? Column(
                  children: [
                        DropdownButtonFormField<String>(
                      value: _selectedAccount,
                          decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 0,
                        ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'all', child: Text('All Accounts')),
                          ],
                      onChanged: (value) {
                        setState(() => _selectedAccount = value);
                      },
                        ),
                        const SizedBox(height: 12),
                        TextField(
                      controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'TRX No.',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 0,
                        ),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search, color: Colors.lightBlue),
                          onPressed: () => _loadDepositHistory(),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String>(
                        value: _selectedAccount,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 0,
                          ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('All Accounts')),
                            ],
                        onChanged: (value) {
                          setState(() => _selectedAccount = value);
                        },
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 200,
                          child: TextField(
                        controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'TRX No.',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 0,
                          ),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.search, color: Colors.lightBlue),
                            onPressed: () => _loadDepositHistory(),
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
              : _depositHistory.isEmpty
                  ? const Center(
                      child: Text(
                        'No deposit history found',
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

  Widget _buildMobileHistoryList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _depositHistory.length,
      itemBuilder: (context, index) {
        final deposit = _depositHistory[index];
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
                      'TRX: ${deposit.trxId}',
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
                        color: deposit.statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                          child: Text(
                        deposit.statusText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Amount: ${deposit.amount.toStringAsFixed(2)} EUR'),
                Text('Charge: ${deposit.charge.toStringAsFixed(2)} EUR'),
                Text('After Charge: ${deposit.afterCharge.toStringAsFixed(2)} EUR'),
                Text('Method: ${deposit.method}'),
                Text('Date: ${deposit.initiatedAt}'),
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
                        ],
        rows: _depositHistory.map((deposit) {
          return DataRow(
                            cells: [
              DataCell(Text(deposit.accountNumber)),
              DataCell(Text(deposit.trxId)),
              DataCell(Text('${deposit.amount.toStringAsFixed(2)} EUR')),
              DataCell(Text('${deposit.charge.toStringAsFixed(2)} EUR')),
              DataCell(Text('${deposit.afterCharge.toStringAsFixed(2)} EUR')),
              DataCell(Text(deposit.initiatedAt)),
              DataCell(Text(deposit.method)),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: deposit.statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    deposit.statusText,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
            ),
          ],
          );
        }).toList(),
      ),
    );
  }
}