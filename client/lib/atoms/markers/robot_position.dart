import 'package:flutter/material.dart';

class RobotPosition extends StatelessWidget {
  final Offset position;
  final String imagePath;

  const RobotPosition({
    super.key,
    required this.position,
    this.imagePath = "assets/images/sitting_yogi.png",
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: SizedBox(width: 60, child: Image.asset(imagePath)),
    );
  }
}
