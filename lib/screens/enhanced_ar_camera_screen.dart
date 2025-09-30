
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import '../providers/tile_provider.dart';
import '../services/screenshot_service.dart';
import '../widgets/enhanced_ar_tile_overlay_widget.dart';

/// Enhanced AR Camera Screen with realistic AR simulation
/// Provides IKEA-style AR experience with improved plane detection and 3D-like placement
class EnhancedARCameraScreen extends StatefulWidget {
  const EnhancedARCameraScreen({super.key});

  @override
  State<EnhancedARCameraScreen> createState() => _EnhancedARCameraScreenState();
}

class _EnhancedARCameraScreenState extends State<EnhancedARCameraScreen>
    with TickerProviderStateMixin {
  // Camera
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;

  // Enhanced AR State
  bool _isARInitialized = false;
  bool _isPlaneDetected = false;
  List<PlacedTile> _placedTiles = [];
  String _arStatus = 'Initializing AR...';
  
  // Animation controllers for realistic AR effects
  late AnimationController _scanningController;
  late AnimationController _detectionController;
  late Animation<double> _scanningAnimation;
  late Animation<double> _detectionAnimation;

  // Services
  final ScreenshotService _screenshotService = ScreenshotService();

  // AR Simulation State
  bool _isPlacingTile = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeCamera();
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

  /// Start realistic plane detection simulation
  void _startPlaneDetection() {
    if (_isARInitialized && _cameraController != null) {
      debugPrint('Starting enhanced floor detection...');
      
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
            _arStatus = 'Floor detected! Tap to place tiles.';
          });
        }
      });
    }
  }

  /// Handle tap to place tile with realistic AR behavior
  void _handleTap(TapDownDetails details) {
    if (!_isPlaneDetected || _isPlacingTile) return;

    final tileProvider = Provider.of<TileProvider>(context, listen: false);
    if (tileProvider.selectedTileImage == null) {
      _showSnackBar('Please select a tile image first');
      return;
    }

    setState(() {
      _isPlacingTile = true;
    });

    // Simulate realistic tile placement with animation
    _placeTileWithAnimation(details.localPosition, tileProvider);
  }

  /// Place tile with realistic animation
  void _placeTileWithAnimation(Offset position, TileProvider tileProvider) {
    // Create a new placed tile with realistic properties
    final placedTile = PlacedTile(
      id: 'tile_${DateTime.now().millisecondsSinceEpoch}',
      position: position,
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
          _isPlacingTile = false;
        });
        _showSnackBar('Tile placed successfully');
        debugPrint('Tile placed at: $position');
      }
    });
  }

  /// Place tile grid automatically with realistic behavior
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
      
      // Calculate grid positions with realistic spacing
      final screenSize = MediaQuery.of(context).size;
      final centerX = screenSize.width / 2;
      final centerY = screenSize.height / 2;
      
      final tileSize = tileProvider.tileSizeInPixels;
      final spacing = tileSize + 30; // Realistic spacing
      final gridWidth = tileProvider.gridWidth;
      final gridHeight = tileProvider.gridHeight;
      
      // Place tiles with staggered animation
      for (int x = 0; x < gridWidth; x++) {
        for (int y = 0; y < gridHeight; y++) {
          final position = Offset(
            centerX + (x - gridWidth / 2) * spacing,
            centerY + (y - gridHeight / 2) * spacing,
          );
          
          final placedTile = PlacedTile(
            id: 'tile_${x}_${y}',
            position: position,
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
        title: const Text('Enhanced AR Tile Preview'),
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

          // Enhanced AR Tile Overlay
          if (_isCameraInitialized && _cameraController != null)
            Consumer<TileProvider>(
              builder: (context, tileProvider, child) {
                if (tileProvider.selectedTileImage == null) {
                  return const SizedBox.shrink();
                }

                return EnhancedARTileOverlayWidget(
                  tileImage: tileProvider.selectedTileImage!,
                  placedTiles: _placedTiles,
                  isPlaneDetected: _isPlaneDetected,
                  scanningAnimation: _scanningAnimation,
                  detectionAnimation: _detectionAnimation,
                );
              },
            ),

          // Enhanced AR Status Overlay
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: _buildEnhancedARStatus(),
          ),

          // Enhanced Controls Overlay
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: _buildEnhancedControls(),
          ),

          // Enhanced Tile Info Overlay
          Positioned(
            top: 80,
            left: 16,
            right: 16,
            child: _buildEnhancedTileInfo(),
          ),
        ],
      ),
    );
  }

  /// Build enhanced AR status indicator
  Widget _buildEnhancedARStatus() {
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
            angle: _scanningAnimation.value * 2 * 3.14159,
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

  /// Build enhanced tile information overlay
  Widget _buildEnhancedTileInfo() {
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
                    'Tile Settings',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildEnhancedInfoRow('Size', tileProvider.tileSizeDisplay, Icons.straighten),
              _buildEnhancedInfoRow('Pattern', tileProvider.tilePatternDisplay, Icons.grid_view),
              _buildEnhancedInfoRow('Grout', tileProvider.groutColorDisplay, Icons.palette),
              _buildEnhancedInfoRow('Rotation', tileProvider.tileRotationDisplay, Icons.rotate_right),
              _buildEnhancedInfoRow('Grid', tileProvider.gridSizeDisplay, Icons.grid_on),
              _buildEnhancedInfoRow('Placed', '${_placedTiles.length} tiles', Icons.layers),
            ],
          ),
        );
      },
    );
  }

  /// Build enhanced info row
  Widget _buildEnhancedInfoRow(String label, String value, IconData icon) {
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

  /// Build enhanced controls overlay
  Widget _buildEnhancedControls() {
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
                  ? 'Tap on the floor to place individual tiles'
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

/// Data class for placed tiles with enhanced properties
class PlacedTile {
  final String id;
  final Offset position;
  final double size;
  final double rotation;
  final String pattern;
  final String groutColor;
  bool isPlacing;

  PlacedTile({
    required this.id,
    required this.position,
    required this.size,
    required this.rotation,
    required this.pattern,
    required this.groutColor,
    this.isPlacing = false,
  });
}
