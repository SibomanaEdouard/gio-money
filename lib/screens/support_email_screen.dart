import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/logo_widget.dart';

class SupportEmailScreen extends StatefulWidget {
  final String? prefillSubject;
  final String? prefillBody;

  const SupportEmailScreen({super.key, this.prefillSubject, this.prefillBody});

  @override
  State<SupportEmailScreen> createState() => _SupportEmailScreenState();
}

class _SupportEmailScreenState extends State<SupportEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _subjectController.text = widget.prefillSubject ?? '';
    _messageController.text = widget.prefillBody ?? '';
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSending = true);
    try {
      final String subject = Uri.encodeComponent(_subjectController.text.trim());
      final String body = Uri.encodeComponent(_messageController.text.trim());
      final Uri uri = Uri.parse('mailto:gio@gio.money?subject=$subject&body=$body');
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open email app'), backgroundColor: Colors.red),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to start email composer'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Help & Support', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text('Send us a message and we\'ll get back to you by email.'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Subject is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _messageController,
                minLines: 6,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Message',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Message is required' : null,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSending ? null : _sendEmail,
                  icon: const Icon(Icons.email),
                  label: _isSending
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Send Email'),
                ),
              ),
              const SizedBox(height: 8),
              const Text('We will send your message to gio@gio.money using your default email app.'),
            ],
          ),
        ),
      ),
    );
  }
}

