import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';

class BeneficiariesScreen extends StatefulWidget {
  const BeneficiariesScreen({super.key});

  @override
  State<BeneficiariesScreen> createState() => _BeneficiariesScreenState();
}

class _BeneficiariesScreenState extends State<BeneficiariesScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  
  bool _isLoadingOwnBank = true;
  bool _isLoadingOtherBank = true;
  List<Map<String, dynamic>> _ownBankBeneficiaries = [];
  List<Map<String, dynamic>> _otherBankBeneficiaries = [];
  String? _transferCharge;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadBeneficiaries();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBeneficiaries() async {
    await Future.wait([
      _loadOwnBankBeneficiaries(),
      _loadOtherBankBeneficiaries(),
    ]);
  }

  Future<void> _loadOwnBankBeneficiaries() async {
    setState(() => _isLoadingOwnBank = true);
    
    try {
      final result = await ApiService.getOwnBankBeneficiaries();
      if (result['success']) {
        setState(() {
          _ownBankBeneficiaries = List<Map<String, dynamic>>.from(result['data'] ?? []);
          _transferCharge = result['transfer_charge'];
          _isLoadingOwnBank = false;
        });
      } else {
        setState(() {
          _ownBankBeneficiaries = [];
          _isLoadingOwnBank = false;
        });
      }
    } catch (e) {
      setState(() {
        _ownBankBeneficiaries = [];
        _isLoadingOwnBank = false;
      });
    }
  }

  Future<void> _loadOtherBankBeneficiaries() async {
    setState(() => _isLoadingOtherBank = true);
    
    try {
      final result = await ApiService.getOtherBankBeneficiaries();
      if (result['success']) {
        setState(() {
          _otherBankBeneficiaries = List<Map<String, dynamic>>.from(result['data'] ?? []);
          _isLoadingOtherBank = false;
        });
      } else {
        setState(() {
          _otherBankBeneficiaries = [];
          _isLoadingOtherBank = false;
        });
      }
    } catch (e) {
      setState(() {
        _otherBankBeneficiaries = [];
        _isLoadingOtherBank = false;
      });
    }
  }

  void _showAddOwnBankBeneficiaryDialog() {
    final formKey = GlobalKey<FormState>();
    final accountNumberController = TextEditingController();
    final accountNameController = TextEditingController();
    final shortNameController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Own Bank Beneficiary'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: accountNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Account Number *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Account number is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: accountNameController,
                  decoration: const InputDecoration(
                    labelText: 'Account Name *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Account name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: shortNameController,
                  decoration: const InputDecoration(
                    labelText: 'Short Name *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.label),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Short name is required';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                if (formKey.currentState!.validate()) {
                  setState(() => isLoading = true);
                  
                  final result = await ApiService.addOwnBankBeneficiary(
                    accountNumber: accountNumberController.text,
                    accountName: accountNameController.text,
                    shortName: shortNameController.text,
                  );
                  
                  setState(() => isLoading = false);
                  Navigator.pop(context);
                  
                  if (result['success']) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(result['message'] ?? 'Beneficiary added successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    _loadOwnBankBeneficiaries();
                  } else {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(result['message'] ?? 'Failed to add beneficiary'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00A3F5)),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                    )
                  : const Text('Add Beneficiary', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOtherBankBeneficiaryDialog() {
    final formKey = GlobalKey<FormState>();
    final accountNumberController = TextEditingController();
    final accountHolderNameController = TextEditingController();
    final shortNameController = TextEditingController();
    final emailController = TextEditingController();
    final mobileController = TextEditingController();
    int selectedBankId = 1; // Default bank ID
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Other Bank Beneficiary'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedBankId,
                    decoration: const InputDecoration(
                      labelText: 'Bank *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.account_balance),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Bank 1')),
                      DropdownMenuItem(value: 2, child: Text('Bank 2')),
                      DropdownMenuItem(value: 3, child: Text('Bank 3')),
                    ],
                    onChanged: (value) => selectedBankId = value ?? 1,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: accountNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Account Number *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Account number is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: accountHolderNameController,
                    decoration: const InputDecoration(
                      labelText: 'Account Holder Name *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Account holder name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: shortNameController,
                    decoration: const InputDecoration(
                      labelText: 'Short Name *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.label),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Short name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email is required';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: mobileController,
                    decoration: const InputDecoration(
                      labelText: 'Mobile *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Mobile is required';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                if (formKey.currentState!.validate()) {
                  setState(() => isLoading = true);
                  
                  final result = await ApiService.addOtherBankBeneficiary(
                    bankId: selectedBankId,
                    accountNumber: accountNumberController.text,
                    accountHolderName: accountHolderNameController.text,
                    shortName: shortNameController.text,
                    email: emailController.text,
                    mobile: mobileController.text,
                  );
                  
                  setState(() => isLoading = false);
                  Navigator.pop(context);
                  
                  if (result['success']) {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(result['message'] ?? 'Beneficiary added successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    _loadOtherBankBeneficiaries();
                  } else {
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(result['message'] ?? 'Failed to add beneficiary'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00A3F5)),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                    )
                  : const Text('Add Beneficiary', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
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
          const HeaderImageTitle(title: 'Beneficiaries'),
          
          // Tab Bar
          Container(
            color: const Color(0xFF14233D),
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: const Color(0xFF00A3F5),
              tabs: const [
                Tab(text: 'Within Gio Money'),
                Tab(text: 'Other Banks'),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOwnBankTab(isMobile),
                _buildOtherBankTab(isMobile),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnBankTab(bool isMobile) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Header with Add Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Own Bank Beneficiaries',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF14233D),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showAddOwnBankBeneficiaryDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Beneficiary'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A3F5),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Transfer Charge Info
          if (_transferCharge != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade600),
                  const SizedBox(width: 8),
                  Text(
                    'Transfer Charge: $_transferCharge',
                    style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Content
          Expanded(
            child: _isLoadingOwnBank
                ? const Center(child: CircularProgressIndicator())
                : _ownBankBeneficiaries.isEmpty
                    ? _buildEmptyState(
                        'No beneficiaries found',
                        'Add your first Gio Money beneficiary to start transferring',
                        Icons.people_outline,
                        _showAddOwnBankBeneficiaryDialog,
                      )
                    : ListView.builder(
                        itemCount: _ownBankBeneficiaries.length,
                        itemBuilder: (context, index) {
                          final beneficiary = _ownBankBeneficiaries[index];
                          return _buildBeneficiaryCard(beneficiary, true);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtherBankTab(bool isMobile) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Header with Add Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Other Bank Beneficiaries',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF14233D),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showAddOtherBankBeneficiaryDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Beneficiary'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22335C),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Content
          Expanded(
            child: _isLoadingOtherBank
                ? const Center(child: CircularProgressIndicator())
                : _otherBankBeneficiaries.isEmpty
                    ? _buildEmptyState(
                        'No beneficiaries found',
                        'Add your first other bank beneficiary to start transferring',
                        Icons.account_balance,
                        _showAddOtherBankBeneficiaryDialog,
                      )
                    : ListView.builder(
                        itemCount: _otherBankBeneficiaries.length,
                        itemBuilder: (context, index) {
                          final beneficiary = _otherBankBeneficiaries[index];
                          return _buildBeneficiaryCard(beneficiary, false);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon, VoidCallback onAdd) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Beneficiary'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A3F5),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBeneficiaryCard(Map<String, dynamic> beneficiary, bool isOwnBank) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOwnBank ? const Color(0xFF00A3F5) : const Color(0xFF22335C),
          child: Icon(
            isOwnBank ? Icons.account_balance_wallet : Icons.account_balance,
            color: Colors.white,
          ),
        ),
        title: Text(
          beneficiary['account_name'] ?? beneficiary['short_name'] ?? 'Unknown',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Account: ${beneficiary['account_number'] ?? 'Unknown'}'),
            if (!isOwnBank && beneficiary['bank_name'] != null)
              Text('Bank: ${beneficiary['bank_name']}'),
            if (beneficiary['email'] != null)
              Text('Email: ${beneficiary['email']}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'transfer') {
              // Navigate to appropriate transfer screen
              if (isOwnBank) {
                Navigator.pushNamed(context, '/transfer_internal');
              } else {
                Navigator.pushNamed(context, '/transfer_external');
              }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'transfer',
              child: ListTile(
                leading: Icon(Icons.send),
                title: Text('Transfer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}