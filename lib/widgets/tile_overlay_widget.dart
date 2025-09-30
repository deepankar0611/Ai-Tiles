import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Widget that displays a tile image as a repeated grid pattern overlay
/// Supports scaling and rotation transformations
class TileOverlayWidget extends StatelessWidget {
  final File tileImage;
  final double scale;
  final double rotation;

  const TileOverlayWidget({
    super.key,
    required this.tileImage,
    required this.scale,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: TileOverlayPainter(
        tileImage: tileImage,
        scale: scale,
        rotation: rotation,
      ),
      size: Size.infinite,
    );
  }
}

/// Custom painter for drawing the tile grid overlay
class TileOverlayPainter extends CustomPainter {
  final File tileImage;
  final double scale;
  final double rotation;

  TileOverlayPainter({
    required this.tileImage,
    required this.scale,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate tile size based on scale
    // Base tile size is 100x100 pixels, scaled by the scale factor
    final double baseTileSize = 100.0;
    final double tileSize = baseTileSize * scale;

    // Calculate how many tiles we need to fill the screen
    final int tilesX = (size.width / tileSize).ceil() + 2;
    final int tilesY = (size.height / tileSize).ceil() + 2;

    // Create a paint object for the tile
    final Paint tilePaint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Load and draw the tile image
    _drawTileGrid(canvas, size, tileSize, tilesX, tilesY, tilePaint);
  }

  /// Draw the tile grid pattern
  void _drawTileGrid(
    Canvas canvas,
    Size size,
    double tileSize,
    int tilesX,
    int tilesY,
    Paint paint,
  ) {
    // Create a tile image widget for each tile
    for (int x = 0; x < tilesX; x++) {
      for (int y = 0; y < tilesY; y++) {
        final double tileX = x * tileSize;
        final double tileY = y * tileSize;

        // Only draw tiles that are visible on screen
        if (tileX < size.width + tileSize && tileY < size.height + tileSize) {
          _drawSingleTile(canvas, tileX, tileY, tileSize, paint);
        }
      }
    }
  }

  /// Draw a single tile with rotation
  void _drawSingleTile(
    Canvas canvas,
    double x,
    double y,
    double size,
    Paint paint,
  ) {
    // Save the current canvas state
    canvas.save();

    // Move to the center of the tile for rotation
    final double centerX = x + size / 2;
    final double centerY = y + size / 2;

    // Apply rotation around the center
    canvas.translate(centerX, centerY);
    canvas.rotate(rotation * math.pi / 180);
    canvas.translate(-centerX, -centerY);

    // Create a rounded rectangle for the tile
    final Rect tileRect = Rect.fromLTWH(x, y, size, size);
    final RRect roundedRect = RRect.fromRectAndRadius(
      tileRect,
      const Radius.circular(4.0), // Small corner radius for realistic tile look
    );

    // Draw tile background (light gray)
    paint.color = const Color(0xFFF5F5F5);
    canvas.drawRRect(roundedRect, paint);

    // Draw tile border
    paint.color = const Color(0xFFE0E0E0);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1.0;
    canvas.drawRRect(roundedRect, paint);

    // Draw a simple pattern to simulate tile texture
    _drawTilePattern(canvas, tileRect, paint);

    // Restore the canvas state
    canvas.restore();
  }

  /// Draw a simple pattern on the tile to simulate texture
  void _drawTilePattern(Canvas canvas, Rect tileRect, Paint paint) {
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFFE8E8E8);

    // Draw some diagonal lines to simulate tile texture
    final double spacing = 8.0;
    final double startX = tileRect.left;
    final double startY = tileRect.top;
    final double endX = tileRect.right;
    final double endY = tileRect.bottom;

    // Draw diagonal lines
    for (double i = 0; i < tileRect.width + tileRect.height; i += spacing) {
      final double x1 = startX + i;
      final double y1 = startY;
      final double x2 = startX;
      final double y2 = startY + i;

      if (x1 <= endX && y2 <= endY) {
        canvas.drawLine(
          Offset(x1, y1),
          Offset(x2, y2),
          paint,
        );
      }
    }

    // Draw some dots for texture
    paint.color = const Color(0xFFD0D0D0);
    for (double x = tileRect.left + 10; x < tileRect.right; x += 20) {
      for (double y = tileRect.top + 10; y < tileRect.bottom; y += 20) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(TileOverlayPainter oldDelegate) {
    return oldDelegate.scale != scale ||
        oldDelegate.rotation != rotation ||
        oldDelegate.tileImage.path != tileImage.path;
  }
}

/// Alternative implementation using Image widget for actual tile images
/// This is a more advanced version that would load the actual tile image
class AdvancedTileOverlayWidget extends StatelessWidget {
  final File tileImage;
  final double scale;
  final double rotation;

  const AdvancedTileOverlayWidget({
    super.key,
    required this.tileImage,
    required this.scale,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double tileSize = 100.0 * scale;
        final int tilesX = (constraints.maxWidth / tileSize).ceil() + 2;
        final int tilesY = (constraints.maxHeight / tileSize).ceil() + 2;

        return Stack(
          children: [
            for (int x = 0; x < tilesX; x++)
              for (int y = 0; y < tilesY; y++)
                Positioned(
                  left: x * tileSize,
                  top: y * tileSize,
                  child: Transform.rotate(
                    angle: rotation * math.pi / 180,
                    child: SizedBox(
                      width: tileSize,
                      height: tileSize,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4.0),
                        child: Image.file(
                          tileImage,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
