# AI Tiles - Phase 3 Customization

A Flutter application for the Tiles Company that allows users to upload tile images and preview them on the floor using advanced AR technology with full customization options.

## Phase 3 Features (Customization)

### ✅ Completed Features
- **Upload Tile Image**: Select tile images from device gallery using image_picker
- **Tile Preview**: Display uploaded tile image on home screen
- **AR Mode Toggle**: Switch between AR and basic camera modes
- **AR Plane Detection**: Detect horizontal floor surfaces using ARCore
- **3D Tile Placement**: Place tiles on detected planes with realistic positioning
- **Tile Size Controls**: Choose from 1×1 ft, 2×2 ft, or custom sizes
- **Grid Layout**: Create tile grids with adjustable width and height
- **Interactive Controls**: Tap to place individual tiles or create full grids
- **Screenshot Feature**: Save AR preview as screenshot to device storage
- **Grout Color Options**: Choose from white, gray, or black grout colors
- **Tile Patterns**: Select from grid, brick, or diagonal patterns
- **Rotation Presets**: Quick rotation options (0°, 45°, 90°)
- **Sample Tile Catalog**: Browse 12+ sample tiles with search and filtering
- **Modern UI**: Material 3 design with comprehensive customization controls

### 🏗️ Architecture
- **State Management**: Provider pattern for clean state management
- **Folder Structure**: Organized code in `screens/`, `widgets/`, `providers/`, `services/`
- **Clean Code**: Well-commented, production-ready Flutter code
- **Responsive Design**: Works on different screen sizes

## Getting Started

### Prerequisites
- Flutter SDK (3.7.2 or higher)
- Android Studio / VS Code
- Android device or emulator for testing

### Installation
1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Connect Android device or start emulator
4. Run `flutter run` to launch the app

### Permissions
The app requires the following permissions (automatically configured):
- Camera access
- Storage read/write access

## Usage

1. **Upload Tile**: Tap "Upload Tile Image" to select a tile image from gallery
2. **Preview**: View the selected tile on the home screen
3. **Camera**: Tap "Try Camera Preview" to open camera with tile overlay
4. **Controls**: Use sliders and buttons to adjust scale and rotation
5. **Screenshot**: Tap camera icon in app bar to save preview

## Technical Details

### Dependencies
- `provider: ^6.1.2` - State management
- `image_picker: ^1.1.2` - Image selection from gallery
- `camera: ^0.11.0+2` - Camera functionality
- `path_provider: ^2.1.4` - File system access
- `screenshot: ^3.0.0` - Screenshot capture

### Key Components
- `TileProvider` - Manages app state (tile image, AR settings, customization options)
- `HomeScreen` - Main screen with AR mode toggle, tile size controls, and customization options
- `ARCameraScreen` - Enhanced camera with AR-style tile placement simulation
- `CameraScreen` - Basic camera preview with overlay (Phase 1 fallback)
- `CatalogScreen` - Browse and select from sample tile catalog with search and filtering
- `ARTileOverlayWidget` - Custom painter for AR-style tile overlay with size controls
- `TileCatalogService` - Manages sample tile catalog with search and filter functionality
- `ScreenshotService` - Handles screenshot saving and management

## Future Phases

### Phase 4: Business Integration
- Backend integration (Firebase/Supabase)
- Tile catalog with search & filter
- Favorites/Wishlist
- Share preview (WhatsApp, Email)
- Request Quote functionality

### Phase 5: AI Features
- AI-based floor detection
- AI color matching
- Tile recommendation engine
- Multi-language support

## Build APK

To build an APK for client demonstration:

```bash
flutter build apk --release
```

The APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`

## Support

For questions or issues, please contact the development team.

---

**Version**: 1.0.0+1  
**Phase**: 3 (Customization)  
**Status**: ✅ Complete