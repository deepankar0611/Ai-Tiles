import 'dart:io';
import 'package:flutter/material.dart';

/// Widget that displays tiles in AR-style overlay with size controls and grid layout
/// Enhanced tile placement with realistic sizing and positioning
class ARTileOverlayWidget extends StatelessWidget {
  final File tileImage;
  final List<Offset> placedTilePositions;
  final double tileSizeInPixels;
  final int gridWidth;
  final int gridHeight;
  final bool isPlaneDetected;

  const ARTileOverlayWidget({
    super.key,
    required this.tileImage,
    required this.placedTilePositions,
    required this.tileSizeInPixels,
    required this.gridWidth,
    required this.gridHeight,
    required this.isPlaneDetected,
  });

  @override
  Widget build(BuildContext context) {
    if (!isPlaneDetected) {
      return Center(
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
          ),
          child: Icon(
            Icons.search,
            color: Colors.white.withValues(alpha: 0.7),
            size: 80,
          ),
        ),
      );
    }

    return Stack(
      children: placedTilePositions.map((offset) {
        return Positioned(
          left: offset.dx - tileSizeInPixels / 2,
          top: offset.dy - tileSizeInPixels / 2,
          child: Transform.rotate(
            angle: 0, // No rotation for individual tiles in this simplified version
            child: Container(
              width: tileSizeInPixels,
              height: tileSizeInPixels,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 0.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.file(
                  tileImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(color: Colors.red, child: Center(child: Text('Error'))),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}