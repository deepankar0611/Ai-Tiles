import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import '../providers/tile_provider.dart';
import '../services/screenshot_service.dart';
import '../widgets/ar_tile_overlay_widget.dart';

/// AR Camera Screen with simulated AR functionality
/// Provides Flipkart-style AR experience with plane detection simulation
class ARCameraScreen extends StatefulWidget {
  const ARCameraScreen({super.key});

  @override
  State<ARCameraScreen> createState() => _ARCameraScreenState();
}

class _ARCameraScreenState extends State<ARCameraScreen> {
  // Camera
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;

  // AR Simulation State
  bool _isARInitialized = false;
  bool _isPlaneDetected = false;
  List<Offset> _placedTilePositions = [];
  String _arStatus = 'Initializing AR...';

  // Services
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
            _isCameraInitialized = true;
            _isARInitialized = true;
            _arStatus = 'AR initialized. Move device to detect floor...';
          });
          _simulatePlaneDetection();
        }
      }
    } catch (e) {
      debugPrint('Failed to initialize camera: $e');
      setState(() {
        _arStatus = 'Failed to initialize camera: $e';
      });
    }
  }

  /// Simulate plane detection with realistic timing
  void _simulatePlaneDetection() {
    if (_isARInitialized && _cameraController != null) {
      debugPrint('Starting floor detection simulation...');
      
      // Phase 1: Scanning (1 second)
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted && _isARInitialized) {
          debugPrint('Floor detection: Scanning...');
          setState(() {
            _arStatus = 'Scanning for floor... Move device slowly.';
          });
        }
      });
      
      // Phase 2: Detected (2 seconds later)
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _isARInitialized) {
          debugPrint('Floor detection: Success!');
          setState(() {
            _isPlaneDetected = true;
            _arStatus = 'Floor detected! Tap to place tiles.';
          });
        }
      });
    } else {
      debugPrint('Cannot start floor detection - camera not initialized');
    }
  }

  /// Handle tap to place tile
  void _handleTap(TapDownDetails details) {
    if (!_isPlaneDetected) return;

    final tileProvider = Provider.of<TileProvider>(context, listen: false);
    if (tileProvider.selectedTileImage == null) {
      _showSnackBar('Please select a tile image first');
      return;
    }

    setState(() {
      _placedTilePositions.add(details.localPosition);
    });

    _showSnackBar('Tile placed successfully');
    debugPrint('Tile placed at: ${details.localPosition}');
  }

  /// Place tile grid automatically
  void _placeTileGrid() {
    final tileProvider = Provider.of<TileProvider>(context, listen: false);
    
    if (tileProvider.selectedTileImage == null) {
      _showSnackBar('Please select a tile image first');
      return;
    }

    if (!_isPlaneDetected) {
      _showSnackBar('No floor detected. Move device to detect floor first.');
      return;
    }

    setState(() {
      _placedTilePositions.clear();
      
      // Calculate grid positions
      final screenSize = MediaQuery.of(context).size;
      final centerX = screenSize.width / 2;
      final centerY = screenSize.height / 2;
      
      final tileSize = tileProvider.tileSizeInPixels;
      final spacing = tileSize + 20; // 20px spacing
      final gridWidth = tileProvider.gridWidth;
      final gridHeight = tileProvider.gridHeight;
      
      for (int x = 0; x < gridWidth; x++) {
        for (int y = 0; y < gridHeight; y++) {
          final position = Offset(
            centerX + (x - gridWidth / 2) * spacing,
            centerY + (y - gridHeight / 2) * spacing,
          );
          _placedTilePositions.add(position);
        }
      }
    });

    _showSnackBar('Tile grid placed: ${tileProvider.gridWidth}x${tileProvider.gridHeight} tiles');
    debugPrint('Tile grid placed: ${tileProvider.gridWidth}x${tileProvider.gridHeight} tiles');
  }

  /// Clear all placed tiles
  void _clearAllTiles() {
    setState(() {
      _placedTilePositions.clear();
    });
    _showSnackBar('All tiles cleared');
    debugPrint('All tiles cleared');
  }

  /// Take screenshot
  Future<void> _takeScreenshot() async {
    try {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        final image = await _cameraController!.takePicture();
        final imageBytes = await image.readAsBytes();
        await _screenshotService.saveScreenshot(imageBytes);
        _showSnackBar('Screenshot saved to gallery');
      } else {
        _showSnackBar('Camera not ready for screenshot');
      }
    } catch (e) {
      _showSnackBar('Failed to take screenshot: $e');
      debugPrint('Failed to take screenshot: $e');
    }
  }

  /// Manual floor detection
  void _manualFloorDetection() {
    if (_isARInitialized) {
      debugPrint('Manual floor detection triggered');
      setState(() {
        _isPlaneDetected = true;
        _arStatus = 'Floor detected! Tap to place tiles.';
      });
    }
  }

  /// Reset floor detection
  void _resetFloorDetection() {
    if (_isARInitialized) {
      debugPrint('Floor detection reset');
      setState(() {
        _isPlaneDetected = false;
        _arStatus = 'Move device to detect floor...';
      });
      _simulatePlaneDetection();
    }
  }

  /// Show snackbar message
  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Tile Preview'),
        backgroundColor: Colors.black.withValues(alpha: 0.7),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt),
            onPressed: _takeScreenshot,
            tooltip: 'Take Screenshot',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera Preview
          if (_isCameraInitialized && _cameraController != null)
            GestureDetector(
              onTapDown: _handleTap,
              child: CameraPreview(_cameraController!),
            )
          else
            Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),

          // AR Tile Overlay
          if (_isCameraInitialized && _cameraController != null)
            Consumer<TileProvider>(
              builder: (context, tileProvider, child) {
                if (tileProvider.selectedTileImage == null) {
                  return const SizedBox.shrink();
                }

                return ARTileOverlayWidget(
                  tileImage: tileProvider.selectedTileImage!,
                  placedTilePositions: _placedTilePositions,
                  tileSizeInPixels: tileProvider.tileSizeInPixels,
                  gridWidth: tileProvider.gridWidth,
                  gridHeight: tileProvider.gridHeight,
                  isPlaneDetected: _isPlaneDetected,
                );
              },
            ),

          // AR Status Overlay
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: _buildARStatus(),
          ),

          // Controls Overlay
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: _buildControls(),
          ),

          // Tile Info Overlay
          Positioned(
            top: 80,
            left: 16,
            right: 16,
            child: _buildTileInfo(),
          ),
        ],
      ),
    );
  }

  /// Build AR status indicator
  Widget _buildARStatus() {
    Color statusColor;
    IconData statusIcon;
    Widget? trailingWidget;

    if (!_isARInitialized) {
      statusColor = Colors.orange;
      statusIcon = Icons.camera_alt;
      trailingWidget = const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    } else if (!_isPlaneDetected) {
      statusColor = Colors.blue;
      statusIcon = Icons.search;
      trailingWidget = const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    } else {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _arStatus,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (trailingWidget != null) trailingWidget,
        ],
      ),
    );
  }

  /// Build tile information overlay
  Widget _buildTileInfo() {
    return Consumer<TileProvider>(
      builder: (context, tileProvider, child) {
        if (tileProvider.selectedTileImage == null) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tile Settings',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoRow('Size', tileProvider.tileSizeDisplay),
              _buildInfoRow('Pattern', tileProvider.tilePatternDisplay),
              _buildInfoRow('Grout', tileProvider.groutColorDisplay),
              _buildInfoRow('Rotation', tileProvider.tileRotationDisplay),
              _buildInfoRow('Grid', tileProvider.gridSizeDisplay),
            ],
          ),
        );
      },
    );
  }

  /// Build info row
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Build controls overlay
  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isPlaneDetected ? _placeTileGrid : null,
                  icon: const Icon(Icons.grid_on),
                  label: const Text('Place Grid'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _placedTilePositions.isNotEmpty ? _clearAllTiles : null,
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear All'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Manual controls
          if (_isARInitialized && !_isPlaneDetected) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _manualFloorDetection,
                icon: const Icon(Icons.search),
                label: const Text('Detect Floor Manually'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          
          if (_isARInitialized && _isPlaneDetected) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _resetFloorDetection,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Floor Detection'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          
          // Instructions
          Text(
            _isPlaneDetected 
                ? 'Tap on the floor to place individual tiles'
                : 'Move your device around to detect the floor surface',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}