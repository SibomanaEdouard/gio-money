import 'package:flutter/material.dart';

class Beneficiary {
  final String name;
  final String accountNo;
  final String accountName;

  const Beneficiary({
    required this.name,
    required this.accountNo,
    required this.accountName,
  });
}

class WithinGioMoneyScreen extends StatelessWidget {
  final List<Beneficiary> beneficiaries;

  const WithinGioMoneyScreen({
    super.key,
    this.beneficiaries = const [
      Beneficiary(
        name: "name",
        accountNo: "accountNo",
        accountName: "accountName",
      ),
      Beneficiary(
        name: "name",
        accountNo: "accountNo",
        accountName: "accountName",
      ),
    ],
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Column(
      children: [
        // Manage Beneficiaries button
        Container(
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 16 : 24,
            horizontal: isMobile ? 16 : 50,
          ),
          child: Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () {
                // Handle manage beneficiaries action
                _showManageBeneficiariesDialog(context);
              },
              icon: const Icon(Icons.people, color: Colors.white),
              label: Text(
                'Manage Beneficiaries',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 12 : 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF14233D),
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: isMobile ? 12 : 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ),

        // Beneficiaries table
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 50),
          child: _buildBeneficiariesTable(isMobile),
        ),
      ],
    );
  }

  Widget _buildBeneficiariesTable(bool isMobile) {
    final headers = ['Name', 'Account No.', 'Account Name', 'Details'];

    if (isMobile) {
      // Mobile: Card-based layout
      return Column(
        children: [
          // Header for mobile
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF14233D),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Text(
              'Within Gio Money Beneficiaries',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Beneficiary cards for mobile
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: beneficiaries.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(40),
                    child: const Text(
                      'Data not found',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    children: beneficiaries
                        .map(
                          (beneficiary) => _buildBeneficiaryCard(beneficiary),
                        )
                        .toList(),
                  ),
          ),
        ],
      );
    }

    // Desktop: Table layout
    return Column(
      children: [
        // Header row
        Container(
          decoration: const BoxDecoration(
            color: Color(0xFF14233D),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Row(
            children: [
              _buildHeaderCell(headers[0], flex: 2),
              _buildHeaderCell(headers[1], flex: 2),
              _buildHeaderCell(headers[2], flex: 3),
              _buildHeaderCell(headers[3], flex: 1),
            ],
          ),
        ),
        // Data rows
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: beneficiaries.isEmpty
              ? Container(
                  padding: const EdgeInsets.symmetric(vertical: 80),
                  child: const Center(
                    child: Text(
                      'Data not found',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: beneficiaries
                      .map(
                        (beneficiary) => Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.grey.shade200),
                            ),
                          ),
                          child: Row(
                            children: [
                              _buildDataCell(beneficiary.name, flex: 2),
                              _buildDataCell(beneficiary.accountNo, flex: 2),
                              _buildDataCell(beneficiary.accountName, flex: 3),
                              _buildDetailsCell(flex: 1),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildDataCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF14233D),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildDetailsCell({int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        child: Center(
          child: TextButton(
            onPressed: () {
              // Handle details action
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.lightBlue,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: const BorderSide(color: Colors.lightBlue),
              ),
            ),
            child: const Text(
              'Details',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBeneficiaryCard(Beneficiary beneficiary) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Beneficiary header with name
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  beneficiary.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF14233D),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  // Handle details action
                },
                style: TextButton.styleFrom(
                  foregroundColor: Colors.lightBlue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                    side: const BorderSide(color: Colors.lightBlue),
                  ),
                ),
                child: const Text(
                  'Details',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Beneficiary details
          _buildDetailRow('Account No.', beneficiary.accountNo),
          _buildDetailRow('Account Name', beneficiary.accountName),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF14233D),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showManageBeneficiariesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Manage Beneficiaries'),
          content: const Text(
            'Beneficiary management functionality will be implemented here.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                // Handle add beneficiary action
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF14233D),
              ),
              child: const Text(
                'Add Beneficiary',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
