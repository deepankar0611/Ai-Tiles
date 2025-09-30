import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../providers/tile_provider.dart';
import '../services/screenshot_service.dart';
import '../widgets/floor_anchored_tile_overlay.dart';

/// Floor-Anchored AR Camera Screen
/// Tiles stay anchored to the floor and move with camera perspective
class FloorAnchoredARScreen extends StatefulWidget {
  const FloorAnchoredARScreen({super.key});

  @override
  State<FloorAnchoredARScreen> createState() => _FloorAnchoredARScreenState();
}

class _FloorAnchoredARScreenState extends State<FloorAnchoredARScreen>
    with TickerProviderStateMixin {
  // Camera
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;

  // AR State
  bool _isARInitialized = false;
  bool _isPlaneDetected = false;
  List<FloorAnchoredTile> _placedTiles = [];
  String _arStatus = 'Initializing AR...';
  
  // Animation controllers
  late AnimationController _scanningController;
  late AnimationController _detectionController;
  late Animation<double> _scanningAnimation;
  late Animation<double> _detectionAnimation;

  // Camera tracking
  double _cameraPitch = 0.0; // Up/down rotation
  double _cameraYaw = 0.0;   // Left/right rotation
  double _cameraRoll = 0.0;  // Tilt rotation
  Offset _cameraOffset = Offset.zero; // Camera position offset
  
  // Floor detection
  bool _isFloorDetected = false;
  Offset _floorCenter = Offset.zero;
  double _floorDistance = 2.0; // Estimated distance to floor in meters
  
  // Services
  final ScreenshotService _screenshotService = ScreenshotService();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeCamera();
    _startSensorTracking();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _scanningController.dispose();
    _detectionController.dispose();
    super.dispose();
  }

  /// Initialize animation controllers
  void _initializeAnimations() {
    _scanningController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _detectionController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _scanningAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scanningController,
      curve: Curves.easeInOut,
    ));

    _detectionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _detectionController,
      curve: Curves.elasticOut,
    ));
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
          _startPlaneDetection();
        }
      }
    } catch (e) {
      debugPrint('Failed to initialize camera: $e');
      setState(() {
        _arStatus = 'Failed to initialize camera: $e';
      });
    }
  }

  /// Start sensor tracking for camera movement
  void _startSensorTracking() {
    // Track accelerometer for camera orientation
    accelerometerEvents.listen((AccelerometerEvent event) {
      if (mounted) {
        setState(() {
          // Convert accelerometer data to camera orientation
          _cameraPitch = math.atan2(event.x, math.sqrt(event.y * event.y + event.z * event.z));
          _cameraRoll = math.atan2(event.y, event.z);
        });
      }
    });

    // Track gyroscope for camera rotation
    gyroscopeEvents.listen((GyroscopeEvent event) {
      if (mounted) {
        setState(() {
          _cameraYaw += event.z * 0.1; // Accumulate rotation
        });
      }
    });
  }

  /// Start realistic plane detection simulation
  void _startPlaneDetection() {
    if (_isARInitialized && _cameraController != null) {
      debugPrint('Starting floor detection...');
      
      // Start scanning animation
      _scanningController.repeat();
      
      // Phase 1: Scanning (2 seconds)
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _isARInitialized) {
          debugPrint('Floor detection: Analyzing surface...');
          setState(() {
            _arStatus = 'Analyzing surface... Move device slowly.';
          });
        }
      });
      
      // Phase 2: Detected (3 seconds later)
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted && _isARInitialized) {
          debugPrint('Floor detection: Success!');
          _scanningController.stop();
          _detectionController.forward();
          
          setState(() {
            _isPlaneDetected = true;
            _isFloorDetected = true;
            _floorCenter = Offset(
              MediaQuery.of(context).size.width / 2,
              MediaQuery.of(context).size.height * 0.7, // Floor is typically in lower part of screen
            );
            _arStatus = 'Floor detected! Tap to place tiles.';
          });
        }
      });
    }
  }

  /// Handle tap to place tile with floor anchoring
  void _handleTap(TapDownDetails details) {
    if (!_isPlaneDetected) return;

    final tileProvider = Provider.of<TileProvider>(context, listen: false);
    if (tileProvider.selectedTileImage == null) {
      _showSnackBar('Please select a tile image first');
      return;
    }

    // Convert screen coordinates to floor coordinates
    final floorPosition = _screenToFloorCoordinates(details.localPosition);
    
    _placeTileWithAnimation(floorPosition, tileProvider);
  }

  /// Convert screen coordinates to floor coordinates
  Offset _screenToFloorCoordinates(Offset screenPosition) {
    final screenSize = MediaQuery.of(context).size;
    
    // Calculate perspective offset based on camera angle
    final perspectiveOffset = _calculatePerspectiveOffset(screenPosition);
    
    // Convert to floor coordinates
    final floorX = (screenPosition.dx - screenSize.width / 2) * _floorDistance / 100;
    final floorY = (screenPosition.dy - screenSize.height / 2) * _floorDistance / 100;
    
    return Offset(floorX, floorY);
  }

  /// Calculate perspective offset based on camera angle
  Offset _calculatePerspectiveOffset(Offset screenPosition) {
    final screenSize = MediaQuery.of(context).size;
    
    // Calculate perspective based on camera pitch (up/down angle)
    final perspectiveFactor = math.sin(_cameraPitch);
    
    // Adjust for camera roll (tilt)
    final rollFactor = math.sin(_cameraRoll);
    
    // Calculate offset
    final offsetX = (screenPosition.dx - screenSize.width / 2) * perspectiveFactor * 0.1;
    final offsetY = (screenPosition.dy - screenSize.height / 2) * perspectiveFactor * 0.1;
    
    return Offset(offsetX, offsetY);
  }

  /// Convert floor coordinates back to screen coordinates
  Offset _floorToScreenCoordinates(Offset floorPosition) {
    final screenSize = MediaQuery.of(context).size;
    
    // Calculate perspective offset
    final perspectiveOffset = _calculatePerspectiveOffset(Offset(
      screenSize.width / 2 + floorPosition.dx * 100 / _floorDistance,
      screenSize.height / 2 + floorPosition.dy * 100 / _floorDistance,
    ));
    
    // Convert to screen coordinates
    final screenX = screenSize.width / 2 + floorPosition.dx * 100 / _floorDistance + perspectiveOffset.dx;
    final screenY = screenSize.height / 2 + floorPosition.dy * 100 / _floorDistance + perspectiveOffset.dy;
    
    return Offset(screenX, screenY);
  }

  /// Place tile with realistic animation
  void _placeTileWithAnimation(Offset floorPosition, TileProvider tileProvider) {
    // Create a new placed tile with floor coordinates
    final placedTile = FloorAnchoredTile(
      id: 'tile_${DateTime.now().millisecondsSinceEpoch}',
      floorPosition: floorPosition,
      size: tileProvider.tileSizeInPixels,
      rotation: tileProvider.tileRotation,
      pattern: tileProvider.tilePattern,
      groutColor: tileProvider.groutColor,
      isPlacing: true,
    );

    setState(() {
      _placedTiles.add(placedTile);
    });

    // Simulate placement animation
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          placedTile.isPlacing = false;
        });
        _showSnackBar('Tile placed successfully');
        debugPrint('Tile placed at floor coordinates: $floorPosition');
      }
    });
  }

  /// Place tile grid automatically with floor anchoring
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
      _placedTiles.clear();
      
      // Calculate grid positions in floor coordinates
      final tileSize = tileProvider.tileSizeInPixels;
      final spacing = tileSize + 30; // Realistic spacing
      final gridWidth = tileProvider.gridWidth;
      final gridHeight = tileProvider.gridHeight;
      
      // Place tiles with staggered animation
      for (int x = 0; x < gridWidth; x++) {
        for (int y = 0; y < gridHeight; y++) {
          final floorPosition = Offset(
            (x - gridWidth / 2) * spacing / 100, // Convert to floor coordinates
            (y - gridHeight / 2) * spacing / 100,
          );
          
          final placedTile = FloorAnchoredTile(
            id: 'tile_${x}_${y}',
            floorPosition: floorPosition,
            size: tileSize,
            rotation: tileProvider.tileRotation,
            pattern: tileProvider.tilePattern,
            groutColor: tileProvider.groutColor,
            isPlacing: true,
          );
          
          _placedTiles.add(placedTile);
          
          // Staggered placement animation
          Future.delayed(Duration(milliseconds: (x + y) * 100), () {
            if (mounted) {
              setState(() {
                placedTile.isPlacing = false;
              });
            }
          });
        }
      }
    });

    _showSnackBar('Tile grid placed: ${tileProvider.gridWidth}x${tileProvider.gridHeight} tiles');
    debugPrint('Tile grid placed: ${tileProvider.gridWidth}x${tileProvider.gridHeight} tiles');
  }

  /// Clear all placed tiles
  void _clearAllTiles() {
    setState(() {
      _placedTiles.clear();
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

  /// Reset floor detection
  void _resetFloorDetection() {
    if (_isARInitialized) {
      debugPrint('Floor detection reset');
      setState(() {
        _isPlaneDetected = false;
        _isFloorDetected = false;
        _arStatus = 'Move device to detect floor...';
      });
      _startPlaneDetection();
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
        title: const Text('Floor-Anchored AR Preview'),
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

          // Floor-Anchored Tile Overlay
          if (_isCameraInitialized && _cameraController != null)
            Consumer<TileProvider>(
              builder: (context, tileProvider, child) {
                if (tileProvider.selectedTileImage == null) {
                  return const SizedBox.shrink();
                }

                return FloorAnchoredTileOverlay(
                  tileImage: tileProvider.selectedTileImage!,
                  placedTiles: _placedTiles,
                  isPlaneDetected: _isPlaneDetected,
                  scanningAnimation: _scanningAnimation,
                  detectionAnimation: _detectionAnimation,
                  cameraPitch: _cameraPitch,
                  cameraYaw: _cameraYaw,
                  cameraRoll: _cameraRoll,
                  floorToScreenCoordinates: _floorToScreenCoordinates,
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
      trailingWidget = AnimatedBuilder(
        animation: _scanningAnimation,
        builder: (context, child) {
          return Transform.rotate(
            angle: _scanningAnimation.value * 2 * math.pi,
            child: const Icon(
              Icons.radar,
              color: Colors.white,
              size: 16,
            ),
          );
        },
      );
    } else {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
      trailingWidget = AnimatedBuilder(
        animation: _detectionAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: 0.8 + (_detectionAnimation.value * 0.4),
            child: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 16,
            ),
          );
        },
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.5),
          width: 1,
        ),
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
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Floor-Anchored AR',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildInfoRow('Size', tileProvider.tileSizeDisplay, Icons.straighten),
              _buildInfoRow('Pattern', tileProvider.tilePatternDisplay, Icons.grid_view),
              _buildInfoRow('Grout', tileProvider.groutColorDisplay, Icons.palette),
              _buildInfoRow('Rotation', tileProvider.tileRotationDisplay, Icons.rotate_right),
              _buildInfoRow('Grid', tileProvider.gridSizeDisplay, Icons.grid_on),
              _buildInfoRow('Placed', '${_placedTiles.length} tiles', Icons.layers),
              _buildInfoRow('Camera', 'Pitch: ${(_cameraPitch * 180 / math.pi).toStringAsFixed(1)}°', Icons.camera_alt),
            ],
          ),
        );
      },
    );
  }

  /// Build info row
  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white70,
            size: 14,
          ),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const Spacer(),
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
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _placedTiles.isNotEmpty ? _clearAllTiles : null,
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear All'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Reset button
          if (_isARInitialized && _isPlaneDetected) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _resetFloorDetection,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Floor Detection'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange,
                  side: const BorderSide(color: Colors.orange),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          
          // Instructions
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _isPlaneDetected 
                  ? 'Tiles are anchored to the floor. Move camera to see perspective changes.'
                  : 'Move your device around to detect the floor surface',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

/// Data class for floor-anchored tiles
class FloorAnchoredTile {
  final String id;
  final Offset floorPosition; // Position in floor coordinates
  final double size;
  final double rotation;
  final String pattern;
  final String groutColor;
  bool isPlacing;

  FloorAnchoredTile({
    required this.id,
    required this.floorPosition,
    required this.size,
    required this.rotation,
    required this.pattern,
    required this.groutColor,
    this.isPlacing = false,
  });
}
