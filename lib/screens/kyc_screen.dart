import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../widgets/logo_widget.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class KYCScreen extends StatefulWidget {
  const KYCScreen({super.key});

  @override
  State<KYCScreen> createState() => _KYCScreenState();
}

class _KYCScreenState extends State<KYCScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _documentTypeController = TextEditingController();
  final TextEditingController _documentNumberController = TextEditingController();
  
  File? _frontImage;
  File? _backImage;
  bool _isLoading = false;
  bool _isSubmitted = false;
  String _kycStatus = 'pending';
  
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _checkKYCStatus();
  }

  Future<void> _checkKYCStatus() async {
    try {
      // Check user info for KYC status
      final userInfo = await ApiService.getUserInfo();
      if (userInfo['success'] == true) {
        setState(() {
          _kycStatus = userInfo['data']['kyc_status'] ?? 'pending';
          _isSubmitted = _kycStatus != 'pending';
        });
      }
    } catch (e) {
      print('Error checking KYC status: $e');
    }
  }

  Future<void> _pickImage(bool isFront) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (isFront) {
          _frontImage = File(image.path);
        } else {
          _backImage = File(image.path);
        }
      });
    }
  }

  Future<void> _submitKYC() async {
    if (!_formKey.currentState!.validate()) return;
    if (_frontImage == null || _backImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload both front and back images')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiService.submitKYC(
        documentType: _documentTypeController.text,
        documentNumber: _documentNumberController.text,
        frontImage: _frontImage!,
        backImage: _backImage!,
      );

      if (result['success'] == true) {
        setState(() {
          _isSubmitted = true;
          _kycStatus = 'pending';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('KYC submitted successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Submission failed')),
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
      ),
      endDrawer: const MainDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Know Your Customer (KYC)',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14233D),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Complete your KYC verification to access all banking features',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),

            if (_isSubmitted) _buildStatusCard(),
            if (!_isSubmitted) _buildKYCForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (_kycStatus) {
      case 'approved':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'KYC Approved';
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusText = 'KYC Rejected';
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        statusText = 'KYC Under Review';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(statusIcon, color: statusColor, size: 48),
          const SizedBox(height: 15),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _kycStatus == 'approved'
                ? 'Your identity has been verified successfully.'
                : _kycStatus == 'rejected'
                    ? 'Please contact support for more information.'
                    : 'Your documents are being reviewed. This may take 1-3 business days.',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildKYCForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Document Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),

          // Document Type
          DropdownButtonFormField<String>(
            value: _documentTypeController.text.isEmpty ? null : _documentTypeController.text,
            decoration: const InputDecoration(
              labelText: 'Document Type',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.description),
            ),
            items: const [
              DropdownMenuItem(value: 'passport', child: Text('Passport')),
              DropdownMenuItem(value: 'national_id', child: Text('National ID')),
              DropdownMenuItem(value: 'driving_license', child: Text('Driving License')),
            ],
            onChanged: (value) => _documentTypeController.text = value ?? '',
            validator: (value) => value?.isEmpty == true ? 'Please select document type' : null,
          ),
          const SizedBox(height: 16),

          // Document Number
          TextFormField(
            controller: _documentNumberController,
            decoration: const InputDecoration(
              labelText: 'Document Number',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.numbers),
            ),
            validator: (value) => value?.isEmpty == true ? 'Please enter document number' : null,
          ),
          const SizedBox(height: 30),

          // Image Upload Section
          const Text(
            'Document Images',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),

          // Front Image
          _buildImageUpload('Front Side', _frontImage, () => _pickImage(true)),
          const SizedBox(height: 16),

          // Back Image
          _buildImageUpload('Back Side', _backImage, () => _pickImage(false)),
          const SizedBox(height: 30),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitKYC,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A3F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Submit KYC',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUpload(String label, File? image, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        child: image == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_upload, size: 40, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    'Upload $label',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              )
            : Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white, size: 16),
                        onPressed: () {
                          setState(() {
                            if (label.contains('Front')) {
                              _frontImage = null;
                            } else {
                              _backImage = null;
                            }
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _documentTypeController.dispose();
    _documentNumberController.dispose();
    super.dispose();
  }
}