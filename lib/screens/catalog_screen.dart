import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tile_provider.dart';
import '../services/tile_catalog_service.dart';

/// Catalog screen for browsing sample tiles
/// Phase 3: Browse and select tiles from the sample catalog
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TileCatalogService _catalogService = TileCatalogService();
  final TextEditingController _searchController = TextEditingController();
  
  List<TileCatalogItem> _filteredTiles = [];
  String _selectedCategory = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Load tile catalog
  Future<void> _loadCatalog() async {
    try {
      await _catalogService.loadCatalog();
      setState(() {
        _filteredTiles = _catalogService.tiles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading catalog: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Filter tiles based on search and category
  void _filterTiles() {
    String query = _searchController.text;
    
    if (query.isEmpty && _selectedCategory.isEmpty) {
      _filteredTiles = _catalogService.tiles;
    } else if (query.isNotEmpty && _selectedCategory.isEmpty) {
      _filteredTiles = _catalogService.searchTiles(query);
    } else if (query.isEmpty && _selectedCategory.isNotEmpty) {
      _filteredTiles = _catalogService.filterByCategory(_selectedCategory);
    } else {
      // Both search and category filter
      List<TileCatalogItem> categoryFiltered = _catalogService.filterByCategory(_selectedCategory);
      _filteredTiles = categoryFiltered.where((tile) =>
          tile.name.toLowerCase().contains(query.toLowerCase()) ||
          tile.description.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tile Catalog'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 2,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search and filter section
                _buildSearchAndFilter(),
                
                // Tiles grid
                Expanded(
                  child: _filteredTiles.isEmpty
                      ? const Center(
                          child: Text(
                            'No tiles found',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        )
                      : _buildTilesGrid(),
                ),
              ],
            ),
    );
  }

  /// Build search and filter section
  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search tiles...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _filterTiles();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) => _filterTiles(),
          ),
          
          const SizedBox(height: 12),
          
          // Category filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryChip('All', ''),
                const SizedBox(width: 8),
                ..._catalogService.categories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildCategoryChip(category.name, category.id),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build category filter chip
  Widget _buildCategoryChip(String label, String categoryId) {
    final bool isSelected = _selectedCategory == categoryId;
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedCategory = selected ? categoryId : '';
        });
        _filterTiles();
      },
      selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }

  /// Build tiles grid
  Widget _buildTilesGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: _filteredTiles.length,
      itemBuilder: (context, index) {
        final tile = _filteredTiles[index];
        return _buildTileCard(tile);
      },
    );
  }

  /// Build individual tile card
  Widget _buildTileCard(TileCatalogItem tile) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _selectTile(tile),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tile preview
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: tile.colorObject,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: Stack(
                  children: [
                    // Tile pattern simulation
                    _buildTilePattern(tile),
                    
                    // Price badge
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          tile.price,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Tile info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tile.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tile.category,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tile.size,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build tile pattern simulation
  Widget _buildTilePattern(TileCatalogItem tile) {
    return CustomPaint(
      painter: TilePatternPainter(
        color: tile.colorObject,
        texture: tile.texture,
      ),
      size: Size.infinite,
    );
  }

  /// Select tile and navigate back
  void _selectTile(TileCatalogItem tile) {
    final tileProvider = Provider.of<TileProvider>(context, listen: false);
    
    // Set the selected catalog tile
    tileProvider.setSelectedCatalogTile(tile.id);
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: ${tile.name}'),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'Use in AR',
          textColor: Colors.white,
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}

/// Custom painter for tile patterns
class TilePatternPainter extends CustomPainter {
  final Color color;
  final String texture;

  TilePatternPainter({
    required this.color,
    required this.texture,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.black.withValues(alpha: 0.1);

    switch (texture.toLowerCase()) {
      case 'marble':
        _drawMarblePattern(canvas, size, paint);
        break;
      case 'wood':
        _drawWoodPattern(canvas, size, paint);
        break;
      case 'stone':
        _drawStonePattern(canvas, size, paint);
        break;
      case 'glass':
        _drawGlassPattern(canvas, size, paint);
        break;
      default:
        _drawDefaultPattern(canvas, size, paint);
    }
  }

  void _drawMarblePattern(Canvas canvas, Size size, Paint paint) {
    // Draw marble veining
    final Path path = Path();
    path.moveTo(0, size.height * 0.3);
    path.quadraticBezierTo(size.width * 0.3, size.height * 0.1, size.width * 0.7, size.height * 0.4);
    path.quadraticBezierTo(size.width, size.height * 0.7, size.width * 0.8, size.height);
    canvas.drawPath(path, paint);
  }

  void _drawWoodPattern(Canvas canvas, Size size, Paint paint) {
    // Draw wood grain
    for (double y = 0; y < size.height; y += 8) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y + 2),
        paint,
      );
    }
  }

  void _drawStonePattern(Canvas canvas, Size size, Paint paint) {
    // Draw stone texture
    for (int i = 0; i < 10; i++) {
      final double x = (size.width / 10) * i;
      final double y = (size.height / 10) * (i % 2);
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  void _drawGlassPattern(Canvas canvas, Size size, Paint paint) {
    // Draw glass reflections
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.2, size.height * 0.2, size.width * 0.6, size.height * 0.6),
      paint,
    );
  }

  void _drawDefaultPattern(Canvas canvas, Size size, Paint paint) {
    // Draw simple grid
    for (double x = 0; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(TilePatternPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.texture != texture;
  }
}
