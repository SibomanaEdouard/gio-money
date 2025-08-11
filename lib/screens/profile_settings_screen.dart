import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../widgets/about_us_footer.dart';
import '../widgets/logo_widget.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;

// Attachment value object for support ticket uploads
class _Attachment {
  final String name;
  final Uint8List bytes;
  const _Attachment(this.name, this.bytes);
}

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  String selectedTab = 'Profile';
  File? _selectedImage;
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  final ImagePicker _picker = ImagePicker();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // Transaction data
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoadingTransactions = false;
  String? _transactionError;
  
  // Form controllers
  final TextEditingController _usernameController = TextEditingController(text: 'crkpeter');
  final TextEditingController _emailController = TextEditingController(text: 'peterwilton003@gmail.com');
  final TextEditingController _mobileController = TextEditingController(text: '+602504430');
  final TextEditingController _countryController = TextEditingController(text: 'Spain');
  final TextEditingController _firstNameController = TextEditingController(text: 'Pedro Maria');
  final TextEditingController _lastNameController = TextEditingController(text: 'Aliseda Cerrato');
  final TextEditingController _stateController = TextEditingController(text: 'BADAJOZ');
  final TextEditingController _cityController = TextEditingController(text: 'Guareña');
  final TextEditingController _zipCodeController = TextEditingController(text: '06470');
  final TextEditingController _addressController = TextEditingController(text: 'Calle Pajares 22');

  // Referrals state
  bool _loadingReferrals = false;
  String? _referralError;
  List<Map<String, dynamic>> _referrals = [];

  // User extras for image upload
  String _username = '';
  String _countryCode = '';
  String _countryName = '';
  String _mobileCode = '';
  String _mobile = '';
  String? _profileImageFileName;
  bool _isUploadingImage = false;

  final List<String> tabs = [
    'Profile',
    'Referral',
    'Virtual Cards',
    'Transactions',
    'Support Tickets',
    '2FA Security',
    'Change Password',
  ];

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
    _fetchReferrals();
    _loadUserInfo();
  }

  Future<void> _fetchTransactions() async {
    setState(() {
      _isLoadingTransactions = true;
      _transactionError = null;
    });

    try {
      final result = await ApiService.getTransactions();
      
      if (result['success']) {
        setState(() {
          _transactions = List<Map<String, dynamic>>.from(result['transactions']);
          _isLoadingTransactions = false;
        });
        print('Fetched ${_transactions.length} transactions');
      } else {
        setState(() {
          _isLoadingTransactions = false;
        });
        
        // Handle verification required error
        if (result['error'] == 'verification_required') {
          _transactionError = 'Account verification required';
          // Show toast message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result['message'] ?? 'You need to verify your account first. Please logout and re-login'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 5),
                action: SnackBarAction(
                  label: 'Logout',
                  textColor: Colors.white,
                  onPressed: () {
                    // TODO: Implement logout functionality
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
              ),
            );
          }
        } else {
          _transactionError = result['message'] ?? 'Failed to fetch transactions';
        }
      }
    } catch (e) {
      setState(() {
        _transactionError = 'An error occurred while fetching transactions';
        _isLoadingTransactions = false;
      });
      print('Error fetching transactions: $e');
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (image == null) return;
    if (kIsWeb) {
      final bytes = await image.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = image.name;
        _selectedImage = null;
      });
    } else {
      setState(() {
        _selectedImage = File(image.path);
        _selectedImageBytes = null;
        _selectedImageName = null;
      });
    }
    await _uploadProfileImage();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _countryController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFF14233D),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const LogoWidget(),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
          ),
        ],
      ),
      endDrawer: const MainDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeroSection(),
            _buildTabsSection(),
            if (selectedTab == 'Profile') _buildProfileForm(),
            if (selectedTab == 'Referral') _buildReferralContent(),
            if (selectedTab == 'Virtual Cards') _buildVirtualCardsContent(),
            if (selectedTab == 'Transactions') _buildTransactionsContent(),
            if (selectedTab == '2FA Security') _build2FASecurityContent(),
            if (selectedTab == 'Support Tickets') _buildSupportTicketsContent(),
            if (selectedTab == 'Change Password') _buildChangePasswordContent(),
            const AboutUsFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/building_hero.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.3),
              Colors.black.withOpacity(0.7),
            ],
          ),
        ),
        child: Center(
          child: Text(
            selectedTab == 'Referral' ? 'My referred Users' : 
            selectedTab == 'Virtual Cards' ? 'Virtual Cards' : 
            selectedTab == 'Transactions' ? 'Transactions' : 
            selectedTab == '2FA Security' ? '2FA Security' : 
            selectedTab == 'Support Tickets' ? 'Support Tickets' : 
            selectedTab == 'Change Password' ? 'Change Password' : 'Profile Setting',
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildTabsSection() {
    return Container(
      color: const Color(0xFF14233D),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: tabs.map((tab) => _buildTab(tab)).toList(),
        ),
      ),
    );
  }

  Widget _buildTab(String tabName) {
    bool isSelected = selectedTab == tabName;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = tabName;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00A3F5) : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          tabName,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF00A3F5),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile Information',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),
          // Mobile layout: Single column
          Column(
            children: [
              _buildLeftColumn(),
              const SizedBox(height: 20),
              _buildRightColumn(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReferralContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Referred Users',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),
          if (_loadingReferrals)
            const Center(child: CircularProgressIndicator())
          else if (_referralError != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border.all(color: Colors.red.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_referralError!, style: TextStyle(color: Colors.red.shade700)),
            )
          else
            _buildReferralTable(),
        ],
      ),
    );
  }

  Widget _buildReferralTable() {
    if (_referrals.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
          child: const Column(
          children: [
            Icon(
              Icons.arrow_downward,
              size: 40,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
               'No referred user found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        dataTextStyle: const TextStyle(
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        columns: const [
          DataColumn(label: Text('Name')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Joined Date')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Bonus')),
        ],
        rows: _referrals.map((referral) => DataRow(
          cells: [
            DataCell(Text(referral['name']?.toString() ?? '')),
            DataCell(Text(referral['email']?.toString() ?? '')),
            DataCell(Text(referral['date']?.toString() ?? '')),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (referral['status']?.toString().toLowerCase() == 'active') 
                      ? Colors.green.shade100 
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  referral['status']?.toString() ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: (referral['status']?.toString().toLowerCase() == 'active') 
                        ? Colors.green.shade700 
                        : Colors.orange.shade700,
                  ),
                ),
              ),
            ),
            DataCell(Text(referral['bonus']?.toString() ?? '€0', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00A3F5)))),
          ],
        )).toList(),
      ),
    );
  }

  Future<void> _fetchReferrals() async {
    setState(() {
      _loadingReferrals = true;
      _referralError = null;
    });
    final res = await ApiService.getReferees();
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _referrals = List<Map<String, dynamic>>.from(res['referees'] ?? []);
        _loadingReferrals = false;
      });
    } else {
      setState(() {
        _referralError = res['message'] ?? 'Unable to load referred users';
        _loadingReferrals = false;
      });
    }
  }

  Widget _buildLeftColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF14233D))),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: double.infinity,
                  height: 180,
                  child: _selectedImageBytes != null
                      ? Image.memory(_selectedImageBytes!, fit: BoxFit.cover)
                      : _selectedImage != null
                          ? Image.file(_selectedImage!, fit: BoxFit.cover)
                          : (_profileImageFileName != null && _profileImageFileName!.isNotEmpty)
                              ? Image.network('https://gio.money/assets/images/user/${_profileImageFileName!}', fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 60, color: Color(0xFF00A3F5)))
                              : const Icon(Icons.person, size: 60, color: Color(0xFF00A3F5)),
                ),
              ),
              const SizedBox(height: 12),
              _kv('Username', _usernameController.text),
              _kv('Email', _emailController.text),
              _kv('Mobile', _mobileController.text),
              _kv('Country', _countryController.text),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildFormField('Username', _usernameController),
        _buildFormField('Email', _emailController),
        _buildFormField('Mobile', _mobileController),
        _buildFormField('Country', _countryController),
      ],
    );
  }

  Widget _buildRightColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFormField('First Name*', _firstNameController),
        _buildFormField('Last Name*', _lastNameController),
        _buildDropdownField('Default Currency', 'EUR'),
        _buildFormField('State', _stateController),
        _buildFormField('City', _cityController),
        _buildFormField('Zip Code', _zipCodeController),
        _buildFormField('Address', _addressController),
        const SizedBox(height: 20),
        _buildImageUploadSection(),
        const SizedBox(height: 30),
         SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _submitProfileUpdate,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A3F5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Submit',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _loadUserInfo() async {
    final res = await ApiService.getUserInfo();
    if (!mounted) return;
    if (res['success'] == true) {
      final user = (res['data']?['user']) ?? res['data'];
      setState(() {
        _usernameController.text = user['username']?.toString() ?? _usernameController.text;
        _emailController.text = user['email']?.toString() ?? _emailController.text;
        _mobileController.text = user['mobile']?.toString() ?? _mobileController.text;
        _countryController.text = user['country_name']?.toString() ?? _countryController.text;
        _firstNameController.text = user['firstname']?.toString() ?? _firstNameController.text;
        _lastNameController.text = user['lastname']?.toString() ?? _lastNameController.text;
        _stateController.text = user['state']?.toString() ?? _stateController.text;
        _cityController.text = user['city']?.toString() ?? _cityController.text;
        _zipCodeController.text = user['zip']?.toString() ?? _zipCodeController.text;
        _addressController.text = user['address']?.toString() ?? _addressController.text;
        _username = user['username']?.toString() ?? '';
        _countryCode = user['country_code']?.toString() ?? '';
        _countryName = user['country_name']?.toString() ?? '';
        _mobileCode = user['dial_code']?.toString() ?? user['mobile_code']?.toString() ?? '';
        _mobile = user['mobile']?.toString() ?? '';
        _profileImageFileName = user['image']?.toString();
      });
    }
  }

  Future<void> _uploadProfileImage() async {
    if (_selectedImage == null && _selectedImageBytes == null) return;
    setState(() => _isUploadingImage = true);
    final res = await ApiService.completeProfile(
      username: _username.isNotEmpty ? _username : _usernameController.text,
      countryCode: _countryCode.isNotEmpty ? _countryCode : 'ES',
      country: _countryName.isNotEmpty ? _countryName : _countryController.text,
      mobileCode: _mobileCode.isNotEmpty ? _mobileCode : '',
      mobile: _mobile.isNotEmpty ? _mobile : _mobileController.text,
      address: _addressController.text,
      city: _cityController.text,
      state: _stateController.text,
      zip: _zipCodeController.text,
      image: _selectedImage,
      imageBytes: _selectedImageBytes,
      imageFileName: _selectedImageName,
    );
    if (!mounted) return;
    setState(() => _isUploadingImage = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? (res['success'] == true ? 'Photo updated' : 'Failed to update photo')),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
      ),
    );
    if (res['success'] == true) {
      await _loadUserInfo();
    }
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: Colors.grey.shade600))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF14233D))),
        ],
      ),
    );
  }

  Future<void> _submitProfileUpdate() async {
    final res = await ApiService.updateProfile(
      firstname: _firstNameController.text.trim(),
      lastname: _lastNameController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      zip: _zipCodeController.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res['message'] ?? (res['success'] == true ? 'Profile updated' : 'Failed to update profile')),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
      ),
    );
    if (res['success'] == true) {
      await _loadUserInfo();
    }
  }

  Widget _buildFormField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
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
                borderSide: const BorderSide(color: Color(0xFF00A3F5), width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF14233D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF14233D),
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF14233D),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Image',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF14233D),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              ElevatedButton.icon(
                onPressed: _isUploadingImage ? null : _pickImage,
                icon: const Icon(Icons.upload_file),
                label: const Text('Choose File'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A3F5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _selectedImageName ?? (_selectedImage != null ? _selectedImage!.path.split('/').last : 'No file chosen'),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              if (_isUploadingImage)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(),
                ),
              const SizedBox(height: 10),
              const Text(
                'For optimal results, please upload an image with a 3.5:3 aspect ratio, which will be resized to 350x300 pixels.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVirtualCardsContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'My Virtual Cards',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'All',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF14233D),
                      size: 16,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  // Handle New Card button
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('New Virtual Card requested!'),
                      backgroundColor: Color(0xFF00A3F5),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A3F5),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  '+ New Card',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildVirtualCardsTable(),
        ],
      ),
    );
  }

  Widget _buildVirtualCardsTable() {
    // Sample virtual card data
    final List<Map<String, String>> virtualCards = [
      {
        'cardNumber': '**** 1234',
        'type': 'Debit',
        'balance': '€1,234.56',
        'status': 'Active',
        'lastTransaction': '2023-12-20',
      },
      {
        'cardNumber': '**** 5678',
        'type': 'Credit',
        'balance': '€500.00',
        'status': 'Inactive',
        'lastTransaction': '2023-12-15',
      },
      {
        'cardNumber': '**** 9012',
        'type': 'Debit',
        'balance': '€789.00',
        'status': 'Active',
        'lastTransaction': '2023-12-10',
      },
    ];

    if (virtualCards.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.credit_card_off,
              size: 40,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No virtual card found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        dataTextStyle: const TextStyle(
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        columns: const [
          DataColumn(label: Text('Card Number')),
          DataColumn(label: Text('Type')),
          DataColumn(label: Text('Balance')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Last Transaction')),
        ],
        rows: virtualCards.map((card) => DataRow(
          cells: [
            DataCell(Text(card['cardNumber']!)),
            DataCell(Text(card['type']!)),
            DataCell(Text(card['balance']!)),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: card['status'] == 'Active' 
                      ? Colors.green.shade100 
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  card['status']!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: card['status'] == 'Active' 
                        ? Colors.green.shade700 
                        : Colors.orange.shade700,
                  ),
                ),
              ),
            ),
            DataCell(Text(card['lastTransaction']!)),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildTransactionsContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
            'My Transactions',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
                ),
              ),
              IconButton(
                onPressed: _fetchTransactions,
                icon: const Icon(Icons.refresh, color: Color(0xFF00A3F5)),
                tooltip: 'Refresh Transactions',
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildTransactionsFilters(),
          const SizedBox(height: 20),
          _buildTransactionsTable(),
        ],
      ),
    );
  }

  Widget _buildTransactionsFilters() {
    return Column(
      children: [
        // Filter section
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildFilterDropdown('Date', 'Start Date - End Date'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFilterDropdown('Type', 'All'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildFilterDropdown('Remark', 'Any'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFilterDropdown('Account', 'All Accounts'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Handle filter application
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Filters applied!'),
                        backgroundColor: Color(0xFF00A3F5),
                      ),
                    );
                  },
                  icon: const Icon(Icons.filter_list, color: Colors.white),
                  label: const Text('Apply Filter'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A3F5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Search section
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Color(0xFF14233D), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          hintText: 'TRX No.',
                          border: InputBorder.none,
                          hintStyle: TextStyle(color: Colors.grey),
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF14233D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterDropdown(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF14233D),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF14233D),
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                color: Color(0xFF14233D),
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsTable() {
    if (_isLoadingTransactions) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_transactionError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(
                _transactionError == 'Account verification required' 
                    ? Icons.verified_user 
                    : Icons.error_outline,
                size: 48,
                color: _transactionError == 'Account verification required' 
                    ? Colors.orange 
                    : Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                _transactionError!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: _transactionError == 'Account verification required' 
                      ? Colors.orange.shade700 
                      : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_transactionError == 'Account verification required') ...[
                const SizedBox(height: 8),
                const Text(
                  'Please verify your account to view transactions',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchTransactions,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A3F5),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_transactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.receipt_long,
              size: 40,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No transactions found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        dataTextStyle: const TextStyle(
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        columns: const [
            DataColumn(label: Text('Account No.')),
            DataColumn(label: Text('TRX No.')),
            DataColumn(label: Text('Time')),
          DataColumn(label: Text('Amount')),
            DataColumn(label: Text('Charge')),
            DataColumn(label: Text('Post Balance')),
            DataColumn(label: Text('Details')),
        ],
          rows: _transactions.map((transaction) => DataRow(
          cells: [
              DataCell(Text(transaction['bank_account_id']?.toString() ?? 'N/A')),
              DataCell(Text('#${transaction['trx'] ?? 'N/A'}')),
              DataCell(Text(_formatTime(transaction['created_at']))),
            DataCell(
                Text(
                  '${transaction['trx_type'] == '+' ? '+' : '-'} €${_formatAmount(transaction['amount'])}',
                  style: TextStyle(
                    color: transaction['trx_type'] == '+' ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              DataCell(Text('€${_formatAmount(transaction['charge'])}')),
              DataCell(Text('€${_formatAmount(transaction['post_balance'])}')),
              DataCell(Text(transaction['details'] ?? 'N/A')),
          ],
        )).toList(),
      ),
    );
  }

  String _formatTime(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return '0.00';
    final numAmount = double.tryParse(amount.toString()) ?? 0.0;
    return numAmount.toStringAsFixed(2);
  }

  

  Widget _build2FASecurityContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey.shade50,
      child: Column(
        children: [
          // Add Your Account Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add Your Account',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Use the QR code or setup key on your Google Authenticator app to add your account.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                // QR Code placeholder
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.qr_code,
                          size: 80,
                          color: Color(0xFF00A3F5),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'QR Code',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF14233D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Setup Key
                const Text(
                  'Setup Key',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'MHQ3LKASFFJBLAGL',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'monospace',
                            color: Color(0xFF14233D),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Setup key copied!'),
                              backgroundColor: Color(0xFF00A3F5),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy, color: Color(0xFF00A3F5)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Help section
                const Text(
                  'Help',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Google Authenticator is a free app that generates 2FA codes. Download it from your app store.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Download Google Authenticator',
                    style: TextStyle(
                      color: Color(0xFF00A3F5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Enable 2FA Security Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enable 2FA Security',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Google Authenticator OTP *',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14233D),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  decoration: InputDecoration(
                    hintText: 'Enter 6-digit OTP code',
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
                      borderSide: const BorderSide(color: Color(0xFF00A3F5), width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF14233D),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('2FA Security enabled successfully!'),
                          backgroundColor: Color(0xFF00A3F5),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A3F5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Submit',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportTicketsContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Support Tickets',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),
          _buildSupportTicketsTable(),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showOpenTicketDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A3F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Open New Ticket',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showOpenTicketDialog() async {
    final subjectCtrl = TextEditingController();
    final messageCtrl = TextEditingController();
    String priority = 'High';
    final List<_Attachment> attachments = [];

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Open Ticket'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: subjectCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Subject *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: priority,
                      items: const [
                        DropdownMenuItem(value: 'High', child: Text('High')),
                        DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                        DropdownMenuItem(value: 'Low', child: Text('Low')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Priority *',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(() => priority = v ?? 'High'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: messageCtrl,
                      minLines: 4,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Message *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in attachments)
                          Chip(
                            label: Text(a.name),
                            onDeleted: () => setState(() => attachments.remove(a)),
                          ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            // Use ImagePicker for simplicity (allows images); for other file types we’d use file_picker
                        final picker = ImagePicker();
                            final picked = await picker.pickMultiImage();
                            if (picked.isNotEmpty) {
                              for (final x in picked) {
                                final bytes = await x.readAsBytes();
                                attachments.add(_Attachment(x.name, bytes));
                              }
                              setState(() {});
                            }
                          },
                          icon: const Icon(Icons.attach_file),
                          label: const Text('+ Add Attachment'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text('Max 5 files, up to 20MB total. Allowed: jpg, jpeg, png, pdf, doc, docx', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (subjectCtrl.text.trim().isEmpty || messageCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Subject and Message are required')));
                    return;
                  }
                  Navigator.pop(context);
                  final apiRes = await ApiService.openSupportTicket(
                    subject: subjectCtrl.text.trim(),
                    priority: priority,
                    message: messageCtrl.text.trim(),
                  );
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(apiRes['message'] ?? (apiRes['success'] == true ? 'Ticket submitted' : 'Unable to submit ticket')),
                      backgroundColor: apiRes['success'] == true ? Colors.green : Colors.orange,
                      duration: const Duration(seconds: 4),
                    ),
                  );
                },
                child: const Text('Submit'),
              ),
            ],
          );
        });
      },
    );
  }

  // NOTE: _Attachment is defined as a top-level class at the top of this file

  Widget _buildSupportTicketsTable() {
    // Sample support ticket data
    final List<Map<String, String>> tickets = [
      {
        'id': 'TICKET-001',
        'subject': 'Account Access Issue',
        'status': 'Open',
        'lastActivity': '2023-12-25',
        'priority': 'High',
      },
      {
        'id': 'TICKET-002',
        'subject': 'Virtual Card Not Working',
        'status': 'Closed',
        'lastActivity': '2023-12-20',
        'priority': 'Medium',
      },
      {
        'id': 'TICKET-003',
        'subject': 'Transaction Discrepancy',
        'status': 'Open',
        'lastActivity': '2023-12-15',
        'priority': 'Low',
      },
    ];

    if (tickets.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.support_agent,
              size: 40,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No support tickets found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        dataTextStyle: const TextStyle(
          color: Color(0xFF14233D),
          fontSize: 14,
        ),
        columns: const [
          DataColumn(label: Text('Ticket ID')),
          DataColumn(label: Text('Subject')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Last Activity')),
          DataColumn(label: Text('Priority')),
        ],
        rows: tickets.map((ticket) => DataRow(
          cells: [
            DataCell(Text(ticket['id']!)),
            DataCell(Text(ticket['subject']!)),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ticket['status'] == 'Open' 
                      ? Colors.red.shade100 
                      : Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  ticket['status']!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: ticket['status'] == 'Open' 
                        ? Colors.red.shade700 
                        : Colors.green.shade700,
                  ),
                ),
              ),
            ),
            DataCell(Text(ticket['lastActivity']!)),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ticket['priority'] == 'High' 
                      ? Colors.red.shade100 
                      : Colors.yellow.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  ticket['priority']!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: ticket['priority'] == 'High' 
                        ? Colors.red.shade700 
                        : Colors.yellow.shade700,
                  ),
                ),
              ),
            ),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildChangePasswordContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Change Password',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),
          _buildChangePasswordForm(),
        ],
      ),
    );
  }

  Widget _buildChangePasswordForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Change Your Password',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 20),
          _buildPasswordField('Current Password*', 'Enter your current password'),
          const SizedBox(height: 16),
          _buildPasswordField('New Password*', 'Enter your new password'),
          const SizedBox(height: 16),
          _buildPasswordField('Confirm Password*', 'Confirm your new password'),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Handle password change
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password changed successfully!'),
                    backgroundColor: Color(0xFF00A3F5),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A3F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Change Password',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(String label, String hint) {
    return Column(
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
          obscureText: true,
          decoration: InputDecoration(
            hintText: hint,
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
              borderSide: const BorderSide(color: Color(0xFF00A3F5), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            suffixIcon: const Icon(
              Icons.lock_outline,
              color: Color(0xFF14233D),
            ),
          ),
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF14233D),
          ),
        ),
      ],
    );
  }
} 