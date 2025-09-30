import 'dart:io';
import 'package:flutter/material.dart';

/// Provider class for managing tile-related state
/// Handles tile image selection, AR operations, and tile settings
class TileProvider extends ChangeNotifier {
  File? _selectedTileImage;
  bool _isCameraActive = false;
  double _tileScale = 1.0;
  double _tileRotation = 0.0;
  bool _showOverlay = false;
  
  // AR-specific properties
  bool _useAR = true; // Phase 2: Use AR by default
  bool _useRealAR = false; // Use real ARCore/ARKit instead of simulated AR
  double _tileSizeInFeet = 1.0; // Default 1x1 ft tile
  String _tileSizePreset = '1x1'; // 1x1, 2x2, custom
  int _gridWidth = 3;
  int _gridHeight = 3;
  
  // Phase 3: Customization properties
  String _groutColor = 'white'; // white, gray, black
  String _tilePattern = 'grid'; // grid, brick, diagonal
  String _selectedCatalogTile = ''; // ID of selected catalog tile

  // Getters
  File? get selectedTileImage => _selectedTileImage;
  bool get isCameraActive => _isCameraActive;
  double get tileScale => _tileScale;
  double get tileRotation => _tileRotation;
  bool get showOverlay => _showOverlay;
  
  // AR getters
  bool get useAR => _useAR;
  bool get useRealAR => _useRealAR;
  double get tileSizeInFeet => _tileSizeInFeet;
  String get tileSizePreset => _tileSizePreset;
  int get gridWidth => _gridWidth;
  int get gridHeight => _gridHeight;
  
  // Phase 3 getters
  String get groutColor => _groutColor;
  String get tilePattern => _tilePattern;
  String get selectedCatalogTile => _selectedCatalogTile;

  /// Set the selected tile image
  void setSelectedTileImage(File? image) {
    _selectedTileImage = image;
    notifyListeners();
  }

  /// Toggle camera active state
  void toggleCamera() {
    _isCameraActive = !_isCameraActive;
    notifyListeners();
  }

  /// Set camera active state
  void setCameraActive(bool active) {
    _isCameraActive = active;
    notifyListeners();
  }

  /// Update tile scale (zoom in/out)
  void updateTileScale(double scale) {
    _tileScale = scale.clamp(0.1, 3.0); // Limit scale between 0.1x and 3.0x
    notifyListeners();
  }

  /// Update tile rotation
  void updateTileRotation(double rotation) {
    _tileRotation = rotation;
    notifyListeners();
  }

  /// Toggle overlay visibility
  void toggleOverlay() {
    _showOverlay = !_showOverlay;
    notifyListeners();
  }

  /// Set overlay visibility
  void setOverlayVisible(bool visible) {
    _showOverlay = visible;
    notifyListeners();
  }

  /// Reset all settings to default
  void reset() {
    _selectedTileImage = null;
    _isCameraActive = false;
    _tileScale = 1.0;
    _tileRotation = 0.0;
    _showOverlay = false;
    notifyListeners();
  }

  /// Check if tile is ready for preview
  bool get isTileReady => _selectedTileImage != null;

  // AR-specific methods

  /// Toggle between AR and basic camera mode
  void toggleARMode() {
    _useAR = !_useAR;
    notifyListeners();
  }

  /// Set AR mode
  void setARMode(bool useAR) {
    _useAR = useAR;
    notifyListeners();
  }

  /// Set real AR mode
  void setRealARMode(bool useRealAR) {
    _useRealAR = useRealAR;
    notifyListeners();
  }

  /// Set tile size preset
  void setTileSizePreset(String preset) {
    _tileSizePreset = preset;
    switch (preset) {
      case '1x1':
        _tileSizeInFeet = 1.0;
        break;
      case '2x2':
        _tileSizeInFeet = 2.0;
        break;
      case 'custom':
        // Keep current custom size
        break;
    }
    notifyListeners();
  }

  /// Set custom tile size in feet
  void setCustomTileSize(double sizeInFeet) {
    _tileSizeInFeet = sizeInFeet.clamp(0.1, 5.0); // Limit between 0.1 and 5 feet
    _tileSizePreset = 'custom';
    notifyListeners();
  }

  /// Update grid dimensions
  void updateGridSize(int width, int height) {
    _gridWidth = width.clamp(1, 10);
    _gridHeight = height.clamp(1, 10);
    notifyListeners();
  }

  /// Get tile size in pixels (for display)
  double get tileSizeInPixels => _tileSizeInFeet * 100.0; // 1 foot = 100 pixels

  /// Get tile size in meters (for real AR)
  double get tileSizeInMeters => _tileSizeInFeet * 0.3048; // 1 foot = 0.3048 meters

  /// Get formatted tile size string
  String get tileSizeDisplay => '${_tileSizeInFeet.toStringAsFixed(1)} ft';

  /// Get grid size display
  String get gridSizeDisplay => '$_gridWidth × $_gridHeight';

  /// Check if AR is ready
  bool get isARReady => _selectedTileImage != null && _useAR;

  // Phase 3: Customization methods

  /// Set grout color
  void setGroutColor(String color) {
    if (['white', 'gray', 'black'].contains(color)) {
      _groutColor = color;
      notifyListeners();
    }
  }

  /// Set tile pattern
  void setTilePattern(String pattern) {
    if (['grid', 'brick', 'diagonal'].contains(pattern)) {
      _tilePattern = pattern;
      notifyListeners();
    }
  }

  /// Set tile rotation
  void setTileRotation(double rotation) {
    _tileRotation = rotation;
    notifyListeners();
  }

  /// Set rotation preset
  void setRotationPreset(String preset) {
    switch (preset) {
      case '0°':
        _tileRotation = 0.0;
        break;
      case '45°':
        _tileRotation = 45.0;
        break;
      case '90°':
        _tileRotation = 90.0;
        break;
    }
    notifyListeners();
  }

  /// Set selected catalog tile
  void setSelectedCatalogTile(String tileId) {
    _selectedCatalogTile = tileId;
    notifyListeners();
  }

  /// Get grout color as Color object
  Color get groutColorObject {
    switch (_groutColor) {
      case 'white':
        return Colors.white;
      case 'gray':
        return Colors.grey[600]!;
      case 'black':
        return Colors.black;
      default:
        return Colors.white;
    }
  }

  /// Get formatted grout color display
  String get groutColorDisplay {
    switch (_groutColor) {
      case 'white':
        return 'White';
      case 'gray':
        return 'Gray';
      case 'black':
        return 'Black';
      default:
        return 'White';
    }
  }

  /// Get formatted pattern display
  String get tilePatternDisplay {
    switch (_tilePattern) {
      case 'grid':
        return 'Grid';
      case 'brick':
        return 'Brick';
      case 'diagonal':
        return 'Diagonal';
      default:
        return 'Grid';
    }
  }

  /// Get formatted rotation display
  String get tileRotationDisplay => '${_tileRotation.toInt()}°';
}
