import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Service for managing the tile catalog
/// Loads sample tiles from local JSON and provides search/filter functionality
class TileCatalogService {
  static const String _catalogPath = 'lib/data/sample_tiles.json';
  
  List<TileCatalogItem> _tiles = [];
  List<TileCategory> _categories = [];
  bool _isLoaded = false;

  /// Get all tiles
  List<TileCatalogItem> get tiles => _tiles;

  /// Get all categories
  List<TileCategory> get categories => _categories;

  /// Check if catalog is loaded
  bool get isLoaded => _isLoaded;

  /// Load tile catalog from JSON
  Future<void> loadCatalog() async {
    try {
      final String jsonString = await rootBundle.loadString(_catalogPath);
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      // Load tiles
      _tiles = (jsonData['tiles'] as List)
          .map((tileJson) => TileCatalogItem.fromJson(tileJson))
          .toList();
      
      // Load categories
      _categories = (jsonData['categories'] as List)
          .map((categoryJson) => TileCategory.fromJson(categoryJson))
          .toList();
      
      _isLoaded = true;
    } catch (e) {
      throw Exception('Failed to load tile catalog: $e');
    }
  }

  /// Search tiles by name or description
  List<TileCatalogItem> searchTiles(String query) {
    if (query.isEmpty) return _tiles;
    
    final String lowerQuery = query.toLowerCase();
    return _tiles.where((tile) =>
        tile.name.toLowerCase().contains(lowerQuery) ||
        tile.description.toLowerCase().contains(lowerQuery) ||
        tile.category.toLowerCase().contains(lowerQuery)
    ).toList();
  }

  /// Filter tiles by category
  List<TileCatalogItem> filterByCategory(String categoryId) {
    if (categoryId.isEmpty) return _tiles;
    
    return _tiles.where((tile) => 
        tile.category.toLowerCase() == categoryId.toLowerCase()
    ).toList();
  }

  /// Get tile by ID
  TileCatalogItem? getTileById(String id) {
    try {
      return _tiles.firstWhere((tile) => tile.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get tiles by price range
  List<TileCatalogItem> filterByPriceRange(double minPrice, double maxPrice) {
    return _tiles.where((tile) {
      final double price = tile.priceValue;
      return price >= minPrice && price <= maxPrice;
    }).toList();
  }

  /// Get featured tiles (first 6 tiles)
  List<TileCatalogItem> getFeaturedTiles() {
    return _tiles.take(6).toList();
  }

  /// Get tiles by texture type
  List<TileCatalogItem> filterByTexture(String texture) {
    return _tiles.where((tile) => 
        tile.texture.toLowerCase() == texture.toLowerCase()
    ).toList();
  }
}

/// Model class for tile catalog items
class TileCatalogItem {
  final String id;
  final String name;
  final String category;
  final String description;
  final String size;
  final String price;
  final String color;
  final String texture;
  final String imageUrl;

  TileCatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.size,
    required this.price,
    required this.color,
    required this.texture,
    required this.imageUrl,
  });

  factory TileCatalogItem.fromJson(Map<String, dynamic> json) {
    return TileCatalogItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      size: json['size'] ?? '',
      price: json['price'] ?? '',
      color: json['color'] ?? '#FFFFFF',
      texture: json['texture'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
    );
  }

  /// Get price as double value for filtering
  double get priceValue {
    try {
      // Extract number from price string like "$8.99/sq ft"
      final RegExp priceRegex = RegExp(r'\$(\d+\.?\d*)');
      final Match? match = priceRegex.firstMatch(price);
      if (match != null) {
        return double.parse(match.group(1)!);
      }
    } catch (e) {
      // If parsing fails, return 0
    }
    return 0.0;
  }

  /// Get color as Color object
  Color get colorObject {
    try {
      return Color(int.parse(color.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFFFFFFFF); // Default to white
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'size': size,
      'price': price,
      'color': color,
      'texture': texture,
      'imageUrl': imageUrl,
    };
  }
}

/// Model class for tile categories
class TileCategory {
  final String id;
  final String name;
  final String icon;

  TileCategory({
    required this.id,
    required this.name,
    required this.icon,
  });

  factory TileCategory.fromJson(Map<String, dynamic> json) {
    return TileCategory(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'] ?? 'square',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
    };
  }
}
