import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../widgets/about_us_footer.dart';
import '../services/api_service.dart';

class TransferExternalScreen extends StatefulWidget {
  const TransferExternalScreen({super.key});

  @override
  State<TransferExternalScreen> createState() => _TransferExternalScreenState();
}

class _TransferExternalScreenState extends State<TransferExternalScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  
  // State variables
  bool _isLoading = false;
  bool _isLoadingBeneficiaries = true;
  List<Map<String, dynamic>> _beneficiaries = [];
  Map<String, dynamic>? _selectedBeneficiary;
  String _selectedAuthMode = 'email';
  
  final List<String> _authModes = ['email', 'sms'];

  @override
  void initState() {
    super.initState();
    _loadBeneficiaries();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadBeneficiaries() async {
    setState(() => _isLoadingBeneficiaries = true);
    
    try {
      final result = await ApiService.getOtherBankBeneficiaries();
      if (result['success']) {
        setState(() {
          _beneficiaries = List<Map<String, dynamic>>.from(result['data'] ?? []);
          _isLoadingBeneficiaries = false;
        });
      } else {
        setState(() {
          _beneficiaries = [];
          _isLoadingBeneficiaries = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to load beneficiaries'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _beneficiaries = [];
        _isLoadingBeneficiaries = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error loading beneficiaries'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitTransfer() async {
    if (!_formKey.currentState!.validate() || _selectedBeneficiary == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final amount = double.parse(_amountController.text);
      final beneficiaryId = _selectedBeneficiary!['id'] as int;

      final result = await ApiService.otherBankTransferRequest(
        beneficiaryId: beneficiaryId,
        amount: amount,
        authMode: _selectedAuthMode,
      );

      if (result['success']) {
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Transfer request submitted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        
        // Clear form
        _clearForm();
        
        // Navigate to transfer history
        Navigator.pushNamed(context, '/transfer-history');
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to submit transfer'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error submitting transfer'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _amountController.clear();
    _noteController.clear();
    setState(() {
      _selectedBeneficiary = null;
      _selectedAuthMode = 'email';
    });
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
            const HeaderImageTitle(title: 'Transfer to Other Bank'),
            
            // Tab Navigation
            Container(
              color: const Color(0xFF14233D),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/transfer-history'),
                      child: const Text(
                        'History',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/transfer_internal'),
                      child: const Text(
                        'Within Gio Money',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Other Bank',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/wire_transfer'),
                      child: const Text(
                        'Wire Transfer',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: Colors.orange.shade600, size: 24),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'External bank transfers may take up to 24 hours to process. Additional fees may apply.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF14233D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Transfer Form
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'External Transfer Details',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Beneficiary Selection
                          const Text(
                            'Select Beneficiary *',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _isLoadingBeneficiaries
                              ? const Center(child: CircularProgressIndicator())
                              : _beneficiaries.isEmpty
                                  ? Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(Icons.account_balance, size: 40, color: Colors.grey.shade400),
                                          const SizedBox(height: 8),
                                          const Text('No external bank beneficiaries found'),
                                          const SizedBox(height: 8),
                                          TextButton(
                                            onPressed: () => Navigator.pushNamed(context, '/beneficiaries'),
                                            child: const Text('Add Beneficiary'),
                                          ),
                                        ],
                                      ),
                                    )
                                  : DropdownButtonFormField<Map<String, dynamic>>(
                                      value: _selectedBeneficiary,
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(),
                                        prefixIcon: Icon(Icons.account_balance),
                                        hintText: 'Choose a beneficiary',
                                      ),
                                      items: _beneficiaries.map((beneficiary) {
                                        return DropdownMenuItem<Map<String, dynamic>>(
                                          value: beneficiary,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                beneficiary['account_holder_name'] ?? beneficiary['short_name'] ?? 'Unknown',
                                                style: const TextStyle(fontWeight: FontWeight.w500),
                                              ),
                                              Text(
                                                '${beneficiary['bank_name'] ?? 'Bank'} - ${beneficiary['account_number'] ?? ''}',
                                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                              ),
                                            ],
                                          ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                          _selectedBeneficiary = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                          return 'Please select a beneficiary';
                              }
                              return null;
                            },
                          ),
                          
                          const SizedBox(height: 20),
                          
                          _buildFormField(
                            'Amount (EUR) *',
                            _amountController,
                            'Enter amount to transfer',
                            Icons.euro,
                            keyboardType: TextInputType.number,
                          ),
                          
                          // Authentication Mode
                          const SizedBox(height: 20),
                          const Text(
                            'Authentication Method *',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedAuthMode,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.security),
                            ),
                            items: _authModes.map((mode) {
                              return DropdownMenuItem<String>(
                                value: mode,
                                child: Text(mode.toUpperCase()),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedAuthMode = value ?? 'email';
                              });
                            },
                          ),
                          
                          _buildFormField(
                            'Transfer Purpose',
                            _noteController,
                            'Purpose of transfer',
                            Icons.note,
                          ),
                          
                          const SizedBox(height: 30),
                          
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submitTransfer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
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
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : const Text(
                                      'Transfer Money',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Recent Beneficiaries
                  if (_beneficiaries.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Your External Bank Beneficiaries',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF14233D),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pushNamed(context, '/beneficiaries'),
                                child: const Text('Manage'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          ..._beneficiaries.take(3).map((beneficiary) {
                            return _buildBeneficiaryCard(
                              beneficiary['account_number'] ?? '',
                              beneficiary['account_holder_name'] ?? beneficiary['short_name'] ?? 'Unknown',
                              beneficiary['bank_name'] ?? 'External Bank',
                              onTap: () {
                                setState(() {
                                  _selectedBeneficiary = beneficiary;
                                });
                                // Scroll to top to show the form
                                Scrollable.ensureVisible(
                                  context,
                                  duration: const Duration(milliseconds: 500),
                                );
                              },
                            );
                          }).toList(),
                        ],
                    ),
                  ),
                ],
              ),
            ),
            const AboutUsFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: Colors.orange),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.orange, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: (value) {
              if (label.contains('*') && (value == null || value.isEmpty)) {
                return 'This field is required';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBeneficiaryCard(String accountNumber, String name, String bankName, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.account_balance, color: Colors.orange, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                Text(
                    accountNumber,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                  if (bankName.isNotEmpty)
                Text(
                      bankName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
            const Icon(Icons.arrow_forward, color: Colors.orange),
          ],
        ),
      ),
    );
  }
}