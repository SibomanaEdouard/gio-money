import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../services/api_service.dart';

class FdrPreviewScreen extends StatefulWidget {
  final String verificationId;

  const FdrPreviewScreen({super.key, required this.verificationId});

  @override
  State<FdrPreviewScreen> createState() => _FdrPreviewScreenState();
}

class _FdrPreviewScreenState extends State<FdrPreviewScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _preview;
  final TextEditingController _otpController = TextEditingController();
  bool _isConfirming = false;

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
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final res = await ApiService.getFdrPreview(widget.verificationId);
      if (res['success'] == true) {
        setState(() {
          _preview = res['preview'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = res['message'] ?? 'Failed to load FDR preview';
          _isLoading = false;
        });
      }
    } catch (_) {
      setState(() {
        _errorMessage = 'Network error occurred';
        _isLoading = false;
      });
    }
  }

  Future<void> _confirm() async {
    if (_otpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter OTP'), backgroundColor: Colors.orange),
      );
      return;
    }
    setState(() => _isConfirming = true);
    try {
      final res = await ApiService.confirmFdr(
        fdrId: widget.verificationId,
        otp: _otpController.text.trim(),
      );
      if (res['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'FDR confirmed successfully'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Failed to confirm FDR'), backgroundColor: Colors.red),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network error occurred'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isConfirming = false);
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
                      const SizedBox(height: 12),
                      Text(_errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _loadPreview, child: const Text('Retry')),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FDR Preview', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      if (_preview != null) ...[
                        _kv('Plan', (_preview!['plan']?['name'] ?? '').toString()),
                        _kv('Amount', (_preview!['amount'] ?? '').toString()),
                        _kv('Per Installment', (_preview!['per_installment'] ?? '').toString()),
                        _kv('Total Return', (_preview!['total_return'] ?? '').toString()),
                        _kv('Interest Amount', (_preview!['interest_amount'] ?? '').toString()),
                      ],
                      const SizedBox(height: 20),
                      TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'OTP',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isConfirming ? null : _confirm,
                          child: _isConfirming
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Confirm FDR'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(k, style: const TextStyle(color: Colors.grey))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

