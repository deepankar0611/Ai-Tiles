# Real AR Implementation for AI Tiles

## Overview

This implementation adds real ARCore/ARKit functionality to the AI Tiles app, providing IKEA-style AR experiences with actual plane detection and 3D tile placement.

## Key Features

### 1. Real AR Technology
- **ARCore/ARKit Integration**: Uses `ar_flutter_plugin` for native AR functionality
- **Plane Detection**: Automatically detects horizontal surfaces (floors, tables)
- **3D Placement**: Places tiles in real 3D space with proper world coordinates
- **Gesture Controls**: Pan, rotate, and scale tiles with touch gestures

### 2. Enhanced User Experience
- **Real-time Plane Detection**: Visual feedback when surfaces are detected
- **Accurate Measurements**: Tiles are placed with real-world scale (feet/meters)
- **Interactive Manipulation**: Move, rotate, and resize placed tiles
- **Grid Placement**: Place multiple tiles in organized patterns

### 3. Technical Implementation

#### AR Service (`lib/services/ar_service.dart`)
- Manages AR session lifecycle
- Handles plane detection and tracking
- Provides 3D tile placement functionality
- Manages gesture interactions

#### Real AR Camera Screen (`lib/screens/real_ar_camera_screen.dart`)
- ARCore/ARKit camera view
- Real-time plane detection UI
- Tile placement controls
- AR session management

#### Tile Model Service (`lib/services/tile_model_service.dart`)
- Manages 3D tile models
- Handles tile properties (size, pattern, grout color)
- Generates unique tile IDs
- Model validation and caching

## Usage

### 1. Enable Real AR Mode
1. Upload a tile image
2. Toggle "AR Mode" to ON
3. Toggle "Real AR (IKEA-style)" to ON
4. Tap "Try Real AR Preview"

### 2. AR Experience
1. **Initialize**: App checks for ARCore/ARKit support
2. **Detect**: Move device around to detect floor surfaces
3. **Place**: Tap on detected surfaces to place tiles
4. **Manipulate**: Use gestures to move, rotate, or scale tiles
5. **Grid**: Use "Place Grid" for organized tile layouts

### 3. Controls
- **Place Grid**: Places a 3x3 grid of tiles
- **Clear All**: Removes all placed tiles
- **Screenshot**: Captures AR view (when implemented)

## Technical Details

### Dependencies Added
```yaml
ar_flutter_plugin: ^0.7.3  # Real AR functionality
sensors_plus: ^6.0.1       # Device sensors
```

### AR Features
- **Plane Detection**: Horizontal surface detection
- **Hit Testing**: Precise 3D placement coordinates
- **Anchoring**: Stable tile positioning
- **Gestures**: Pan, rotation, and scaling
- **Session Management**: Proper AR lifecycle handling

### Tile Properties
- **Size**: Real-world measurements (feet/meters)
- **Pattern**: Grid, brick, diagonal layouts
- **Grout Color**: White, gray, black options
- **Rotation**: 0°, 45°, 90° presets
- **Grid Layout**: Configurable width/height

## Comparison: Simulated vs Real AR

### Simulated AR (Previous)
- Static overlay on camera view
- Fixed screen coordinates
- No real surface detection
- Limited interaction

### Real AR (New)
- Dynamic 3D placement
- Real-world coordinates
- Actual plane detection
- Full gesture interaction
- IKEA-style experience

## Future Enhancements

1. **3D Models**: Add actual GLB/GLTF tile models
2. **Lighting**: Realistic shadows and lighting
3. **Materials**: PBR materials for realistic rendering
4. **Physics**: Collision detection and physics
5. **Multi-user**: Shared AR experiences
6. **Cloud Anchors**: Persistent AR content

## Requirements

- **Android**: ARCore 1.8+ supported device
- **iOS**: ARKit 2.0+ supported device
- **Permissions**: Camera access required
- **Storage**: Space for 3D models and textures

## Troubleshooting

### AR Not Supported
- Check device compatibility
- Update ARCore/ARKit
- Ensure camera permissions

### Plane Detection Issues
- Ensure good lighting
- Move device slowly
- Point camera at textured surfaces
- Avoid reflective surfaces

### Performance Issues
- Close other apps
- Ensure good battery level
- Use lower resolution models
- Limit number of placed tiles

## Development Notes

The implementation uses placeholder 3D models (`assets/models/tile.glb`) since actual tile models would need to be created or sourced. In a production app, you would:

1. Create 3D models for each tile type
2. Apply textures from uploaded images
3. Generate models with different patterns/colors
4. Optimize models for mobile performance
5. Implement proper material systems

This provides a solid foundation for real AR functionality that can be extended with actual 3D content and advanced features.
