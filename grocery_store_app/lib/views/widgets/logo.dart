import 'package:flutter/material.dart';

class Logo extends StatelessWidget {
  final String imageUrl;
  final double radius;
  const Logo({super.key, required this.imageUrl, required this.radius});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      maxRadius: radius,
      foregroundImage: AssetImage(imageUrl),

      // child:
    );
  }
}
