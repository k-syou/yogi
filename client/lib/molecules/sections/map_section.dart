import 'package:flutter/material.dart';
import 'package:client/atoms/containers/map_container.dart';
import 'package:client/atoms/markers/robot_position.dart';

class MapSection extends StatelessWidget {
  final List<Map<String, dynamic>> spots;
  final int? selectedSpotIndex;
  final Function(int) onSpotSelected;
  final Offset robotPosition;

  const MapSection({
    super.key,
    required this.spots,
    required this.selectedSpotIndex,
    required this.onSpotSelected,
    this.robotPosition = const Offset(0.5, 0.2),
  });

  @override
  Widget build(BuildContext context) {
    return MapContainer(
      child: Stack(
        children: [
          // Map Background (임시)
          Image.asset("assets/images/small_map.png"),

          // Spots
          ...spots.asMap().entries.map((entry) {
            final isSelected = entry.key == selectedSpotIndex;
            double opacity = 0.5;
            String imagePath = entry.value['image'];
            if (isSelected) {
              opacity = 1;
            }
            return Positioned(
              left: entry.value['x'].toDouble(),
              top: entry.value['y'].toDouble(),
              child: GestureDetector(
                onTap: () => onSpotSelected(entry.key),
                child: Opacity(
                  opacity: opacity,
                  child: Image.asset(imagePath, height: 48),
                ),
              ),
            );
          }),
          // Robot Position
          RobotPosition(position: robotPosition),
        ],
      ),
    );
  }
}
