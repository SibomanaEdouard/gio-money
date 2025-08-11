import 'package:flutter/material.dart';

class LogoWidget extends StatelessWidget {
  final double? width;
  final double? height;
  final bool showText;
  final Color? textColor;
  final double? textSize;

  const LogoWidget({
    super.key,
    this.width,
    this.height,
    this.showText = false,
    this.textColor,
    this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    final logoWidth = width ?? 70;
    final logoHeight = height ?? 70;
    
    if (showText) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Gio Money logo image
          Image.asset(
            'assets/images/image.png',
            width: logoWidth,
            height: logoHeight,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              // Fallback if image fails to load
              return Container(
                width: logoWidth,
                height: logoHeight,
                decoration: BoxDecoration(
                  color: const Color(0xFF00A3F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white,
                  size: 32,
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          Text(
            'Gio Money',
            style: TextStyle(
              color: textColor ?? Colors.white,
              fontSize: textSize ?? 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    } else {
      return Image.asset(
        'assets/images/image.png',
        width: logoWidth,
        height: logoHeight,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Fallback if image fails to load
          return Container(
            width: logoWidth,
            height: logoHeight,
            decoration: BoxDecoration(
              color: const Color(0xFF00A3F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.account_balance_wallet,
              color: Colors.white,
              size: 32,
            ),
          );
        },
      );
    }
  }
} 