import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/tile_provider.dart';
import 'screens/home_screen.dart';

/// Main entry point for the AI Tiles application
/// Phase 1 MVP: Upload tile image and preview on camera with overlay
void main() {
  runApp(const AITilesApp());
}

/// Root application widget
class AITilesApp extends StatelessWidget {
  const AITilesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TileProvider(),
      child: MaterialApp(
        title: 'AI Tiles',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Use Material 3 design system
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32), // Green theme for tiles
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 2,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          cardTheme: CardTheme(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
