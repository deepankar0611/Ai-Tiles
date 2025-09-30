import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/tile_provider.dart';
import 'camera_screen.dart';
import 'ar_camera_screen.dart';
import 'enhanced_ar_camera_screen.dart';
import 'floor_anchored_ar_screen.dart';
import 'catalog_screen.dart';

/// Home screen for the Tiles Company app
/// Allows users to upload tile images and navigate to camera preview
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Tiles'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 2,
      ),
      body: Consumer<TileProvider>(
        builder: (context, tileProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // App Title and Description
                const SizedBox(height: 20),
                Text(
                  'Welcome to AI Tiles',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Upload a tile image and preview it on your floor using AR technology',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // Tile Preview Section
                if (tileProvider.selectedTileImage != null) ...[
                  Text(
                    'Selected Tile:',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        tileProvider.selectedTileImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Upload Tile Button
                ElevatedButton.icon(
                  onPressed: () => _pickTileImage(context, tileProvider),
                  icon: const Icon(Icons.upload),
                  label: Text(
                    tileProvider.selectedTileImage != null
                        ? 'Change Tile Image'
                        : 'Upload Tile Image',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Browse Catalog Button
                OutlinedButton.icon(
                  onPressed: () => _navigateToCatalog(context),
                  icon: const Icon(Icons.store),
                  label: const Text('Browse Sample Tiles'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // AR Mode Toggle
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Preview Mode',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Switch(
                            value: tileProvider.useAR,
                            onChanged: tileProvider.isTileReady
                                ? (value) => tileProvider.setARMode(value)
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tileProvider.useAR
                            ? 'AR Mode: Place tiles on detected floor surfaces'
                            : 'Basic Mode: Overlay tiles on camera view',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      if (tileProvider.useAR) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Real AR (IKEA-style)',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                            Switch(
                              value: tileProvider.useRealAR,
                              onChanged: tileProvider.isTileReady
                                  ? (value) => tileProvider.setRealARMode(value)
                                  : null,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tileProvider.useRealAR
                              ? 'Floor-anchored AR with camera tracking'
                              : 'Simulated AR with overlay',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Tile Size Controls (AR Mode only)
                if (tileProvider.useAR) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tile Size',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildSizeButton('1×1 ft', '1x1', tileProvider, context),
                            const SizedBox(width: 6),
                            _buildSizeButton('2×2 ft', '2x2', tileProvider, context),
                            const SizedBox(width: 6),
                            _buildSizeButton('Custom', 'custom', tileProvider, context),
                          ],
                        ),
                        if (tileProvider.tileSizePreset == 'custom') ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Text('Size: ', style: TextStyle(fontSize: 12)),
                              Expanded(
                                child: Slider(
                                  value: tileProvider.tileSizeInFeet,
                                  min: 0.1,
                                  max: 5.0,
                                  divisions: 49,
                                  onChanged: (value) {
                                    tileProvider.setCustomTileSize(value);
                                  },
                                ),
                              ),
                              Text(tileProvider.tileSizeDisplay, style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Phase 3: Customization Controls
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Customization',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Grout Color
                      Row(
                        children: [
                          const Text('Grout: ', style: TextStyle(fontSize: 12)),
                          _buildGroutButton('White', 'white', tileProvider, context),
                          const SizedBox(width: 6),
                          _buildGroutButton('Gray', 'gray', tileProvider, context),
                          const SizedBox(width: 6),
                          _buildGroutButton('Black', 'black', tileProvider, context),
                        ],
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Tile Pattern
                      Row(
                        children: [
                          const Text('Pattern: ', style: TextStyle(fontSize: 12)),
                          _buildPatternButton('Grid', 'grid', tileProvider, context),
                          const SizedBox(width: 6),
                          _buildPatternButton('Brick', 'brick', tileProvider, context),
                          const SizedBox(width: 6),
                          _buildPatternButton('Diagonal', 'diagonal', tileProvider, context),
                        ],
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Rotation
                      Row(
                        children: [
                          const Text('Rotation: ', style: TextStyle(fontSize: 12)),
                          _buildRotationButton('0°', '0°', tileProvider, context),
                          const SizedBox(width: 6),
                          _buildRotationButton('45°', '45°', tileProvider, context),
                          const SizedBox(width: 6),
                          _buildRotationButton('90°', '90°', tileProvider, context),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Try Camera Button
                ElevatedButton.icon(
                  onPressed: tileProvider.isTileReady
                      ? () => _navigateToCamera(context, tileProvider)
                      : null,
                  icon: Icon(tileProvider.useAR 
                      ? (tileProvider.useRealAR ? Icons.view_in_ar : Icons.view_in_ar_outlined)
                      : Icons.camera_alt),
                  label: Text(tileProvider.useAR 
                      ? (tileProvider.useRealAR ? 'Try Floor-Anchored AR' : 'Try Simulated AR Preview')
                      : 'Try Camera Preview'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: tileProvider.isTileReady
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                    foregroundColor: tileProvider.isTileReady
                        ? Theme.of(context).colorScheme.onPrimary
                        : Colors.white,
                  ),
                ),

                if (!tileProvider.isTileReady) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Please upload a tile image first',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],

                const SizedBox(height: 40),

                // App Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Theme.of(context).colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Phase 3 Customization',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Grout colors • Tile patterns • Rotation presets • Sample catalog',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20), // Add bottom padding
              ],
            ),
          );
        },
      ),
    );
  }

  /// Pick tile image from gallery
  Future<void> _pickTileImage(BuildContext context, TileProvider tileProvider) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        tileProvider.setSelectedTileImage(File(image.path));
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tile image uploaded successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Build size button
  Widget _buildSizeButton(String label, String preset, TileProvider tileProvider, BuildContext context) {
    final bool isSelected = tileProvider.tileSizePreset == preset;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => tileProvider.setTileSizePreset(preset),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
          foregroundColor: isSelected 
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          minimumSize: const Size(0, 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 11)),
      ),
    );
  }

  /// Navigate to camera screen (AR or basic)
  void _navigateToCamera(BuildContext context, TileProvider tileProvider) {
    if (tileProvider.useAR) {
      if (tileProvider.useRealAR) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const FloorAnchoredARScreen(),
          ),
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const ARCameraScreen(),
          ),
        );
      }
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const CameraScreen(),
        ),
      );
    }
  }

  /// Navigate to catalog screen
  void _navigateToCatalog(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CatalogScreen(),
      ),
    );
  }

  /// Build grout color button
  Widget _buildGroutButton(String label, String color, TileProvider tileProvider, BuildContext context) {
    final bool isSelected = tileProvider.groutColor == color;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => tileProvider.setGroutColor(color),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
          foregroundColor: isSelected 
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          minimumSize: const Size(0, 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10)),
      ),
    );
  }

  /// Build pattern button
  Widget _buildPatternButton(String label, String pattern, TileProvider tileProvider, BuildContext context) {
    final bool isSelected = tileProvider.tilePattern == pattern;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => tileProvider.setTilePattern(pattern),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
          foregroundColor: isSelected 
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          minimumSize: const Size(0, 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10)),
      ),
    );
  }

  /// Build rotation button
  Widget _buildRotationButton(String label, String preset, TileProvider tileProvider, BuildContext context) {
    final bool isSelected = tileProvider.tileRotationDisplay == label;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => tileProvider.setRotationPreset(preset),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
          foregroundColor: isSelected 
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
          minimumSize: const Size(0, 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10)),
      ),
    );
  }
}
