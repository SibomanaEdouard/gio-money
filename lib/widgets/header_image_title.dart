import 'package:flutter/material.dart';

class HeaderImageTitle extends StatelessWidget {
  final String title;
  final String imagePath;
  final double height;

  const HeaderImageTitle({
    super.key,
    required this.title,
    this.imagePath = 'assets/images/building_hero.jpg',
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
        ),
      ),
    );
  }
}