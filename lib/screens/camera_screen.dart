import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:screenshot/screenshot.dart';
import '../providers/tile_provider.dart';
import '../widgets/tile_overlay_widget.dart';
import '../services/screenshot_service.dart';

/// Camera screen for live preview with tile overlay
/// Shows camera feed with tile grid overlay and controls
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  final ScreenshotController _screenshotController = ScreenshotController();
  final ScreenshotService _screenshotService = ScreenshotService();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  /// Initialize camera
  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );

        await _cameraController!.initialize();
        
        if (mounted) {
          setState(() {
            _isInitialized = true;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error initializing camera: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Camera Preview'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Consumer<TileProvider>(
            builder: (context, tileProvider, child) {
              return IconButton(
                onPressed: tileProvider.showOverlay
                    ? () => _takeScreenshot()
                    : null,
                icon: const Icon(Icons.camera_alt_outlined),
                tooltip: 'Take Screenshot',
              );
            },
          ),
        ],
      ),
      body: Consumer<TileProvider>(
        builder: (context, tileProvider, child) {
          if (!_isInitialized || _cameraController == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Initializing Camera...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          }

          return Stack(
            children: [
              // Camera Preview
              Positioned.fill(
                child: CameraPreview(_cameraController!),
              ),

              // Tile Overlay
              if (tileProvider.showOverlay && tileProvider.selectedTileImage != null)
                Positioned.fill(
                  child: TileOverlayWidget(
                    tileImage: tileProvider.selectedTileImage!,
                    scale: tileProvider.tileScale,
                    rotation: tileProvider.tileRotation,
                  ),
                ),

              // Controls Overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Toggle Overlay Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => tileProvider.toggleOverlay(),
                            icon: Icon(
                              tileProvider.showOverlay
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            label: Text(
                              tileProvider.showOverlay
                                  ? 'Hide Overlay'
                                  : 'Show Overlay',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: tileProvider.showOverlay
                                  ? Colors.red
                                  : Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      if (tileProvider.showOverlay) ...[
                        const SizedBox(height: 16),
                        
                        // Scale Controls
                        Row(
                          children: [
                            const Icon(Icons.zoom_out, color: Colors.white),
                            Expanded(
                              child: Slider(
                                value: tileProvider.tileScale,
                                min: 0.1,
                                max: 3.0,
                                divisions: 29,
                                activeColor: Colors.white,
                                inactiveColor: Colors.grey,
                                onChanged: (value) {
                                  tileProvider.updateTileScale(value);
                                },
                              ),
                            ),
                            const Icon(Icons.zoom_in, color: Colors.white),
                          ],
                        ),

                        // Rotation Controls
                        Row(
                          children: [
                            const Icon(Icons.rotate_left, color: Colors.white),
                            Expanded(
                              child: Slider(
                                value: tileProvider.tileRotation,
                                min: 0,
                                max: 360,
                                divisions: 36,
                                activeColor: Colors.white,
                                inactiveColor: Colors.grey,
                                onChanged: (value) {
                                  tileProvider.updateTileRotation(value);
                                },
                              ),
                            ),
                            const Icon(Icons.rotate_right, color: Colors.white),
                          ],
                        ),

                        // Quick Rotation Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildQuickButton(
                              '0°',
                              () => tileProvider.updateTileRotation(0),
                              tileProvider.tileRotation == 0,
                            ),
                            _buildQuickButton(
                              '45°',
                              () => tileProvider.updateTileRotation(45),
                              tileProvider.tileRotation == 45,
                            ),
                            _buildQuickButton(
                              '90°',
                              () => tileProvider.updateTileRotation(90),
                              tileProvider.tileRotation == 90,
                            ),
                            _buildQuickButton(
                              '180°',
                              () => tileProvider.updateTileRotation(180),
                              tileProvider.tileRotation == 180,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Build quick rotation button
  Widget _buildQuickButton(String label, VoidCallback onPressed, bool isSelected) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue : Colors.grey[700],
        foregroundColor: Colors.white,
        minimumSize: const Size(60, 40),
      ),
      child: Text(label),
    );
  }

  /// Take screenshot of the current view
  Future<void> _takeScreenshot() async {
    try {
      final image = await _screenshotController.capture();
      if (image != null) {
        final savedPath = await _screenshotService.saveScreenshot(image);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Screenshot saved to: $savedPath'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'View',
                textColor: Colors.white,
                onPressed: () {
                  // TODO: Open image viewer or gallery
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error taking screenshot: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
