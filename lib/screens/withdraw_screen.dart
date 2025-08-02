import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';

class WithdrawScreen extends StatelessWidget {
  WithdrawScreen({super.key});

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
            const HeaderImageTitle(title: 'Withdrawal History'),
            // Filter/search bar and Withdraw Money button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.add),
                          label: const Text('Withdraw Money'),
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
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'TRX No./Account No.',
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
                          label: const Text('Withdraw Money'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.lightBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 250,
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'TRX No./Account No.',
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
                  ? Column(
                      children: _withdrawData
                          .map((row) => Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _withdrawRow('Account No.', row['account']),
                                      _withdrawRow('TRX No.', row['trx']),
                                      _withdrawRow('Amount', row['amount']),
                                      _withdrawRow('Charge', row['charge']),
                                      _withdrawRow('After Charge', row['afterCharge']),
                                      _withdrawRow('Initiated At', row['initiated']),
                                      _withdrawRow('Method', row['method'], color: Colors.blue),
                                      Row(
                                        children: [
                                          const Text('Status: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                          _StatusChip(label: row['statusLabel'], color: row['statusColor']),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: _DetailsButton(),
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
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
                          DataColumn(label: Text('Action', style: TextStyle(color: Colors.white))),
                        ],
                        rows: _withdrawData
                            .map(
                              (row) => DataRow(
                                cells: [
                                  DataCell(Text(row['account'])),
                                  DataCell(Text(row['trx'])),
                                  DataCell(Text(row['amount'])),
                                  DataCell(Text(row['charge'])),
                                  DataCell(Text(row['afterCharge'])),
                                  DataCell(Text(row['initiated'])),
                                  DataCell(Text(row['method'], style: const TextStyle(color: Colors.blue))),
                                  DataCell(_StatusChip(label: row['statusLabel'], color: row['statusColor'])),
                                  DataCell(_DetailsButton()),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _withdrawRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: color ?? Colors.black),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

class _DetailsButton extends StatelessWidget {
  const _DetailsButton();

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.blue),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
      ),
      child: const Text('Details', style: TextStyle(color: Colors.blue, fontSize: 12)),
    );
  }
}

// Sample data for demonstration
const List<Map<String, dynamic>> _withdrawData = [
  {
    'account': 'BG74TRUD40050124790Q7',
    'trx': 'QW6R3BTCUT7Z',
    'amount': '1,000.00 EUR',
    'charge': '11.00 EUR',
    'afterCharge': '989.00 EUR',
    'initiated': '2025-07-03 10:48 PM',
    'method': 'Gio internal (instant)',
    'statusLabel': 'Rejected',
    'statusColor': Colors.red,
  },
  {
    'account': 'BG74TRUD40050124790Q7',
    'trx': 'LSGW6BJH3PCQ',
    'amount': '99,999.00 EUR',
    'charge': '19.98 EUR',
    'afterCharge': '99,980.01 EUR',
    'initiated': '2025-07-03 10:47 PM',
    'method': 'Crypto transfer',
    'statusLabel': 'Approved',
    'statusColor': Colors.green,
  },
  {
    'account': 'BG74TRUD40050124790Q7',
    'trx': 'QW6R3BTCUT7Z',
    'amount': '3,655.00 EUR',
    'charge': '37.68 EUR',
    'afterCharge': '3,617.32 EUR',
    'initiated': '2025-07-03 10:45 PM',
    'method': 'Bank Transfer',
    'statusLabel': 'Approved',
    'statusColor': Colors.green,
  },
  {
    'account': 'BG74TRUD40050124790Q7',
    'trx': 'QLUYF2Y0N3B0',
    'amount': '3,000.00 EUR',
    'charge': '51.00 EUR',
    'afterCharge': '2,949.00 EUR',
    'initiated': '2025-07-03 10:43 PM',
    'method': 'Bank Transfer',
    'statusLabel': 'Approved',
    'statusColor': Colors.green,
  },
  {
    'account': 'BG74TRUD40050124790Q7',
    'trx': 'HS6B9LZJ5B9F',
    'amount': '1,500.00 EUR',
    'charge': '15.00 EUR',
    'afterCharge': '1,485.00 EUR',
    'initiated': '2025-07-02 01:32 AM',
    'method': 'Gio internal (instant)',
    'statusLabel': 'Approved',
    'statusColor': Colors.green,
  },
];