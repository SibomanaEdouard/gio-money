import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../models/withdraw_models.dart';

class WithdrawPreviewScreen extends StatefulWidget {
  final Map<String, dynamic> withdrawData;
  final WithdrawMethod withdrawMethod;
  final double amount;
  final AuthMode authMode;

  const WithdrawPreviewScreen({
    super.key,
    required this.withdrawData,
    required this.withdrawMethod,
    required this.amount,
    required this.authMode,
  });

  @override
  State<WithdrawPreviewScreen> createState() => _WithdrawPreviewScreenState();
}

class _WithdrawPreviewScreenState extends State<WithdrawPreviewScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _otpController = TextEditingController();
  
  bool _isLoading = false;
  bool _otpSent = false;
  WithdrawPreview? _preview;

  String get trackId {
    return widget.withdrawData['track_id']?.toString() ?? 
           widget.withdrawData['data']?['track']?.toString() ?? '';
  }

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _loadPreview() async {
    if (trackId.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    try {
      final result = await ApiService.getWithdrawPreview(trackId);
      if (result['success'] && result['preview'] != null) {
        setState(() {
          _preview = WithdrawPreview.fromJson(result);
          _otpSent = true; // Assume OTP is sent when preview is loaded
        });
      } else {
        _showErrorSnackBar(result['message'] ?? 'Failed to load withdrawal preview');
      }
    } catch (e) {
      _showErrorSnackBar('Error loading preview: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmWithdraw() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty) {
      _showErrorSnackBar('Please enter the OTP code');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.confirmWithdraw(
        trxId: trackId,
        otp: otp,
      );

      if (result['success']) {
        _showSuccessSnackBar('Withdrawal confirmed successfully!');
        // Return to withdraw screen with success
        Navigator.of(context).pop(true);
      } else {
        _showErrorSnackBar(result['message'] ?? 'Failed to confirm withdrawal');
      }
    } catch (e) {
      _showErrorSnackBar('Error confirming withdrawal: $e');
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
          const HeaderImageTitle(title: 'Withdraw Preview'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  
                  // Preview Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Text(
                            'Withdrawal Summary',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          if (_isLoading && _preview == null)
                            const Center(child: CircularProgressIndicator())
                          else
                            _buildSummaryDetails(),
                          
                          const SizedBox(height: 32),
                          
                          // OTP Section
                          if (_otpSent) ...[
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blue.shade200),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.security, color: Colors.blue.shade700),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Verification Required',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'We have sent a verification code to your ${widget.authMode.displayName.toLowerCase()}. Please enter the code below to confirm your withdrawal.',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _otpController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(6),
                                    ],
                                    decoration: InputDecoration(
                                      labelText: 'Enter OTP Code',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // Confirm Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _confirmWithdraw,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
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
                                        'Confirm Withdrawal',
                                        style: TextStyle(fontSize: 16),
                                      ),
                              ),
                            ),
                          ] else ...[
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            const Text('Sending verification code...'),
                          ],
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Back button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF14233D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryDetails() {
    final charge = widget.withdrawData['charge'] ?? 0.0;
    final receivable = widget.withdrawData['receivable'] ?? (widget.amount - charge);
    
    return Column(
      children: [
        _buildDetailRow('Method', widget.withdrawMethod.name),
        _buildDetailRow('Amount', '${widget.amount.toStringAsFixed(2)} EUR'),
        _buildDetailRow('Processing Charge', '${charge.toStringAsFixed(2)} EUR'),
        _buildDetailRow('Receivable Amount', '${receivable.toStringAsFixed(2)} EUR'),
        _buildDetailRow('Authorization Mode', widget.authMode.displayName),
        if (trackId.isNotEmpty)
          _buildDetailRow('Transaction ID', trackId),
        if (_preview != null) ...[
          _buildDetailRow('Conversion Rate', _preview!.conversionRate),
          _buildDetailRow('Currency', _preview!.currency),
        ],
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}