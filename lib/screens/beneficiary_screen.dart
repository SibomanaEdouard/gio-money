import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';

class BeneficiaryScreen extends StatefulWidget {
  const BeneficiaryScreen({super.key});

  @override
  State<BeneficiaryScreen> createState() => _BeneficiaryScreenState();
}

class _BeneficiaryScreenState extends State<BeneficiaryScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;
  
  List<dynamic> _ownBankBeneficiaries = [];
  List<dynamic> _otherBankBeneficiaries = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadBeneficiaries();
  }

  Future<void> _loadBeneficiaries() async {
    setState(() => _isLoading = true);
    
    try {
      final ownBankResult = await ApiService.getOwnBankBeneficiaries();
      final otherBankResult = await ApiService.getOtherBankBeneficiaries();
      
      setState(() {
        _ownBankBeneficiaries = ownBankResult['data'] ?? [];
        _otherBankBeneficiaries = otherBankResult['data'] ?? [];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading beneficiaries: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Own Bank'),
            Tab(text: 'Other Banks'),
          ],
        ),
      ),
      endDrawer: const MainDrawer(),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            child: const Text(
              'Manage Beneficiaries',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14233D),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOwnBankTab(),
                _buildOtherBankTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBeneficiaryDialog(),
        backgroundColor: const Color(0xFF00A3F5),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildOwnBankTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_ownBankBeneficiaries.isEmpty) {
      return _buildEmptyState('No Gio Money beneficiaries added yet');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _ownBankBeneficiaries.length,
      itemBuilder: (context, index) {
        final beneficiary = _ownBankBeneficiaries[index];
        return _buildBeneficiaryCard(beneficiary, true);
      },
    );
  }

  Widget _buildOtherBankTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_otherBankBeneficiaries.isEmpty) {
      return _buildEmptyState('No external bank beneficiaries added yet');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _otherBankBeneficiaries.length,
      itemBuilder: (context, index) {
        final beneficiary = _otherBankBeneficiaries[index];
        return _buildBeneficiaryCard(beneficiary, false);
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _showAddBeneficiaryDialog(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A3F5),
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Beneficiary'),
          ),
        ],
      ),
    );
  }

  Widget _buildBeneficiaryCard(Map<String, dynamic> beneficiary, bool isOwnBank) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: isOwnBank ? Colors.green.shade100 : Colors.blue.shade100,
          child: Icon(
            isOwnBank ? Icons.account_balance : Icons.account_balance_wallet,
            color: isOwnBank ? Colors.green : Colors.blue,
          ),
        ),
        title: Text(
          beneficiary['account_name'] ?? beneficiary['account_holder_name'] ?? 'Unknown',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Account: ${beneficiary['account_number']}'),
            if (!isOwnBank && beneficiary['bank_name'] != null)
              Text('Bank: ${beneficiary['bank_name']}'),
            if (beneficiary['short_name'] != null)
              Text('Nickname: ${beneficiary['short_name']}'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'transfer':
                _navigateToTransfer(beneficiary, isOwnBank);
                break;
              case 'edit':
                _editBeneficiary(beneficiary, isOwnBank);
                break;
              case 'delete':
                _deleteBeneficiary(beneficiary, isOwnBank);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'transfer',
              child: Row(
                children: [
                  Icon(Icons.send, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Transfer'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.orange),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBeneficiaryDialog() {
    final isOwnBank = _tabController.index == 0;
    
    showDialog(
      context: context,
      builder: (context) => AddBeneficiaryDialog(
        isOwnBank: isOwnBank,
        onAdded: _loadBeneficiaries,
      ),
    );
  }

  void _navigateToTransfer(Map<String, dynamic> beneficiary, bool isOwnBank) {
    if (isOwnBank) {
      Navigator.pushNamed(context, '/transfer-internal', arguments: beneficiary);
    } else {
      Navigator.pushNamed(context, '/transfer-external', arguments: beneficiary);
    }
  }

  void _editBeneficiary(Map<String, dynamic> beneficiary, bool isOwnBank) {
    // TODO: Implement edit functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon')),
    );
  }

  void _deleteBeneficiary(Map<String, dynamic> beneficiary, bool isOwnBank) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Beneficiary'),
        content: Text('Are you sure you want to delete ${beneficiary['account_name'] ?? 'this beneficiary'}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement delete API call
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Delete functionality coming soon')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class AddBeneficiaryDialog extends StatefulWidget {
  final bool isOwnBank;
  final VoidCallback onAdded;

  const AddBeneficiaryDialog({
    super.key,
    required this.isOwnBank,
    required this.onAdded,
  });

  @override
  State<AddBeneficiaryDialog> createState() => _AddBeneficiaryDialogState();
}

class _AddBeneficiaryDialogState extends State<AddBeneficiaryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _shortNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  
  int? _selectedBankId;
  List<dynamic> _banks = [];
  bool _isLoading = false;
  bool _isLoadingBanks = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isOwnBank) {
      _loadBanks();
    }
  }

  Future<void> _loadBanks() async {
    setState(() => _isLoadingBanks = true);
    try {
      // TODO: Implement get banks API
      setState(() {
        _banks = [
          {'id': 1, 'name': 'Chase Bank'},
          {'id': 2, 'name': 'Bank of America'},
          {'id': 3, 'name': 'Wells Fargo'},
        ];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading banks: $e')),
      );
    } finally {
      setState(() => _isLoadingBanks = false);
    }
  }

  Future<void> _addBeneficiary() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> result;
      
      if (widget.isOwnBank) {
        result = await ApiService.addOwnBankBeneficiary(
          accountNumber: _accountNumberController.text,
          accountName: _accountNameController.text,
          shortName: _shortNameController.text,
        );
      } else {
        result = await ApiService.addOtherBankBeneficiary(
          bankId: _selectedBankId!,
          accountNumber: _accountNumberController.text,
          accountHolderName: _accountNameController.text,
          shortName: _shortNameController.text,
          email: _emailController.text,
          mobile: _mobileController.text,
        );
      }

      if (result['success'] == true) {
        Navigator.pop(context);
        widget.onAdded();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Beneficiary added successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to add beneficiary')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add ${widget.isOwnBank ? 'Gio Money' : 'External Bank'} Beneficiary'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!widget.isOwnBank) ...[
                if (_isLoadingBanks)
                  const CircularProgressIndicator()
                else
                  DropdownButtonFormField<int>(
                    value: _selectedBankId,
                    decoration: const InputDecoration(
                      labelText: 'Select Bank',
                      border: OutlineInputBorder(),
                    ),
                    items: _banks.map<DropdownMenuItem<int>>((bank) {
                      return DropdownMenuItem<int>(
                        value: bank['id'],
                        child: Text(bank['name']),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedBankId = value),
                    validator: (value) => value == null ? 'Please select a bank' : null,
                  ),
                const SizedBox(height: 16),
              ],
              
              TextFormField(
                controller: _accountNumberController,
                decoration: const InputDecoration(
                  labelText: 'Account Number',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty == true ? 'Please enter account number' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _accountNameController,
                decoration: InputDecoration(
                  labelText: widget.isOwnBank ? 'Account Name' : 'Account Holder Name',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) => value?.isEmpty == true ? 'Please enter account name' : null,
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _shortNameController,
                decoration: const InputDecoration(
                  labelText: 'Nickname (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              
              if (!widget.isOwnBank) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _mobileController,
                  decoration: const InputDecoration(
                    labelText: 'Mobile (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _addBeneficiary,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00A3F5),
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Add'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _shortNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }
}