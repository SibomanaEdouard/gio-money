import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';

class DepositScreen extends StatelessWidget {
  DepositScreen({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeaderImageTitle(title: 'Deposit History'),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.add),
                          label: const Text('Deposit Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'all', child: Text('All Accounts')),
                          ],
                          onChanged: (value) {},
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'TRX No.',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.search, color: Colors.lightBlue),
                              onPressed: () {},
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.add),
                          label: const Text('Deposit Now'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 200,
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'all', child: Text('All Accounts')),
                            ],
                            onChanged: (value) {},
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 200,
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'TRX No.',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.search, color: Colors.lightBlue),
                                onPressed: () {},
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            // Table
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: isMobile
                  ? Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Center(
                          child: Text(
                            'Data not found',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(const Color(0xFF22335C)),
                        dataRowColor: MaterialStateProperty.all(Colors.white),
                        columns: const [
                          DataColumn(label: Text('Account No.', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('TRX No.', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Amount', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Charge', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('After Charge', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Initiated At', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Method', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Status', style: TextStyle(color: Colors.white))),
                          DataColumn(label: Text('Details', style: TextStyle(color: Colors.white))),
                        ],
                        rows: const [
                          DataRow(
                            cells: [
                              DataCell(Text('Data not found')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                              DataCell(Text('')),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}