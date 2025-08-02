import 'package:flutter/material.dart';
import 'package:gio_money_app/components/dataTableSection.dart';
import 'package:gio_money_app/components/filter_bar.dart';
import 'package:gio_money_app/components/header.dart';
import 'package:gio_money_app/components/mobile_drawer.dart';
import 'package:gio_money_app/screens/within_gio_money_screen.dart';
import 'package:gio_money_app/screens/other_bank_screen.dart';
import 'package:gio_money_app/screens/wire_transfer_screen.dart';

class TransferHistoryScreen extends StatefulWidget {
  const TransferHistoryScreen({super.key});

  @override
  State<TransferHistoryScreen> createState() => _TransferHistoryScreenState();
}

class _TransferHistoryScreenState extends State<TransferHistoryScreen> {
  String currentTab = 'History';

  void _handleTabChange(String tabName) {
    setState(() {
      currentTab = tabName;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      appBar: CustomHeader(
        currentTab: currentTab, // Pass current tab to header
        onTabChanged: _handleTabChange,
      ),
      drawer: isMobile ? MobileDrawer() : null,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: isMobile ? 20 : 50),
            // Show content based on selected tab
            if (currentTab == 'History') ...[
              // Filters
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: isMobile ? 16 : 24,
                  horizontal: isMobile ? 16 : 50,
                ),
                child: Align(
                  alignment: isMobile
                      ? Alignment.center
                      : Alignment.centerRight,
                  child: const FilterBar(),
                ),
              ),
              // Table
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 50),
                child: const DataTableSection(),
              ),
            ] else if (currentTab == 'Within Gio Money') ...[
              // Within Gio Money content - explicitly instantiate without parameters
              WithinGioMoneyScreen(),
            ] else if (currentTab == 'Other Bank') ...[
              // Other Bank content
              OtherBankScreen(),
            ] else if (currentTab == 'Wire Transfer') ...[
              // Wire Transfer content
              WireTransferScreen(),
            ] else ...[
              // Show placeholder for other tabs
              Container(
                padding: EdgeInsets.all(isMobile ? 20 : 50),
                child: Center(
                  child: Text(
                    '$currentTab content coming soon...',
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
