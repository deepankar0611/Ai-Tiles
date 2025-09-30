import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../screens/floor_anchored_ar_screen.dart';

/// Floor-Anchored Tile Overlay Widget
/// Tiles stay anchored to the floor and move with camera perspective
class FloorAnchoredTileOverlay extends StatelessWidget {
  final File tileImage;
  final List<FloorAnchoredTile> placedTiles;
  final bool isPlaneDetected;
  final Animation<double> scanningAnimation;
  final Animation<double> detectionAnimation;
  final double cameraPitch;
  final double cameraYaw;
  final double cameraRoll;
  final Offset Function(Offset) floorToScreenCoordinates;

  const FloorAnchoredTileOverlay({
    super.key,
    required this.tileImage,
    required this.placedTiles,
    required this.isPlaneDetected,
    required this.scanningAnimation,
    required this.detectionAnimation,
    required this.cameraPitch,
    required this.cameraYaw,
    required this.cameraRoll,
    required this.floorToScreenCoordinates,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Plane detection visualization
        if (!isPlaneDetected) _buildPlaneDetectionVisualization(),
        
        // Placed tiles with floor anchoring
        ...placedTiles.map((tile) => _buildFloorAnchoredTile(tile)),
        
        // Grid preview when placing
        if (isPlaneDetected) _buildGridPreview(),
      ],
    );
  }

  /// Build plane detection visualization
  Widget _buildPlaneDetectionVisualization() {
    return Center(
      child: AnimatedBuilder(
        animation: scanningAnimation,
        builder: (context, child) {
          return Container(
            width: 200 + (scanningAnimation.value * 50),
            height: 200 + (scanningAnimation.value * 50),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.blue.withValues(
                  alpha: 0.3 + (scanningAnimation.value * 0.4),
                ),
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.search,
                color: Colors.blue.withValues(
                  alpha: 0.5 + (scanningAnimation.value * 0.3),
                ),
                size: 60 + (scanningAnimation.value * 20),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build individual floor-anchored tile
  Widget _buildFloorAnchoredTile(FloorAnchoredTile tile) {
    // Convert floor coordinates to screen coordinates
    final screenPosition = floorToScreenCoordinates(tile.floorPosition);
    
    // Calculate perspective transformation based on camera angle
    final perspectiveTransform = _calculatePerspectiveTransform(tile);
    
    return Positioned(
      left: screenPosition.dx - tile.size / 2,
      top: screenPosition.dy - tile.size / 2,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: Transform(
          transform: perspectiveTransform,
          child: Container(
            width: tile.size,
            height: tile.size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
                // Inner shadow for depth
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.1),
                  spreadRadius: -1,
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ],
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Stack(
                children: [
                  // Tile image
                  Image.file(
                    tileImage,
                    fit: BoxFit.cover,
                    width: tile.size,
                    height: tile.size,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(
                          color: Colors.grey[800],
                          child: const Center(
                            child: Icon(
                              Icons.error,
                              color: Colors.red,
                              size: 32,
                            ),
                          ),
                        ),
                  ),
                  
                  // Grout lines overlay
                  _buildGroutLines(tile),
                  
                  // Pattern overlay
                  _buildPatternOverlay(tile),
                  
                  // Placement animation overlay
                  if (tile.isPlacing) _buildPlacementOverlay(tile),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Calculate perspective transformation based on camera angle
  Matrix4 _calculatePerspectiveTransform(FloorAnchoredTile tile) {
    final matrix = Matrix4.identity();
    
    // Apply rotation based on tile rotation
    matrix.rotateZ(tile.rotation * (math.pi / 180));
    
    // Apply perspective based on camera pitch (up/down angle)
    final perspectiveFactor = math.sin(cameraPitch);
    final perspectiveOffset = perspectiveFactor * 0.1;
    
    // Apply perspective transformation
    matrix.setEntry(3, 2, perspectiveOffset);
    
    // Apply scale based on camera distance (simulate depth)
    final depthScale = 1.0 - (perspectiveFactor * 0.2);
    matrix.scale(depthScale);
    
    // Apply placement animation
    if (tile.isPlacing) {
      matrix.translate(0.0, 20.0);
      matrix.scale(0.8);
    }
    
    return matrix;
  }

  /// Build grout lines overlay
  Widget _buildGroutLines(FloorAnchoredTile tile) {
    Color groutColor;
    switch (tile.groutColor) {
      case 'white':
        groutColor = Colors.white;
        break;
      case 'gray':
        groutColor = Colors.grey[600]!;
        break;
      case 'black':
        groutColor = Colors.black;
        break;
      default:
        groutColor = Colors.white;
    }

    return CustomPaint(
      size: Size(tile.size, tile.size),
      painter: GroutLinesPainter(
        groutColor: groutColor,
        tileSize: tile.size,
      ),
    );
  }

  /// Build pattern overlay
  Widget _buildPatternOverlay(FloorAnchoredTile tile) {
    switch (tile.pattern) {
      case 'brick':
        return _buildBrickPattern(tile);
      case 'diagonal':
        return _buildDiagonalPattern(tile);
      default:
        return const SizedBox.shrink(); // Grid pattern is handled by grout lines
    }
  }

  /// Build brick pattern overlay
  Widget _buildBrickPattern(FloorAnchoredTile tile) {
    return CustomPaint(
      size: Size(tile.size, tile.size),
      painter: BrickPatternPainter(
        tileSize: tile.size,
      ),
    );
  }

  /// Build diagonal pattern overlay
  Widget _buildDiagonalPattern(FloorAnchoredTile tile) {
    return CustomPaint(
      size: Size(tile.size, tile.size),
      painter: DiagonalPatternPainter(
        tileSize: tile.size,
      ),
    );
  }

  /// Build placement animation overlay
  Widget _buildPlacementOverlay(FloorAnchoredTile tile) {
    return Container(
      width: tile.size,
      height: tile.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        gradient: RadialGradient(
          colors: [
            Colors.blue.withValues(alpha: 0.3),
            Colors.blue.withValues(alpha: 0.1),
            Colors.transparent,
          ],
          stops: const [0.0, 0.7, 1.0],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.add,
          color: Colors.blue,
          size: 24,
        ),
      ),
    );
  }

  /// Build grid preview
  Widget _buildGridPreview() {
    return AnimatedBuilder(
      animation: detectionAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: 0.3 + (detectionAnimation.value * 0.2),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.green.withValues(alpha: 0.5),
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter for grout lines
class GroutLinesPainter extends CustomPainter {
  final Color groutColor;
  final double tileSize;

  GroutLinesPainter({
    required this.groutColor,
    required this.tileSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = groutColor.withValues(alpha: 0.8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Vertical lines
    for (int i = 1; i < 3; i++) {
      final x = (tileSize / 3) * i;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, tileSize),
        paint,
      );
    }

    // Horizontal lines
    for (int i = 1; i < 3; i++) {
      final y = (tileSize / 3) * i;
      canvas.drawLine(
        Offset(0, y),
        Offset(tileSize, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for brick pattern
class BrickPatternPainter extends CustomPainter {
  final double tileSize;

  BrickPatternPainter({
    required this.tileSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Brick pattern lines
    final brickHeight = tileSize / 4;
    final brickWidth = tileSize / 2;

    for (int row = 0; row < 4; row++) {
      final y = row * brickHeight;
      final offset = (row % 2) * (brickWidth / 2);

      // Draw bricks in this row
      for (int col = 0; col < 3; col++) {
        final x = offset + (col * brickWidth);
        canvas.drawRect(
          Rect.fromLTWH(x, y, brickWidth, brickHeight),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for diagonal pattern
class DiagonalPatternPainter extends CustomPainter {
  final double tileSize;

  DiagonalPatternPainter({
    required this.tileSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Diagonal lines
    canvas.drawLine(
      Offset(0, tileSize),
      Offset(tileSize, 0),
      paint,
    );

    canvas.drawLine(
      Offset(0, tileSize / 2),
      Offset(tileSize / 2, 0),
      paint,
    );

    canvas.drawLine(
      Offset(tileSize / 2, tileSize),
      Offset(tileSize, tileSize / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
