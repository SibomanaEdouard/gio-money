import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';

class FdrPlanScreen extends StatelessWidget {
  FdrPlanScreen({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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
            const HeaderImageTitle(title: 'Fixed Deposit Receipt Plans'),
            // Tab bar for FDR Plans / My FDR List
            Container(
              color: const Color(0xFF22335C),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'FDR Plans',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/fdr_list');
                      },
                      child: const Text(
                        'My FDR List',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // FDR Plan Cards (Column for mobile)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _FdrPlanCard(
                    title: 'Winner Deposit',
                    rate: '6%',
                    period: '180 Days',
                    lockPeriod: '90 Days',
                    profitEvery: '180 Days',
                    profitRate: '6%',
                    min: '€1,000,000.00',
                    max: '€100,000,000.00',
                  ),
                  const SizedBox(height: 16),
                  _FdrPlanCard(
                    title: 'God Plan',
                    rate: '8%',
                    period: '365 Days',
                    lockPeriod: '180 Days',
                    profitEvery: '365 Days',
                    profitRate: '8%',
                    min: '€250,000.00',
                    max: '€5,000,000.00',
                  ),
                  const SizedBox(height: 16),
                  _FdrPlanCard(
                    title: 'Brutal plan',
                    rate: '10%',
                    period: '365 Days',
                    lockPeriod: '365 Days',
                    profitEvery: '365 Days',
                    profitRate: '10%',
                    min: '€1,000,000.00',
                    max: '€100,000,000.00',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FdrPlanCard extends StatelessWidget {
  final String title;
  final String rate;
  final String period;
  final String lockPeriod;
  final String profitEvery;
  final String profitRate;
  final String min;
  final String max;

  const _FdrPlanCard({
    required this.title,
    required this.rate,
    required this.period,
    required this.lockPeriod,
    required this.profitEvery,
    required this.profitRate,
    required this.min,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(rate, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                Text('/ $period', style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 16),
            _planDetail('Lock in Period', lockPeriod),
            _planDetail('Get Profit Every', profitEvery),
            _planDetail('Profit Rate', profitRate),
            _planDetail('Minimum', min),
            _planDetail('Maximum', max),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Apply Now'),
              ),
            ),
          ],
        ),
      ),
      color: Colors.blue[700],
    );
  }

  Widget _planDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white70)),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}