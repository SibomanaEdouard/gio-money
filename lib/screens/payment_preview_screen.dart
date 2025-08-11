import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/logo_widget.dart';
import '../widgets/header_image_title.dart';
import '../widgets/main_drawer.dart';
import '../models/deposit_models.dart';

class PaymentPreviewScreen extends StatefulWidget {
  final Map<String, dynamic> depositData;
  final PaymentMethod paymentMethod;
  final double amount;

  const PaymentPreviewScreen({
    super.key,
    required this.depositData,
    required this.paymentMethod,
    required this.amount,
  });

  @override
  State<PaymentPreviewScreen> createState() => _PaymentPreviewScreenState();
}

class _PaymentPreviewScreenState extends State<PaymentPreviewScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String get cryptoAmount {
    // Extract crypto amount from deposit data
    return widget.depositData['data']?['crypto_amount']?.toString() ?? '0.00867000';
  }

  String get walletAddress {
    // Extract wallet address from deposit data
    return widget.depositData['data']?['wallet_address']?.toString() ?? 
           '3CPPNjNmFiaCbg4vPzewKXuWusL5n4vdsL';
  }

  String get trackId {
    return widget.depositData['track_id']?.toString() ?? 
           widget.depositData['data']?['track']?.toString() ?? '';
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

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
      body: Column(
        children: [
          const HeaderImageTitle(title: 'Payment Confirm'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 32),
                  
                  // Payment Preview Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Text(
                            'Payment Preview',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14233D),
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Payment Instructions
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                                height: 1.5,
                              ),
                              children: [
                                const TextSpan(text: 'PLEASE SEND EXACTLY '),
                                TextSpan(
                                  text: cryptoAmount,
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${widget.paymentMethod.currency}\nTO ',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(
                                  text: walletAddress,
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // QR Code Placeholder
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 1,
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Container(
                              width: isMobile ? 200.0 : 250.0,
                              height: isMobile ? 200.0 : 250.0,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Simple QR-like pattern
                                  Container(
                                    width: isMobile ? 160 : 200,
                                    height: isMobile ? 160 : 200,
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: CustomPaint(
                                      painter: SimpleQRPainter(),
                                      size: Size(isMobile ? 160 : 200, isMobile ? 160 : 200),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'QR Code',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Copy buttons
                          Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _copyToClipboard(cryptoAmount, 'Amount'),
                                  icon: const Icon(Icons.copy),
                                  label: Text('Copy Amount ($cryptoAmount ${widget.paymentMethod.currency})'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              
                              const SizedBox(height: 12),
                              
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _copyToClipboard(walletAddress, 'Wallet Address'),
                                  icon: const Icon(Icons.copy),
                                  label: const Text('Copy Wallet Address'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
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
                          
                          const SizedBox(height: 32),
                          
                          // Important Notice
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.orange.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.warning, color: Colors.orange.shade700),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Important Notice',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  '• Send exactly the specified amount\n'
                                  '• Use the provided wallet address only\n'
                                  '• Payment will be processed automatically\n'
                                  '• Do not send from exchange wallets',
                                  style: TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          
                          if (trackId.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Text(
                                    'Transaction ID: ',
                                    style: TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Expanded(
                                    child: Text(
                                      trackId,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _copyToClipboard(trackId, 'Transaction ID'),
                                    icon: const Icon(Icons.copy, size: 16),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Back button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF14233D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Back to Deposit'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SimpleQRPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final blockSize = size.width / 21; // 21x21 grid typical for QR codes
    
    // Create a simple QR-like pattern
    final pattern = [
      [1,1,1,1,1,1,1,0,0,1,0,1,0,0,1,1,1,1,1,1,1],
      [1,0,0,0,0,0,1,0,1,0,1,0,1,0,1,0,0,0,0,0,1],
      [1,0,1,1,1,0,1,0,0,1,1,1,0,0,1,0,1,1,1,0,1],
      [1,0,1,1,1,0,1,0,1,0,0,0,1,0,1,0,1,1,1,0,1],
      [1,0,1,1,1,0,1,0,0,1,0,1,0,0,1,0,1,1,1,0,1],
      [1,0,0,0,0,0,1,0,1,0,1,0,1,0,1,0,0,0,0,0,1],
      [1,1,1,1,1,1,1,0,1,0,1,0,1,0,1,1,1,1,1,1,1],
      [0,0,0,0,0,0,0,0,0,1,0,1,0,0,0,0,0,0,0,0,0],
      [1,0,1,1,0,1,1,1,0,0,1,1,1,0,0,1,1,0,1,0,1],
      [0,1,0,0,1,0,0,0,1,1,0,0,0,1,1,0,0,1,0,1,0],
      [1,1,1,0,0,1,1,0,0,0,1,1,1,0,0,0,1,1,1,0,1],
      [0,0,0,1,1,0,0,1,1,1,0,0,0,1,1,1,0,0,0,1,0],
      [1,0,1,0,0,1,1,0,0,0,1,1,1,0,0,0,1,0,1,0,1],
      [0,0,0,0,0,0,0,0,1,1,0,0,0,1,1,0,0,0,0,0,0],
      [1,1,1,1,1,1,1,0,0,0,1,1,1,0,0,1,1,1,1,1,1],
      [1,0,0,0,0,0,1,0,1,1,0,0,0,1,1,0,0,0,0,0,1],
      [1,0,1,1,1,0,1,0,0,0,1,1,1,0,0,1,0,1,1,0,1],
      [1,0,1,1,1,0,1,0,1,1,0,0,0,1,1,0,1,1,1,0,1],
      [1,0,1,1,1,0,1,0,0,0,1,1,1,0,0,1,0,1,1,0,1],
      [1,0,0,0,0,0,1,0,1,1,0,0,0,1,1,0,0,0,0,0,1],
      [1,1,1,1,1,1,1,0,0,0,1,1,1,0,0,1,1,1,1,1,1],
    ];

    for (int row = 0; row < pattern.length; row++) {
      for (int col = 0; col < pattern[row].length; col++) {
        if (pattern[row][col] == 1) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * blockSize,
              row * blockSize,
              blockSize,
              blockSize,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}