import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShoppingListWidget extends ConsumerStatefulWidget {
  final Map<String, dynamic> menuData;

  const ShoppingListWidget({
    super.key,
    required this.menuData,
  });

  @override
  ConsumerState<ShoppingListWidget> createState() => _ShoppingListWidgetState();
}

class _ShoppingListWidgetState extends ConsumerState<ShoppingListWidget> {
  List<ShoppingItem> _shoppingItems = [];
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _generateShoppingList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Liste de courses',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _regenerateList,
            icon: const Icon(Icons.refresh, color: Color(0xFF667eea)),
            tooltip: 'Régénérer la liste',
          ),
          IconButton(
            onPressed: _shareList,
            icon: const Icon(Icons.share, color: Color(0xFF667eea)),
            tooltip: 'Partager',
          ),
        ],
      ),
      body: _isGenerating
          ? _buildGeneratingState()
          : _buildShoppingList(),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildGeneratingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
          ),
          const SizedBox(height: 24),
          const Text(
            'Génération de la liste de courses...',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Analyse des ingrédients nécessaires',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec statistiques
          _buildListHeader(),
          const SizedBox(height: 24),
          
          // Catégories d'ingrédients
          _buildCategoriesList(),
        ],
      ),
    );
  }

  Widget _buildListHeader() {
    final totalItems = _shoppingItems.length;
    final checkedItems = _shoppingItems.where((item) => item.isChecked).length;
    final estimatedCost = _calculateEstimatedCost();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shopping_cart,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Liste de courses générée',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Basée sur votre menu personnalisé',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildHeaderStat('Articles', '$totalItems', Icons.list),
              const SizedBox(width: 16),
              _buildHeaderStat('Achetés', '$checkedItems/$totalItems', Icons.check_circle),
              const SizedBox(width: 16),
              _buildHeaderStat('Coût estimé', '${estimatedCost.toStringAsFixed(0)} TND', Icons.monetization_on),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList() {
    final categories = _groupItemsByCategory();

    return Column(
      children: categories.entries.map((entry) {
        return _buildCategorySection(entry.key, entry.value);
      }).toList(),
    );
  }

  Widget _buildCategorySection(String category, List<ShoppingItem> items) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de la catégorie
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getCategoryColor(category).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getCategoryIcon(category),
                  color: _getCategoryColor(category),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _getCategoryColor(category),
                  ),
                ),
                const Spacer(),
                Text(
                  '${items.length} articles',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Liste des articles
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildShoppingItem(item);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingItem(ShoppingItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: item.isChecked,
            onChanged: (checked) {
              setState(() {
                item.isChecked = checked ?? false;
              });
            },
            activeColor: const Color(0xFF667eea),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: item.isChecked ? Colors.grey[500] : const Color(0xFF1E293B),
                    decoration: item.isChecked ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (item.quantity.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Quantité: ${item.quantity}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                if (item.notes.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.notes,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (item.estimatedPrice > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${item.estimatedPrice.toStringAsFixed(0)} TND',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF10B981),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    final checkedItems = _shoppingItems.where((item) => item.isChecked).length;
    final totalItems = _shoppingItems.length;
    final progress = totalItems > 0 ? checkedItems / totalItems : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barre de progression
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$checkedItems/$totalItems',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _clearAll,
                  icon: const Icon(Icons.clear_all, size: 18),
                  label: const Text('Tout effacer'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _markAllAsChecked,
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: const Text('Tout cocher'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _generateShoppingList() {
    setState(() {
      _isGenerating = true;
    });

    // Simuler la génération
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _shoppingItems = _getMockShoppingItems();
        });
      }
    });
  }

  void _regenerateList() {
    _generateShoppingList();
  }

  void _shareList() {
    // TODO: Implémenter le partage
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Partage de la liste en cours de développement'),
        backgroundColor: Color(0xFFff9800),
      ),
    );
  }

  void _clearAll() {
    setState(() {
      for (var item in _shoppingItems) {
        item.isChecked = false;
      }
    });
  }

  void _markAllAsChecked() {
    setState(() {
      for (var item in _shoppingItems) {
        item.isChecked = true;
      }
    });
  }

  Map<String, List<ShoppingItem>> _groupItemsByCategory() {
    final Map<String, List<ShoppingItem>> categories = {};
    
    for (var item in _shoppingItems) {
      if (!categories.containsKey(item.category)) {
        categories[item.category] = [];
      }
      categories[item.category]!.add(item);
    }
    
    return categories;
  }

  double _calculateEstimatedCost() {
    return _shoppingItems.fold(0.0, (sum, item) => sum + item.estimatedPrice);
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Fruits & Légumes':
        return const Color(0xFF4caf50);
      case 'Protéines':
        return const Color(0xFFff9800);
      case 'Produits laitiers':
        return const Color(0xFF2196f3);
      case 'Céréales':
        return const Color(0xFF9c27b0);
      case 'Épicerie':
        return const Color(0xFF795548);
      default:
        return const Color(0xFF667eea);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Fruits & Légumes':
        return Icons.eco;
      case 'Protéines':
        return Icons.restaurant;
      case 'Produits laitiers':
        return Icons.local_drink;
      case 'Céréales':
        return Icons.grain;
      case 'Épicerie':
        return Icons.store;
      default:
        return Icons.shopping_basket;
    }
  }

  List<ShoppingItem> _getMockShoppingItems() {
    return [
      ShoppingItem(
        name: 'Pommes',
        quantity: '1 kg',
        category: 'Fruits & Légumes',
        estimatedPrice: 3.5,
        notes: 'Choisir des pommes fermes',
      ),
      ShoppingItem(
        name: 'Carottes',
        quantity: '500g',
        category: 'Fruits & Légumes',
        estimatedPrice: 2.0,
        notes: 'Bio de préférence',
      ),
      ShoppingItem(
        name: 'Poulet',
        quantity: '800g',
        category: 'Protéines',
        estimatedPrice: 8.5,
        notes: 'Filets de poulet',
      ),
      ShoppingItem(
        name: 'Saumon',
        quantity: '600g',
        category: 'Protéines',
        estimatedPrice: 15.0,
        notes: 'Fraîcheur garantie',
      ),
      ShoppingItem(
        name: 'Lait',
        quantity: '1L',
        category: 'Produits laitiers',
        estimatedPrice: 2.5,
        notes: 'Lait entier',
      ),
      ShoppingItem(
        name: 'Fromage blanc',
        quantity: '500g',
        category: 'Produits laitiers',
        estimatedPrice: 4.0,
        notes: 'Nature',
      ),
      ShoppingItem(
        name: 'Riz',
        quantity: '1 kg',
        category: 'Céréales',
        estimatedPrice: 3.0,
        notes: 'Riz complet',
      ),
      ShoppingItem(
        name: 'Pâtes',
        quantity: '500g',
        category: 'Céréales',
        estimatedPrice: 2.5,
        notes: 'Pâtes complètes',
      ),
      ShoppingItem(
        name: 'Huile d\'olive',
        quantity: '500ml',
        category: 'Épicerie',
        estimatedPrice: 6.0,
        notes: 'Extra vierge',
      ),
      ShoppingItem(
        name: 'Sel',
        quantity: '1 paquet',
        category: 'Épicerie',
        estimatedPrice: 1.0,
        notes: 'Sel de mer',
      ),
    ];
  }
}

class ShoppingItem {
  final String name;
  final String quantity;
  final String category;
  final double estimatedPrice;
  final String notes;
  bool isChecked;

  ShoppingItem({
    required this.name,
    required this.quantity,
    required this.category,
    required this.estimatedPrice,
    required this.notes,
    this.isChecked = false,
  });
}
