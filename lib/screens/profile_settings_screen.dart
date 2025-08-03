import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../widgets/about_us_footer.dart';
import '../widgets/logo_widget.dart';
import '../widgets/main_drawer.dart';
import '../services/api_service.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  String selectedTab = 'Profile';
  File? _selectedImage;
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
          _transactions = List<Map<String, dynamic>>.from(result['data']);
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
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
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
          _buildReferralTable(),
        ],
      ),
    );
  }

  Widget _buildReferralTable() {
    // Sample referral data
    final List<Map<String, String>> referrals = [
      {
        'name': 'John Smith',
        'email': 'john.smith@email.com',
        'date': '2025-01-15',
        'status': 'Active',
        'bonus': '€50.00',
      },
      {
        'name': 'Maria Garcia',
        'email': 'maria.garcia@email.com',
        'date': '2025-01-10',
        'status': 'Pending',
        'bonus': '€25.00',
      },
      {
        'name': 'David Johnson',
        'email': 'david.johnson@email.com',
        'date': '2025-01-05',
        'status': 'Active',
        'bonus': '€75.00',
      },
    ];

    if (referrals.isEmpty) {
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
              'No user found',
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
        rows: referrals.map((referral) => DataRow(
          cells: [
            DataCell(Text(referral['name']!)),
            DataCell(Text(referral['email']!)),
            DataCell(Text(referral['date']!)),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: referral['status'] == 'Active' 
                      ? Colors.green.shade100 
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  referral['status']!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: referral['status'] == 'Active' 
                        ? Colors.green.shade700 
                        : Colors.orange.shade700,
                  ),
                ),
              ),
            ),
            DataCell(
              Text(
                referral['bonus']!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00A3F5),
                ),
              ),
            ),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildLeftColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ID Card',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF14233D),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          height: 200,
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
          child: _selectedImage != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _selectedImage!,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              : const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.credit_card,
                        size: 60,
                        color: Color(0xFF00A3F5),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Spanish National ID',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14233D),
                        ),
                      ),
                      Text(
                        'DNI: 25395215254953L',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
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
            onPressed: () {
              // Handle form submission
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile updated successfully!'),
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
    );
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
                onPressed: _pickImage,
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
                _selectedImage != null ? _selectedImage!.path.split('/').last : 'No file chosen',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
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
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Type')),
          DataColumn(label: Text('Amount')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Description')),
        ],
        rows: _transactions.map((transaction) => DataRow(
          cells: [
            DataCell(Text(_formatDate(transaction['date']))),
            DataCell(Text(_capitalizeFirst(transaction['type']))),
            DataCell(Text('€${_formatAmount(transaction['amount'])}')),
            DataCell(
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(transaction['status']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _capitalizeFirst(transaction['status']),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(transaction['status']),
                  ),
                ),
              ),
            ),
            DataCell(Text(_getTransactionDescription(transaction['type']))),
          ],
        )).toList(),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  String _formatAmount(dynamic amount) {
    if (amount == null) return '0.00';
    final numAmount = double.tryParse(amount.toString()) ?? 0.0;
    return numAmount.toStringAsFixed(2);
  }

  String _capitalizeFirst(String? text) {
    if (text == null || text.isEmpty) return 'N/A';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getTransactionDescription(String? type) {
    switch (type?.toLowerCase()) {
      case 'deposit':
        return 'Account Deposit';
      case 'withdraw':
        return 'Account Withdrawal';
      case 'transfer':
        return 'Account Transfer';
      default:
        return 'Transaction';
    }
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
              onPressed: () {
                // Handle Open New Ticket button
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Open New Ticket requested!'),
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