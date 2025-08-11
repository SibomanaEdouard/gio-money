import 'package:flutter/material.dart';
import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../widgets/about_us_footer.dart';

class LoanPlansScreen extends StatelessWidget {
  LoanPlansScreen({super.key});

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
            const HeaderImageTitle(title: 'Loan Plans'),
            
            // Tab Navigation
            Container(
              color: const Color(0xFF22335C),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Loan Plans',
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
                        Navigator.pushReplacementNamed(context, '/loan_list');
                      },
                      child: const Text(
                        'My Loans',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'We have several plans to apply for a loan',
                    style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF14233D),
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  
                  // Loan Plan Cards
                  _LoanPlanCard(
                    title: 'Personal Loan',
                    interestRate: '12.5%',
                    minAmount: '€1,000',
                    maxAmount: '€50,000',
                    termMonths: '6-60 months',
                    processingFee: '2%',
                    features: ['Quick approval', 'Flexible repayment', 'No hidden charges'],
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 20),
                  
                  _LoanPlanCard(
                    title: 'Business Loan',
                    interestRate: '10.5%',
                    minAmount: '€5,000',
                    maxAmount: '€500,000',
                    termMonths: '12-120 months',
                    processingFee: '1.5%',
                    features: ['Business expansion', 'Equipment financing', 'Working capital'],
                    color: Colors.green,
                  ),
                  const SizedBox(height: 20),
                  
                  _LoanPlanCard(
                    title: 'Home Loan',
                    interestRate: '8.5%',
                    minAmount: '€25,000',
                    maxAmount: '€2,000,000',
                    termMonths: '60-360 months',
                    processingFee: '1%',
                    features: ['Property purchase', 'Home renovation', 'Best rates'],
                    color: Colors.purple,
                  ),
                  const SizedBox(height: 20),
                  
                  _LoanPlanCard(
                    title: 'Emergency Loan',
                    interestRate: '15%',
                    minAmount: '€500',
                    maxAmount: '€10,000',
                    termMonths: '3-24 months',
                    processingFee: '3%',
                    features: ['Instant approval', 'Same day disbursement', 'Minimal documentation'],
                    color: Colors.red,
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // How to Apply Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14233D),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'How to Apply',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _HowToStep(1, 'Choose Plan', 'Select the best loan plan suitable for you'),
                        _HowToStep(2, 'Fill Application', 'Provide your valid information and documents'),
                        _HowToStep(3, 'Verification', 'We will verify your documents and credit score'),
                        _HowToStep(4, 'Approval', 'Get approval and loan amount in your account'),
                      ],
                    ),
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

class _LoanPlanCard extends StatelessWidget {
  final String title;
  final String interestRate;
  final String minAmount;
  final String maxAmount;
  final String termMonths;
  final String processingFee;
  final List<String> features;
  final Color color;

  const _LoanPlanCard({
    required this.title,
    required this.interestRate,
    required this.minAmount,
    required this.maxAmount,
    required this.termMonths,
    required this.processingFee,
    required this.features,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.account_balance, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14233D),
                      ),
                    ),
                    Text(
                      'Interest Rate: $interestRate',
                      style: TextStyle(
                        fontSize: 14,
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          
          Row(
            children: [
              Expanded(
                child: _LoanDetail('Min Amount', minAmount),
              ),
              Expanded(
                child: _LoanDetail('Max Amount', maxAmount),
              ),
            ],
          ),
          const SizedBox(height: 10),
          
          Row(
            children: [
              Expanded(
                child: _LoanDetail('Term', termMonths),
              ),
              Expanded(
                child: _LoanDetail('Processing Fee', processingFee),
              ),
            ],
          ),
          const SizedBox(height: 15),
          
          const Text(
            'Features:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14233D),
            ),
          ),
          const SizedBox(height: 8),
          
          ...features.map((feature) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: color, size: 16),
                const SizedBox(width: 8),
                Text(
                  feature,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          )).toList(),
          
          const SizedBox(height: 20),
          
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Apply for $title'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          decoration: const InputDecoration(
                            labelText: 'Loan Amount (EUR)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          decoration: const InputDecoration(
                            labelText: 'Purpose of Loan',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Loan application for $title submitted successfully!'),
                              backgroundColor: color,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: color),
                        child: const Text('Submit Application', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Apply Now',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanDetail extends StatelessWidget {
  final String label;
  final String value;

  const _LoanDetail(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF14233D),
          ),
        ),
      ],
    );
  }
}

class _HowToStep extends StatelessWidget {
  final int step;
  final String title;
  final String description;

  const _HowToStep(this.step, this.title, this.description);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFF00A3F5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Text(
                step.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}