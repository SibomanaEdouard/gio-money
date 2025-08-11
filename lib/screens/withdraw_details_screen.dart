import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/withdraw_models.dart';
import '../widgets/logo_widget.dart';
import '../services/api_service.dart';

class WithdrawDetailsScreen extends StatefulWidget {
  final WithdrawHistory withdraw;

  const WithdrawDetailsScreen({super.key, required this.withdraw});

  @override
  State<WithdrawDetailsScreen> createState() => _WithdrawDetailsScreenState();
}

class _WithdrawDetailsScreenState extends State<WithdrawDetailsScreen> {
  bool _isLoadingAdditionalInfo = false;
  Map<String, dynamic>? _additionalInfo;

  @override
  void initState() {
    super.initState();
    _loadAdditionalInfo();
  }

  Future<void> _loadAdditionalInfo() async {
    setState(() => _isLoadingAdditionalInfo = true);
    
    try {
      // Try to get additional withdrawal information if available
      final result = await ApiService.getWithdrawDetails(widget.withdraw.trxId);
      
      if (result['success'] && result['details'] != null) {
        setState(() {
          _additionalInfo = result['details'];
          _isLoadingAdditionalInfo = false;
        });
      } else {
        // If API doesn't exist or fails, just work with existing data
        setState(() => _isLoadingAdditionalInfo = false);
      }
    } catch (e) {
      // API might not exist, continue with existing data
      setState(() => _isLoadingAdditionalInfo = false);
    }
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
                          Icons.account_balance_wallet,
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
                              'Withdrawal Details',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Transaction ID: ${widget.withdraw.trxId}',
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
                          color: widget.withdraw.statusColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.withdraw.statusText,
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
            
            // Transaction Information Card
            _buildInfoCard(
              title: 'Transaction Information',
              icon: Icons.receipt_long,
              children: [
                _buildInfoRow('Transaction ID', widget.withdraw.trxId, copyable: true),
                _buildInfoRow('Account Number', widget.withdraw.accountNumber, copyable: true),
                _buildInfoRow('Payment Method', widget.withdraw.method),
                _buildInfoRow('Date & Time', widget.withdraw.initiatedAt),
                _buildInfoRow('Status', widget.withdraw.statusText, 
                  valueColor: widget.withdraw.statusColor),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Amount Details Card
            _buildInfoCard(
              title: 'Amount Details',
              icon: Icons.euro,
              children: [
                _buildInfoRow('Requested Amount', '${widget.withdraw.amount.toStringAsFixed(2)} EUR',
                  valueStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _buildInfoRow('Processing Charge', '${widget.withdraw.charge.toStringAsFixed(2)} EUR',
                  valueColor: Colors.orange),
                if (widget.withdraw.rate != null && widget.withdraw.rate! != 1.0)
                  _buildInfoRow('Exchange Rate', '${widget.withdraw.rate!.toStringAsFixed(4)}'),
                if (widget.withdraw.finalAmount != null && widget.withdraw.finalAmount! > 0)
                  _buildInfoRow('Final Amount', '${widget.withdraw.finalAmount!.toStringAsFixed(2)} ${widget.withdraw.currency ?? 'EUR'}',
                    valueStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const Divider(height: 20),
                _buildInfoRow('Net Amount', '${widget.withdraw.afterCharge.toStringAsFixed(2)} EUR',
                  valueStyle: const TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  )),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Additional Information Card
            if (widget.withdraw.remarks?.isNotEmpty == true || 
                widget.withdraw.details?.isNotEmpty == true ||
                widget.withdraw.withdrawInformation != null ||
                _additionalInfo != null)
              _buildInfoCard(
                title: 'Additional Information',
                icon: Icons.info_outline,
                children: [
                  if (widget.withdraw.details?.isNotEmpty == true)
                    _buildInfoRow('Details', widget.withdraw.details!),
                  if (widget.withdraw.remarks?.isNotEmpty == true)
                    _buildInfoRow('Admin Note', widget.withdraw.remarks!,
                      valueStyle: const TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.orange,
                      )),
                  if (widget.withdraw.withdrawInformation != null) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Withdrawal Information:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.withdraw.withdrawInformation!.entries.map((entry) =>
                      _buildInfoRow(entry.key.replaceAll('_', ' ').toUpperCase(), 
                        entry.value?.toString() ?? 'N/A')),
                  ],
                  if (_additionalInfo != null && _additionalInfo!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Additional Details:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._additionalInfo!.entries.map((entry) =>
                      _buildInfoRow(entry.key.replaceAll('_', ' ').toUpperCase(), 
                        entry.value?.toString() ?? 'N/A')),
                  ],
                  if (_isLoadingAdditionalInfo)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Loading additional details...'),
                          ],
                        ),
                      ),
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
                  'If you have any questions about this withdrawal, please contact our support team.',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/support-email', arguments: {
                            'subject': 'Help with Withdrawal ${widget.withdraw.trxId}',
                            'body': 'Hello Gio Money Support,\n\nI need help regarding withdrawal ${widget.withdraw.trxId}.',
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
}