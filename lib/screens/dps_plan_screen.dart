import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/dps_models.dart';

class DpsPlanScreen extends StatefulWidget {
  DpsPlanScreen({super.key});

  @override
  State<DpsPlanScreen> createState() => _DpsPlanScreenState();
}

class _DpsPlanScreenState extends State<DpsPlanScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<DpsPlan> _plans = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDpsPlans();
  }

  Future<void> _loadDpsPlans() async {
    try {
      final response = await ApiService.getDpsPlans();
      if (response['success']) {
        final plansList = response['plans'] as List;
        setState(() {
          _plans = plansList.map((json) => DpsPlan.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response['message'] ?? 'Failed to load DPS plans';
          _isLoading = false;
          // Fallback to demo data
          _plans = _getDemoPlans();
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error occurred';
        _isLoading = false;
        // Fallback to demo data
        _plans = _getDemoPlans();
      });
    }
  }

  List<DpsPlan> _getDemoPlans() {
    return [
      DpsPlan(
        id: 1,
        name: 'StartPlan 25K',
        rate: 6.0,
        periodDays: 180,
        perInstallment: 2500.0,
        totalInstallments: 10,
        totalDeposit: 25000.0,
        maturityAmount: 26500.0,
      ),
      DpsPlan(
        id: 2,
        name: 'AdvancePlan 100K',
        rate: 8.0,
        periodDays: 180,
        perInstallment: 10000.0,
        totalInstallments: 10,
        totalDeposit: 100000.0,
        maturityAmount: 108000.0,
      ),
      DpsPlan(
        id: 3,
        name: 'ElitePlan 1M',
        rate: 10.0,
        periodDays: 180,
        perInstallment: 100000.0,
        totalInstallments: 10,
        totalDeposit: 1000000.0,
        maturityAmount: 1100000.0,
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header image and title
          const HeaderImageTitle(title: 'DPS'),
          // Tab bar for DPS Plans / My DPS List
          Container(
            color: const Color(0xFF22335C),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {},
                    child: const Text(
                      'DPS Plans',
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
                      Navigator.pushReplacementNamed(context, '/dps_list');
                    },
                    child: const Text(
                      'My DPS List',
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // DPS Plan Cards
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Container(
                              padding: const EdgeInsets.all(16),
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
                          ),
                          Expanded(child: _buildPlansList()),
                        ],
                      )
                    : _buildPlansList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPlansList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: _plans.asMap().entries.map((entry) {
          final index = entry.key;
          final plan = entry.value;
          final colors = [Colors.green, Colors.blue, Colors.purple];
          final color = colors[index % colors.length];
          
          return Column(
            children: [
              _DpsPlanCard(
                plan: plan,
                color: color,
                onApply: () => _showApplyDialog(plan),
              ),
              if (index < _plans.length - 1) const SizedBox(height: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showApplyDialog(DpsPlan plan) {
    showDialog(
      context: context,
      builder: (context) => _DpsApplicationDialog(plan: plan),
    );
  }
}

class _DpsPlanCard extends StatelessWidget {
  final DpsPlan plan;
  final Color color;
  final VoidCallback onApply;

  const _DpsPlanCard({
    required this.plan,
    required this.color,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
          Text(
            plan.name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                plan.perInstallmentText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '/${plan.periodText}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _planDetail('Interest Rate', plan.rateText),
          _planDetail('Per Installment', plan.perInstallmentText),
          _planDetail('Installment Interval', plan.periodText),
          _planDetail('Total Installment', plan.totalInstallmentsText),
          _planDetail('Deposit', plan.totalDepositText),
          _planDetail('You Will Get', plan.maturityAmountText),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onApply,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Apply Now',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _planDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(
            '$label ',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _DpsApplicationDialog extends StatefulWidget {
  final DpsPlan plan;

  const _DpsApplicationDialog({required this.plan});

  @override
  State<_DpsApplicationDialog> createState() => _DpsApplicationDialogState();
}

class _DpsApplicationDialogState extends State<_DpsApplicationDialog> {
  final _formKey = GlobalKey<FormState>();
  DpsAuthMode _selectedAuthMode = DpsAuthMode.email;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 500,
          maxHeight: 700,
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
                  const Text(
                    'Apply to Open a DPS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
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
                      // Current Balance
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: const Text(
                          'Current Balance: 0.00 EUR',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF14233D),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // DPS Plan Details
                      const Text(
                        'DPS Plan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF14233D),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          children: [
                            _buildDetailRow('DPS Plan', widget.plan.name),
                            _buildDetailRow('Interest Rate', widget.plan.rateText),
                            _buildDetailRow('Per Installment', widget.plan.perInstallmentText),
                            _buildDetailRow('Installment Interval', widget.plan.periodText),
                            _buildDetailRow('Total Installment', widget.plan.totalInstallmentsText),
                            _buildDetailRow('Deposit', widget.plan.totalDepositText),
                            _buildDetailRow('You Will Get', widget.plan.maturityAmountText),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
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
                      DropdownButtonFormField<DpsAuthMode>(
                        value: _selectedAuthMode,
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
                        items: DpsAuthMode.values.map((mode) {
                          return DropdownMenuItem(
                            value: mode,
                            child: Text(mode.displayName),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedAuthMode = value);
                          }
                        },
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitApplication,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00B4D8),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.lightBlue,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await ApiService.applyDps(
        widget.plan.id,
        _selectedAuthMode.value,
      );

      if (response['success']) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'DPS application submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Navigate to preview if data is available
        if (response['data'] != null && response['data']['id'] != null) {
          // TODO: Navigate to DPS preview screen
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Failed to submit DPS application'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Network error occurred'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}