import 'package:flutter/material.dart';
import 'package:gio_money_app/components/transfer_tab_Section.dart';

class CustomHeader extends StatefulWidget implements PreferredSizeWidget {
  final Function(String)? onTabChanged;
  final String? currentTab;

  const CustomHeader({super.key, this.onTabChanged, this.currentTab});

  @override
  Size get preferredSize => const Size.fromHeight(175); // Reduced height for mobile

  @override
  State<CustomHeader> createState() => _CustomHeaderState();
}

class _CustomHeaderState extends State<CustomHeader> {
  String activeNavItem = 'Transfer'; // Set Transfer as default active
  String get activeTransferTab =>
      widget.currentTab ?? 'History'; // Use passed currentTab

  String _getTransferTitle() {
    switch (activeTransferTab) {
      case 'History':
        return 'Transfer History';
      case 'Within Gio Money':
        return 'Transfer Within Gio Money';
      case 'Other Bank':
        return 'Transfer Money to Other Bank';
      case 'Wire Transfer':
        return 'Wire Transfer';
      default:
        return 'Transfer History';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Container(
      height: widget.preferredSize.height,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/building_hero.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Container(
            color: const Color(
              0xFF14233D,
            ).withAlpha(178), // Current transparent overlay
          ),
          Column(
            children: [
              // Header content
              SizedBox(
                height: 70,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14233D).withAlpha(184),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Logo
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/image.png',
                            width: isMobile ? 50 : 70,
                            height: isMobile ? 50 : 70,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.image_not_supported,
                                color: Colors.white,
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),

                      // Navigation only for desktop (mobile uses drawer)
                      if (!isMobile) ...[
                        Flexible(
                          child: Center(
                            child: Wrap(
                              spacing: 24,
                              alignment: WrapAlignment.center,
                              children: [
                                _navItem('Deeposit'),
                                _navItem('Withdraw'),
                                _navItem('FDR'),
                                _navItem('DPS'),
                                _navItem('Loan'),
                                _navItem('Transfer'),
                                _navItem('More'),
                              ],
                            ),
                          ),
                        ),

                        // Auth buttons only for desktop
                        Row(
                          children: [
                            _actionButton('Dashboard', outlined: true),
                            const SizedBox(width: 8),
                            _actionButton('Logout'),
                          ],
                        ),
                      ] else ...[
                        // Mobile: Just show hamburger menu
                        IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Transfer Title and tabs
              if (activeNavItem == 'Transfer') ...[
                SizedBox(height: isMobile ? 15 : 30),
                Container(
                  height: isMobile ? 40 : 60,
                  padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
                  alignment: Alignment.center,
                  child: Text(
                    _getTransferTitle(),
                    style: TextStyle(
                      fontSize: isMobile ? 18 : 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: isMobile ? 10 : 30),
                // Tabs
                SizedBox(
                  height: isMobile ? 40 : 60,
                  child: TabBarSection(
                    currentTab: activeTransferTab,
                    onTabChanged: (tabName) {
                      widget.onTabChanged?.call(tabName);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _navItem(String title) {
    return GestureDetector(
      onTap: () {
        setState(() {
          activeNavItem = title;
        });
      },
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: activeNavItem == title ? Colors.lightBlue : Colors.white,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  Widget _actionButton(String title, {bool outlined = false}) {
    return TextButton(
      style: TextButton.styleFrom(
        backgroundColor: outlined ? Colors.transparent : Colors.lightBlue,
        side: outlined
            ? const BorderSide(color: Colors.lightBlue)
            : BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      onPressed: () {},
      child: Text(
        title,
        style: TextStyle(
          color: outlined ? Colors.white70 : Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
