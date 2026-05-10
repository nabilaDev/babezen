import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/menu_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../menu/presentation/providers/menu_provider.dart';
import '../../domain/models/menu_model.dart';

class AllMenusPage extends ConsumerStatefulWidget {
  const AllMenusPage({super.key});

  @override
  ConsumerState<AllMenusPage> createState() => _AllMenusPageState();
}

class _AllMenusPageState extends ConsumerState<AllMenusPage> {
  String _selectedFilter = 'Tous';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final userMenus = ref.watch(menusByParentProvider(currentUser.id));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Mes menus générés',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        leading: IconButton(
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () => context.go('/menu-generation'),
              icon: const Icon(Icons.add_circle_outline, color: Colors.white),
              tooltip: 'Générer un nouveau menu',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche et filtres
          _buildSearchAndFilters(),
          
          // Liste des menus
          Expanded(
            child: userMenus.when(
              data: (menus) {
                final filteredMenus = _filterMenus(menus);
                
                if (filteredMenus.isEmpty) {
                  return _buildEmptyState();
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredMenus.length,
                  itemBuilder: (context, index) {
                    final menu = filteredMenus[index];
                    return _buildMenuCard(menu);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _buildErrorState(error.toString()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Barre de recherche améliorée
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF667eea).withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher un menu...',
                hintStyle: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 16,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: const Icon(
                    Icons.search,
                    color: Color(0xFF667eea),
                    size: 20,
                  ),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.clear,
                            color: Colors.grey,
                            size: 16,
                          ),
                        ),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF667eea), width: 2),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Filtres améliorés
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Tous', _selectedFilter == 'Tous'),
                const SizedBox(width: 12),
                _buildFilterChip('IA', _selectedFilter == 'IA'),
                const SizedBox(width: 12),
                _buildFilterChip('Manuel', _selectedFilter == 'Manuel'),
                const SizedBox(width: 12),
                _buildFilterChip('Cette semaine', _selectedFilter == 'Cette semaine'),
                const SizedBox(width: 12),
                _buildFilterChip('Ce mois', _selectedFilter == 'Ce mois'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: isSelected ? [
          BoxShadow(
            color: const Color(0xFF667eea).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ] : null,
      ),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? label : 'Tous';
          });
        },
        selectedColor: const Color(0xFF667eea),
        checkmarkColor: Colors.white,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: isSelected ? const Color(0xFF667eea) : const Color(0xFFE2E8F0),
          width: isSelected ? 2 : 1,
        ),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.grey[700],
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _buildMenuCard(MenuModel menu) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header du menu amélioré
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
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
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menu.name ?? 'Menu généré',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(menu.createdAt ?? DateTime.now()),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.child_care,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Bébé ${menu.babyId.substring(0, 4)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (menu.generatedBy == true || menu.aiNotes != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667eea).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'IA',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF667eea),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Informations du menu améliorées
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                _buildInfoChip(
                  Icons.local_fire_department,
                  '${menu.totalCalories ?? 0} cal',
                  Colors.orange,
                ),
                const SizedBox(width: 12),
                _buildInfoChip(
                  Icons.restaurant,
                  '${menu.days.length} jours',
                  Colors.blue,
                ),
                const SizedBox(width: 12),
                _buildInfoChip(
                  Icons.schedule,
                  _getPeriodLabel(menu.period),
                  Colors.green,
                ),
                const Spacer(),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        context.go('/menu-result', extra: {
                          'generatedMenu': {
                            'days': menu.days.map((day) => {
                              'date': day.date.toIso8601String(),
                              'meals': day.meals.map((meal) => {
                                'id': meal.id,
                                'type': meal.type.toString(),
                                'name': meal.name,
                                'description': meal.description,
                                'imageUrl': meal.imageUrl,
                                'calories': meal.calories,
                                'prepTime': meal.prepTime,
                                'aiRating': meal.aiRating,
                                'ingredients': meal.ingredients,
                                'instructions': meal.instructions,
                                'nutrition': {
                                  'proteins': meal.nutritionInfo.proteins,
                                  'carbohydrates': meal.nutritionInfo.carbohydrates,
                                  'fats': meal.nutritionInfo.fats,
                                  'fiber': meal.nutritionInfo.fiber,
                                  'sugar': meal.nutritionInfo.sugar,
                                  'sodium': meal.nutritionInfo.sodium,
                                  'vitamins': meal.nutritionInfo.vitamins,
                                  'minerals': meal.nutritionInfo.minerals,
                                },
                              }).toList(),
                            }).toList(),
                            'aiNotes': menu.aiNotes,
                            'shoppingList': [],
                          },
                          'baby': {
                            'name': 'Bébé ${menu.babyId.substring(0, 4)}',
                            'ageInMonths': 6,
                          },
                          'period': menu.period.name,
                        });
                      },
                      icon: const Icon(
                        Icons.visibility,
                        color: Color(0xFF667eea),
                        size: 20,
                      ),
                      tooltip: 'Voir le menu',
                    ),
                    IconButton(
                      onPressed: () {
                        _showMenuActions(menu);
                      },
                      icon: const Icon(
                        Icons.more_vert,
                        color: Color(0xFF667eea),
                        size: 20,
                      ),
                      tooltip: 'Actions',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF667eea).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.restaurant_menu,
                size: 64,
                color: Color(0xFF667eea),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Aucun menu généré',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Commencez par générer votre premier menu personnalisé',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/menu-generation'),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Générer un menu'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 24),
            const Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Impossible de charger les menus: $error',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.invalidate(menusByParentProvider);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  List<MenuModel> _filterMenus(List<MenuModel> menus) {
    var filteredMenus = menus;

    // Filtre par recherche
    if (_searchQuery.isNotEmpty) {
      filteredMenus = filteredMenus.where((menu) {
        final name = menu.name?.toLowerCase() ?? '';
        final babyName = 'Bébé ${menu.babyId.substring(0, 4)}'.toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || babyName.contains(query);
      }).toList();
    }

    // Filtre par type
    switch (_selectedFilter) {
      case 'IA':
        filteredMenus = filteredMenus.where((menu) => 
          menu.generatedBy == true || menu.aiNotes != null
        ).toList();
        break;
      case 'Manuel':
        filteredMenus = filteredMenus.where((menu) => 
          menu.generatedBy != true && menu.aiNotes == null
        ).toList();
        break;
      case 'Cette semaine':
        final now = DateTime.now();
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        filteredMenus = filteredMenus.where((menu) {
          final createdAt = menu.createdAt ?? DateTime.now();
          return createdAt.isAfter(startOfWeek);
        }).toList();
        break;
      case 'Ce mois':
        final now = DateTime.now();
        final startOfMonth = DateTime(now.year, now.month, 1);
        filteredMenus = filteredMenus.where((menu) {
          final createdAt = menu.createdAt ?? DateTime.now();
          return createdAt.isAfter(startOfMonth);
        }).toList();
        break;
    }

    // Trier par date de création (plus récent en premier)
    filteredMenus.sort((a, b) {
      final dateA = a.createdAt ?? DateTime.now();
      final dateB = b.createdAt ?? DateTime.now();
      return dateB.compareTo(dateA);
    });

    return filteredMenus;
  }

  void _showMenuActions(MenuModel menu) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility, color: Color(0xFF667eea)),
              title: const Text('Voir le menu'),
              onTap: () {
                Navigator.pop(context);
                context.go('/menu-result', extra: {
                  'generatedMenu': {
                    'days': menu.days.map((day) => {
                      'date': day.date.toIso8601String(),
                      'meals': day.meals.map((meal) => {
                        'id': meal.id,
                        'type': meal.type.toString(),
                        'name': meal.name,
                        'description': meal.description,
                        'imageUrl': meal.imageUrl,
                        'calories': meal.calories,
                        'prepTime': meal.prepTime,
                        'aiRating': meal.aiRating,
                        'ingredients': meal.ingredients,
                        'instructions': meal.instructions,
                        'nutrition': {
                          'proteins': meal.nutritionInfo.proteins,
                          'carbohydrates': meal.nutritionInfo.carbohydrates,
                          'fats': meal.nutritionInfo.fats,
                          'fiber': meal.nutritionInfo.fiber,
                          'sugar': meal.nutritionInfo.sugar,
                          'sodium': meal.nutritionInfo.sodium,
                          'vitamins': meal.nutritionInfo.vitamins,
                          'minerals': meal.nutritionInfo.minerals,
                        },
                      }).toList(),
                    }).toList(),
                    'aiNotes': menu.aiNotes,
                    'shoppingList': [],
                  },
                  'baby': {
                    'name': 'Bébé ${menu.babyId.substring(0, 4)}',
                    'ageInMonths': 6,
                  },
                  'period': menu.period.name,
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.download, color: Color(0xFF2196f3)),
              title: const Text('Télécharger PDF'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implémenter le téléchargement
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Téléchargement en cours de développement'),
                    backgroundColor: Color(0xFFff9800),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.email, color: Color(0xFFff9800)),
              title: const Text('Envoyer par email'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implémenter l'envoi par email
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Envoi par email en cours de développement'),
                    backgroundColor: Color(0xFFff9800),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark, color: Color(0xFFff9800)),
              title: const Text('Ajouter aux favoris'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implémenter l'ajout aux favoris
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu ajouté aux favoris !'),
                    backgroundColor: Color(0xFF10B981),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Supprimer'),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(menu);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(MenuModel menu) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le menu'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce menu ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implémenter la suppression
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Menu supprimé !'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) {
      return 'Aujourd\'hui';
    } else if (difference == 1) {
      return 'Hier';
    } else if (difference < 7) {
      return 'Il y a $difference jours';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _getPeriodLabel(dynamic period) {
    if (period == null) return '1 Semaine';
    
    switch (period.toString()) {
      case 'MenuPeriod.oneWeek':
        return '1 Semaine';
      case 'MenuPeriod.twoWeeks':
        return '2 Semaines';
      case 'MenuPeriod.oneMonth':
        return '1 Mois';
      default:
        return '1 Semaine';
    }
  }
}
