import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/withdraw_models.dart';
import 'withdraw_preview_screen.dart';
import 'dart:async';

class WithdrawNewScreen extends StatefulWidget {
  const WithdrawNewScreen({super.key});

  @override
  State<WithdrawNewScreen> createState() => _WithdrawNewScreenState();
}

class _WithdrawNewScreenState extends State<WithdrawNewScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // State variables
  bool _isLoading = false;
  List<WithdrawMethod> _withdrawMethods = [];
  WithdrawMethod? _selectedMethod;
  final TextEditingController _amountController = TextEditingController();
  String _selectedAccount = 'BG51INTF40012054249SXX2509203163G3';
  AuthMode _selectedAuthMode = AuthMode.email;
  
  // Calculation variables
  double _processingCharge = 0.0;
  double _receivableAmount = 0.0;
  double _currentBalance = 0.00; // This should come from user data
  
  // Get current currency based on selected method
  String get _currentCurrency => _selectedMethod?.currency ?? 'EUR';
  String get _currentSymbol => _selectedMethod?.symbol ?? 'EUR';
  
  @override
  void initState() {
    super.initState();
    _loadWithdrawMethods();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadWithdrawMethods() async {
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getWithdrawMethods();
      if (result['success'] && result['methods'] != null) {
        setState(() {
          _withdrawMethods = (result['methods'] as List)
              .map((json) => WithdrawMethod.fromJson(json))
              .toList();
        });
      } else {
        _showErrorSnackBar(result['message'] ?? 'Failed to load withdraw methods');
        // Fallback to hardcoded methods if API fails
        _loadFallbackMethods();
      }
    } catch (e) {
      _showErrorSnackBar('Error loading withdraw methods: $e');
      // Fallback to hardcoded methods if API fails
      _loadFallbackMethods();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _loadFallbackMethods() {
    setState(() {
      _withdrawMethods = [
        WithdrawMethod(
          id: 1,
          name: 'Gio internal (instant)',
          currency: 'EUR',
          symbol: '€',
          methodCode: 1,
          gatewayAlias: 'GioInternal',
          minAmount: 1000.0,
          maxAmount: 100000000.0,
          fixedCharge: 0.0,
          percentCharge: 0.0,
          rate: 1.0,
          image: '',
          isCrypto: false,
          supportedCurrencies: {'EUR': 'Euro'},
        ),
        WithdrawMethod(
          id: 2,
          name: 'Bank Transfer',
          currency: 'EUR',
          symbol: '€',
          methodCode: 2,
          gatewayAlias: 'BankTransfer',
          minAmount: 1000.0,
          maxAmount: 100000000.0,
          fixedCharge: 1.0,
          percentCharge: 1.0,
          rate: 1.0,
          image: '',
          isCrypto: false,
          supportedCurrencies: {'EUR': 'Euro'},
        ),
        WithdrawMethod(
          id: 3,
          name: 'Crypto transfer',
          currency: 'BTC',
          symbol: '₿',
          methodCode: 3,
          gatewayAlias: 'CryptoTransfer',
          minAmount: 1000.0,
          maxAmount: 100000000.0,
          fixedCharge: 0.02,
          percentCharge: 0.0,
          rate: 1.0,
          image: '',
          isCrypto: true,
          supportedCurrencies: {'BTC': 'Bitcoin', 'ETH': 'Ethereum'},
        ),
      ];
    });
  }

  void _calculateCharges() {
    if (_selectedMethod == null || _amountController.text.isEmpty) {
      setState(() {
        _processingCharge = 0.0;
        _receivableAmount = 0.0;
      });
      return;
    }

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final fixedCharge = _selectedMethod!.fixedCharge;
    final percentCharge = _selectedMethod!.percentCharge;
    
    _processingCharge = fixedCharge + (amount * percentCharge / 100);
    _receivableAmount = amount - _processingCharge;
    
    setState(() {});
  }

  Future<void> _processWithdraw() async {
    if (_selectedMethod == null) {
      _showErrorSnackBar('Please select a withdrawal method');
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

    if (amount > _currentBalance) {
      _showErrorSnackBar('Insufficient balance');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.applyWithdraw(
        methodCode: _selectedMethod!.methodCode,
        amount: amount,
        authMode: _selectedAuthMode.value,
      );

      if (result['success']) {
        _showSuccessSnackBar('Withdrawal request created successfully');
        
        // Navigate to preview screen
        final success = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WithdrawPreviewScreen(
              withdrawData: result,
              withdrawMethod: _selectedMethod!,
              amount: amount,
              authMode: _selectedAuthMode,
            ),
          ),
        );
        
        if (success == true) {
          // Return to previous screen with success
          Navigator.of(context).pop(true);
        }
      } else {
        _showErrorSnackBar(result['message'] ?? 'Failed to create withdrawal request');
      }
    } catch (e) {
      _showErrorSnackBar('Error creating withdrawal: $e');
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
          children: [
            const HeaderImageTitle(title: 'Withdraw Money'),
            
            // Main Content
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: isMobile 
                ? Column(
                    children: [
                      _buildCurrentBalance(),
                      const SizedBox(height: 16),
                      _buildWithdrawMethods(),
                      const SizedBox(height: 16),
                      _buildWithdrawForm(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Side - Withdraw Methods
                      Expanded(
                        flex: 2,
                        child: _buildWithdrawMethods(),
                      ),
                      
                      const SizedBox(width: 24),
                      
                      // Right Side - Form and Summary
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            _buildCurrentBalance(),
                            const SizedBox(height: 16),
                            _buildWithdrawForm(),
                          ],
                        ),
                      ),
                    ],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWithdrawMethods() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Withdrawal Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14233D),
              ),
            ),
            const SizedBox(height: 16),
            
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_withdrawMethods.isEmpty)
              const Center(
                child: Text(
                  'No withdrawal methods available',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              Column(
                children: _withdrawMethods.map((method) {
                  final isSelected = _selectedMethod?.id == method.id;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedMethod = method;
                          _calculateCharges();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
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
                                  _calculateCharges();
                                });
                              },
                              activeColor: Colors.lightBlue,
                            ),
                            const SizedBox(width: 8),
                            // Method icon
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.lightBlue.shade100 : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                method.isCrypto ? Icons.currency_bitcoin : Icons.account_balance,
                                color: isSelected ? Colors.lightBlue : Colors.grey.shade600,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? Colors.lightBlue : Colors.black,
                                    ),
                                  ),
                                  if (method.fixedCharge > 0 || method.percentCharge > 0)
                                    Text(
                                      'Charge: ${method.fixedCharge.toStringAsFixed(method.isCrypto ? 8 : 2)} ${method.symbol} + ${method.percentCharge.toStringAsFixed(2)}%',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentBalance() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Current Balance:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${_currentBalance.toStringAsFixed(_selectedMethod?.isCrypto == true ? 8 : 2)} $_currentSymbol',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWithdrawForm() {
    if (_selectedMethod == null) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'Select a withdrawal method to continue',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Form Card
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
                      value: 'BG51INTF40012054249SXX2509203163G3',
                      child: Text(
                        'BG51INTF40012054249SXX2509203163G3',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedAccount = value!);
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
                    FilteringTextInputFormatter.allow(
                      _selectedMethod?.isCrypto == true 
                        ? RegExp(r'^\d*\.?\d{0,8}') // Allow 8 decimal places for crypto
                        : RegExp(r'^\d*\.?\d{0,2}') // Allow 2 decimal places for fiat
                    ),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Enter Amount',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    suffixText: _currentSymbol,
                  ),
                  onChanged: (value) => _calculateCharges(),
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  'Limit: ${_selectedMethod!.minAmount.toStringAsFixed(_selectedMethod!.isCrypto ? 8 : 2)} $_currentSymbol - ${_selectedMethod!.maxAmount.toStringAsFixed(_selectedMethod!.isCrypto ? 8 : 2)} $_currentSymbol',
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
        
        // Summary Card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Processing Charge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Processing Charge'),
                    Text('${_processingCharge.toStringAsFixed(_selectedMethod?.isCrypto == true ? 8 : 2)} $_currentSymbol'),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Receivable
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Receivable'),
                    Text('${_receivableAmount.toStringAsFixed(_selectedMethod?.isCrypto == true ? 8 : 2)} $_currentSymbol'),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Conversion
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Conversion'),
                    Text(_selectedMethod?.isCrypto == true 
                      ? '1 $_currentSymbol = ${_selectedMethod?.rate.toStringAsFixed(2)} $_currentCurrency'
                      : '1 $_currentSymbol = 1.00 $_currentCurrency'),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // In Target Currency
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('In $_currentCurrency'),
                    Text(_receivableAmount.toStringAsFixed(_selectedMethod?.isCrypto == true ? 8 : 2)),
                  ],
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Authorization Mode Card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Authorization Mode',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<AuthMode>(
                  value: _selectedAuthMode,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  items: AuthMode.values.map((mode) {
                    return DropdownMenuItem(
                      value: mode,
                      child: Text(mode.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedAuthMode = value!);
                  },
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
            onPressed: _isLoading ? null : _processWithdraw,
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
                    'Confirm Withdraw',
                    style: TextStyle(fontSize: 16),
                  ),
          ),
        ),
      ],
    );
  }


}