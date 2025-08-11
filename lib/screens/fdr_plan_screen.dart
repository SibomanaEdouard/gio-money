import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/fdr_models.dart';

class FdrPlanScreen extends StatefulWidget {
  FdrPlanScreen({super.key});

  @override
  State<FdrPlanScreen> createState() => _FdrPlanScreenState();
}

class _FdrPlanScreenState extends State<FdrPlanScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<FdrPlan> _fdrPlans = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFdrPlans();
  }

  Future<void> _loadFdrPlans() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getFdrPlans();
      if (response['success']) {
        final List<dynamic> plansData = response['plans'] ?? [];
        setState(() {
          _fdrPlans = plansData.map((plan) => FdrPlan.fromJson(plan)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load FDR plans';
          _isLoading = false;
          // Fallback to hardcoded plans if API fails
          _fdrPlans = _getFallbackPlans();
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error occurred';
        _isLoading = false;
        // Fallback to hardcoded plans if API fails
        _fdrPlans = _getFallbackPlans();
      });
    }
  }

  List<FdrPlan> _getFallbackPlans() {
    return [
      FdrPlan(
        id: 1,
        name: 'Winner Deposit',
        rate: 6.0,
        periodDays: 180,
        lockPeriodDays: 90,
        minAmount: 1000000.00,
        maxAmount: 100000000.00,
        currency: 'EUR',
      ),
      FdrPlan(
        id: 2,
        name: 'God Plan',
        rate: 8.0,
        periodDays: 365,
        lockPeriodDays: 180,
        minAmount: 250000.00,
        maxAmount: 5000000.00,
        currency: 'EUR',
      ),
      FdrPlan(
        id: 3,
        name: 'Brutal plan',
        rate: 10.0,
        periodDays: 365,
        lockPeriodDays: 365,
        minAmount: 1000000.00,
        maxAmount: 100000000.00,
        currency: 'EUR',
      ),
    ];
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
            const HeaderImageTitle(title: 'Fixed Deposit Receipt Plans'),
            // Tab bar for FDR Plans / My FDR List
            Container(
              color: const Color(0xFF22335C),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'FDR Plans',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/fdr_list');
                      },
                      child: const Text(
                        'My FDR List',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // FDR Plan Cards (Column for mobile)
            Padding(
              padding: const EdgeInsets.all(16.0),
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
                                      'API Error: $_errorMessage\nShowing fallback data.',
                                      style: TextStyle(color: Colors.orange.shade700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ..._buildPlanCards(),
                          ],
                        )
                      : Column(children: _buildPlanCards()),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPlanCards() {
    return _fdrPlans.map((plan) {
      return Column(
        children: [
          _FdrPlanCard(
            plan: plan,
            onApply: () => _showApplyDialog(plan),
          ),
          const SizedBox(height: 16),
        ],
      );
    }).toList();
  }

  void _showApplyDialog(FdrPlan plan) {
    showDialog(
      context: context,
      builder: (context) => _FdrApplicationDialog(plan: plan),
    );
  }
}

class _FdrPlanCard extends StatelessWidget {
  final FdrPlan plan;
  final VoidCallback onApply;

  const _FdrPlanCard({
    required this.plan,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(plan.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(plan.rateText, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                Text('/ ${plan.periodText}', style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),
            _planDetail('Lock in Period', plan.lockPeriodText),
            _planDetail('Get Profit Every', plan.profitEveryText),
            _planDetail('Profit Rate', plan.rateText),
            _planDetail('Minimum', plan.minAmountText),
            _planDetail('Maximum', plan.maxAmountText),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onApply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Apply Now'),
              ),
            ),
          ],
        ),
      ),
      color: Colors.blue[700],
    );
  }

  Widget _planDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white70)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _FdrApplicationDialog extends StatefulWidget {
  final FdrPlan plan;

  const _FdrApplicationDialog({required this.plan});

  @override
  State<_FdrApplicationDialog> createState() => _FdrApplicationDialogState();
}

class _FdrApplicationDialogState extends State<_FdrApplicationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String _selectedAccount = 'BG51INTF40012054249SXX25092031636G3';
  FdrAuthMode _selectedAuthMode = FdrAuthMode.email;
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _applyFdr() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final amount = double.parse(_amountController.text);
      final response = await ApiService.applyFdr(
        planId: widget.plan.id,
        amount: amount,
        authMode: _selectedAuthMode.value,
      );

      if (response['success']) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('FDR application submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to preview screen by verification id (required for OTP confirm)
        final verificationId = response['verification_id'] ?? response['fdr_id'];
        if (verificationId != null) {
          Navigator.pushNamed(
            context,
            '/fdr_preview',
            arguments: verificationId.toString(),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Failed to apply for FDR'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid amount format'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 500,
          maxHeight: 600,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF14233D),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Apply to Open an FDR',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    // Account Selection
                    const Text(
                      'Account *',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedAccount,
                      isExpanded: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'BG51INTF40012054249SXX25092031636G3',
                          child: Text(
                            'BG51INTF40012054249SXX25092031636G3',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14),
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
                      'Amount *',
                      style: TextStyle(
                        fontSize: 14,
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
                        hintText: 'Enter An Amount',
                        suffixText: 'EUR',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Amount is required';
                        }
                        final amount = double.tryParse(value);
                        if (amount == null) {
                          return 'Invalid amount format';
                        }
                        if (amount < widget.plan.minAmount) {
                          return 'Minimum amount is €${widget.plan.minAmount.toStringAsFixed(2)}';
                        }
                        if (amount > widget.plan.maxAmount) {
                          return 'Maximum amount is €${widget.plan.maxAmount.toStringAsFixed(2)}';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Min/Max Amount Display
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Minimum FDR Amount',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${widget.plan.minAmountText}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.lightBlue,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Maximum FDR Amount',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            '${widget.plan.maxAmountText}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.lightBlue,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.end,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Authorization Mode
                    const Text(
                      'Authorization Mode *',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<FdrAuthMode>(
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
                      items: FdrAuthMode.values.map((mode) {
                        return DropdownMenuItem(
                          value: mode,
                          child: Text(mode.displayName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedAuthMode = value!);
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _applyFdr,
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
                                'Submit',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}