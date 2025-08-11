import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/fdr_models.dart';
import '../widgets/logo_widget.dart';
import '../services/api_service.dart';

class FdrDetailsScreen extends StatefulWidget {
  final FdrInvestment investment;

  const FdrDetailsScreen({super.key, required this.investment});

  @override
  State<FdrDetailsScreen> createState() => _FdrDetailsScreenState();
}

class _FdrDetailsScreenState extends State<FdrDetailsScreen> {
  @override
  void initState() {
    super.initState();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const LogoWidget(),
        backgroundColor: const Color(0xFF14233D),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF14233D), Color(0xFF1E3A5F)],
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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.account_balance,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'FDR Details',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'FDR No: ${widget.investment.fdrNo}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: widget.investment.statusColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.investment.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Investment Information Card
            _buildInfoCard(
              title: 'Investment Information',
              icon: Icons.account_balance,
              children: [
                _buildInfoRow('FDR Number', widget.investment.fdrNo, copyable: true),
                _buildInfoRow('Account Number', widget.investment.accountNo, copyable: true),
                _buildInfoRow('Plan Name', widget.investment.planName),
                _buildInfoRow('Interest Rate', widget.investment.interestRateText,
                  valueColor: Colors.green),
                _buildInfoRow('Status', widget.investment.status,
                  valueColor: widget.investment.statusColor),
                _buildInfoRow('Opened Date', widget.investment.openedAtText),
                if (widget.investment.maturityDate != null)
                  _buildInfoRow('Maturity Date', widget.investment.maturityDateText),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Amount Details Card
            _buildInfoCard(
              title: 'Amount Details',
              icon: Icons.euro,
              children: [
                _buildInfoRow('Principal Amount', widget.investment.amountText,
                  valueStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _buildInfoRow('Per Installment', widget.investment.perInstallmentText,
                  valueColor: Colors.blue),
                _buildInfoRow('Given Installments', '${widget.investment.givenInstallments}'),
                _buildInfoRow('Total Installments', '${widget.investment.totalInstallments}'),
                if (widget.investment.nextInstallment != null)
                  _buildInfoRow('Next Installment', widget.investment.nextInstallmentText,
                    valueColor: Colors.orange),
                const Divider(height: 20),
                _buildInfoRow('Profit Earned', widget.investment.profitText,
                  valueStyle: const TextStyle(
                    fontSize: 16, 
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  )),
                if (widget.investment.withdrawableAmount > 0)
                  _buildInfoRow('Withdrawable Amount', widget.investment.withdrawableAmountText,
                    valueStyle: const TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    )),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Actions Card
            _buildInfoCard(
              title: 'Actions',
              icon: Icons.settings,
              children: [
                const Text(
                  'Available actions for this FDR investment:',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _viewInstallments(),
                        icon: const Icon(Icons.receipt_long, size: 18),
                        label: const Text('View Installments'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue,
                          side: const BorderSide(color: Colors.blue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (widget.investment.isRunning)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showCloseFdrDialog(),
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('Close FDR'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Help Section
            _buildInfoCard(
              title: 'Need Help?',
              icon: Icons.help_outline,
              children: [
                const Text(
                  'If you have any questions about this FDR investment, please contact our support team.',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/support-email', arguments: {
                            'subject': 'Help with FDR ${widget.investment.fdrNo}',
                            'body': 'Hello Gio Money Support,\n\nI need help regarding FDR ${widget.investment.fdrNo}.',
                          });
                        },
                        icon: const Icon(Icons.support_agent, size: 18),
                        label: const Text('Contact Support'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue,
                          side: const BorderSide(color: Colors.blue),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
  
  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FA),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF14233D), size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
              ],
            ),
          ),
          // Card Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow(
    String label, 
    String value, {
    bool copyable = false,
    Color? valueColor,
    TextStyle? valueStyle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: valueStyle ?? TextStyle(
                      color: valueColor ?? Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (copyable) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _copyToClipboard(value, label),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.copy,
                        size: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _viewInstallments() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FdrInstallmentsScreen(investment: widget.investment),
      ),
    );
  }

  void _showCloseFdrDialog() {
    showDialog(
      context: context,
      builder: (context) => _FdrCloseDialog(investment: widget.investment),
    );
  }
}

// FDR Close Dialog
class _FdrCloseDialog extends StatefulWidget {
  final FdrInvestment investment;

  const _FdrCloseDialog({required this.investment});

  @override
  State<_FdrCloseDialog> createState() => _FdrCloseDialogState();
}

class _FdrCloseDialogState extends State<_FdrCloseDialog> {
  final _otpController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Close FDR'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Are you sure you want to close FDR ${widget.investment.fdrNo}?'),
          const SizedBox(height: 12),
          const Text(
            'Note: Closing your FDR before maturity may result in penalty charges.',
            style: TextStyle(
              color: Colors.orange,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _otpController,
            decoration: const InputDecoration(
              labelText: 'OTP Code',
              hintText: 'Enter OTP to confirm closure',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            maxLength: 6,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _processFdrClose,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('Close FDR', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Future<void> _processFdrClose() async {
    if (_otpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter OTP code'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.closeFdr(
        fdrId: widget.investment.id,
        otp: _otpController.text.trim(),
      );
      
      if (result['success']) {
        Navigator.pop(context); // Close dialog
        Navigator.pop(context); // Go back to list
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'FDR closed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to close FDR'),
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

// FDR Installments Screen
class FdrInstallmentsScreen extends StatefulWidget {
  final FdrInvestment investment;

  const FdrInstallmentsScreen({super.key, required this.investment});

  @override
  State<FdrInstallmentsScreen> createState() => _FdrInstallmentsScreenState();
}

class _FdrInstallmentsScreenState extends State<FdrInstallmentsScreen> {
  List<FdrInstallment> _installments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInstallments();
  }

  Future<void> _loadInstallments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ApiService.getFdrInstallments(widget.investment.fdrNo);
      
      if (result['success']) {
        final installmentsList = result['installments'] as List;
        setState(() {
          _installments = installmentsList.map((json) => FdrInstallment.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Failed to load installments';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Network error occurred';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const LogoWidget(),
        backgroundColor: const Color(0xFF14233D),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FDR Installments',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'FDR No: ${widget.investment.fdrNo}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              _errorMessage!,
                              style: TextStyle(color: Colors.grey.shade600),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadInstallments,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _installments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
                                const SizedBox(height: 16),
                                Text(
                                  'No installments found',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _installments.length,
                            itemBuilder: (context, index) {
                              final installment = _installments[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: installment.isPaid ? Colors.green : Colors.orange,
                                    child: Icon(
                                      installment.isPaid ? Icons.check : Icons.schedule,
                                      color: Colors.white,
                                    ),
                                  ),
                                  title: Text('Installment #${index + 1}'),
                                  subtitle: Text(
                                    installment.isPaid 
                                        ? 'Paid on ${installment.paidAtText}'
                                        : 'Due on ${installment.dueDateText}',
                                  ),
                                  trailing: Text(
                                    installment.amountText,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}