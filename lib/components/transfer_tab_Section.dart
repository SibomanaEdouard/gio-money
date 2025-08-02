import 'package:flutter/material.dart';

class TabBarSection extends StatefulWidget {
  final Function(String)? onTabChanged;
  final String? currentTab;

  const TabBarSection({super.key, this.onTabChanged, this.currentTab});

  @override
  State<TabBarSection> createState() => _TabBarSectionState();
}

class _TabBarSectionState extends State<TabBarSection>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final tabs = ['History', 'Within Gio Money', 'Other Bank', 'Wire Transfer'];
  final mobileTabs = ['History', 'Gio Money', 'Other Bank', 'Wire Transfer'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
    _setInitialTab();
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        // Always use the full tab names for consistency
        widget.onTabChanged?.call(tabs[_tabController.index]);
      }
    });
  }

  void _setInitialTab() {
    if (widget.currentTab != null) {
      final index = tabs.indexOf(widget.currentTab!);
      if (index != -1) {
        _tabController.index = index;
      }
    }
  }

  @override
  void didUpdateWidget(TabBarSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentTab != oldWidget.currentTab &&
        widget.currentTab != null) {
      final index = tabs.indexOf(widget.currentTab!);
      if (index != -1 && _tabController.index != index) {
        _tabController.animateTo(index);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Container(
      decoration: const BoxDecoration(color: Color(0xFF14233D)),
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue,
        unselectedLabelColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: isMobile ? 12 : 14,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: TextStyle(fontSize: isMobile ? 12 : 14),
        indicator: const BoxDecoration(),
        isScrollable: true,
        tabAlignment: TabAlignment.center,
        tabs: (isMobile ? mobileTabs : tabs)
            .map(
              (label) => Tab(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 12,
                    vertical: isMobile ? 8 : 10,
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: isMobile ? 11 : 14,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
