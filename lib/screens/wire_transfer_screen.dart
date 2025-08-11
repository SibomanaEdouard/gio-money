import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../widgets/about_us_footer.dart';
import '../services/api_service.dart';

class WireTransferScreen extends StatefulWidget {
  const WireTransferScreen({super.key});

  @override
  State<WireTransferScreen> createState() => _WireTransferScreenState();
}

class _WireTransferScreenState extends State<WireTransferScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _recipientNameController = TextEditingController();
  final TextEditingController _recipientAddressController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _bankAddressController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _swiftCodeController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  
  bool _isLoading = false;
  bool _isLoadingSettings = true;
  Map<String, dynamic>? _wireSettings;

  @override
  void initState() {
    super.initState();
    _loadWireTransferSettings();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _recipientNameController.dispose();
    _recipientAddressController.dispose();
    _bankNameController.dispose();
    _bankAddressController.dispose();
    _accountNumberController.dispose();
    _swiftCodeController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _loadWireTransferSettings() async {
    setState(() => _isLoadingSettings = true);
    
    try {
      final result = await ApiService.getWireTransferSettings();
      if (result['success']) {
        setState(() {
          _wireSettings = result['data'];
          _isLoadingSettings = false;
        });
      } else {
        setState(() {
          _wireSettings = null;
          _isLoadingSettings = false;
        });
      }
    } catch (e) {
      setState(() {
        _wireSettings = null;
        _isLoadingSettings = false;
      });
    }
  }

  Future<void> _submitWireTransfer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.wireTransferRequest(
        amount: double.parse(_amountController.text),
        recipientName: _recipientNameController.text,
        recipientAddress: _recipientAddressController.text,
        bankName: _bankNameController.text,
        bankAddress: _bankAddressController.text,
        accountNumber: _accountNumberController.text,
        swiftCode: _swiftCodeController.text,
        purpose: _purposeController.text,
      );

      if (result['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Wire transfer request submitted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
        
        _clearForm();
        Navigator.pushNamed(context, '/transfer-history');
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to submit wire transfer'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error submitting wire transfer'),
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
    _recipientNameController.clear();
    _recipientAddressController.clear();
    _bankNameController.clear();
    _bankAddressController.clear();
    _accountNumberController.clear();
    _swiftCodeController.clear();
    _purposeController.clear();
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
            const HeaderImageTitle(title: 'Wire Transfer'),
            
            // Tab Navigation
            Container(
              color: const Color(0xFF22335C),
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
                      onPressed: () => Navigator.pushNamed(context, '/transfer_external'),
                      child: const Text(
                        'Other Bank',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Wire Transfer',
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
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red.shade600, size: 24),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'International wire transfers may take 3-5 business days. Additional fees and compliance checks apply.',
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
                  
                  // Wire Transfer Limits
                  if (_isLoadingSettings)
                    const Center(child: CircularProgressIndicator())
                  else if (_wireSettings != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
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
          const Text(
                            'Wire Transfer Limits',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
                              color: Color(0xFF14233D),
                            ),
                          ),
          const SizedBox(height: 16),
                          _buildLimitRow('Minimum Per Transaction', '€200.00'),
                          _buildLimitRow('Maximum Per Transaction', '€50,000.00'),
                          _buildLimitRow('Daily Maximum', '€100,000.00'),
                          _buildLimitRow('Monthly Maximum', '€200,000.00'),
                          const Divider(),
          const Text(
                            '* Wire transfer fee: €25.00 + 0.5%',
                            style: TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
      ),
                    ),
                  
                  const SizedBox(height: 30),
                  
                  // Wire Transfer Form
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
                            'Wire Transfer Details',
                    style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          _buildFormField(
                            'Amount (EUR) *',
                            _amountController,
                            'Enter amount to transfer',
                            Icons.euro,
                            keyboardType: TextInputType.number,
                          ),
                          
                          const Text(
                            'Recipient Information',
                    style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          _buildFormField(
                            'Recipient Name *',
                            _recipientNameController,
                            'Full name of recipient',
                            Icons.person,
                          ),
                          
                          _buildFormField(
                            'Recipient Address *',
                            _recipientAddressController,
                            'Full address of recipient',
                            Icons.location_on,
                            maxLines: 3,
                          ),
                          
                          const Text(
                            'Bank Information',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          _buildFormField(
                            'Bank Name *',
                            _bankNameController,
                            'Name of recipient bank',
                            Icons.account_balance,
                          ),
                          
                          _buildFormField(
                            'Bank Address *',
                            _bankAddressController,
                            'Full address of bank',
                            Icons.business,
                            maxLines: 3,
                          ),
                          
                          _buildFormField(
                            'Account Number/IBAN *',
                            _accountNumberController,
                            'Recipient account number or IBAN',
                            Icons.credit_card,
                          ),
                          
                          _buildFormField(
                            'SWIFT Code *',
                            _swiftCodeController,
                            'Bank SWIFT/BIC code',
                            Icons.code,
                          ),
                          
                          _buildFormField(
                            'Purpose of Transfer *',
                            _purposeController,
                            'Reason for the transfer',
                            Icons.description,
                          ),
                          
                          const SizedBox(height: 30),
                          
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submitWireTransfer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF14233D),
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
                                      'Submit Wire Transfer',
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                  ),
                ),
              ],
            ),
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

  Widget _buildLimitRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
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
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: const Color(0xFF14233D)),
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
                borderSide: const BorderSide(color: Color(0xFF14233D), width: 2),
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
}