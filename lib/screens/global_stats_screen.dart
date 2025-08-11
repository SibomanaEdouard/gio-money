import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../widgets/about_us_footer.dart';

class GlobalStatsScreen extends StatelessWidget {
  GlobalStatsScreen({super.key});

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
            const HeaderImageTitle(title: 'Global Banking Statistics'),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'We provide our banking services all over the world',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14233D),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Gio Money is a secure and robust e-Banking system getting popular all over the world nowadays. We offer the best FDR, DPS & Loan plans to our account holders',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  
                  // Stats Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 2 : 1,
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    children: [
                      _StatCard(
                        number: '24M',
                        label: 'Account Holders',
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                      _StatCard(
                        number: '3B',
                        label: 'Total Transactions',
                        icon: Icons.swap_horiz,
                        color: Colors.green,
                      ),
                      _StatCard(
                        number: '120',
                        label: 'Total Branches',
                        icon: Icons.location_on,
                        color: Colors.orange,
                      ),
                      _StatCard(
                        number: '240+',
                        label: 'Countries We Serve',
                        icon: Icons.public,
                        color: Colors.purple,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Customer Testimonials
                  const Text(
                    'What Our Customers Say',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14233D),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  _TestimonialCard(
                    name: 'Adam Gilly',
                    position: 'CTO, UYT',
                    testimonial: 'I had opened an account 5 years ago, I feel safe keeping my funds in Gio Money. Their Deposit schemes plans are really helpful.',
                    rating: 5,
                  ),
                  const SizedBox(height: 15),
                  
                  _TestimonialCard(
                    name: 'Maria Ahsan',
                    position: 'Managing Director, YY',
                    testimonial: 'This is just awesome, best quality service ever I had. You can trust them and deposit your funds. Their Loan plans are really helpful',
                    rating: 5,
                  ),
                  const SizedBox(height: 15),
                  
                  _TestimonialCard(
                    name: 'Michel Johnson',
                    position: 'Founder of ZZ',
                    testimonial: 'I had opened an account 3 years ago, I feel safe keeping my funds in Gio Money. Their Deposit schemes plans are really helpful',
                    rating: 5,
                  ),
                  const SizedBox(height: 15),
                  
                  _TestimonialCard(
                    name: 'John Smith',
                    position: 'CEO of CY',
                    testimonial: 'Best quality service ever I had. The money transfer system is just awesome. The beneficiary listing system makes it quite efficient.',
                    rating: 5,
                  ),
                ],
              ),
            ),
            const AboutUsFooter(),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String number;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.number,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(icon, color: color, size: 40),
          ),
          const SizedBox(height: 15),
          Text(
            number,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF14233D),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final String name;
  final String position;
  final String testimonial;
  final int rating;

  const _TestimonialCard({
    required this.name,
    required this.position,
    required this.testimonial,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF00A3F5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.person,
                  color: Color(0xFF00A3F5),
                  size: 25,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    Text(
                      position,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 18,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            '"$testimonial"',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF14233D),
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}