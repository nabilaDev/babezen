import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../baby/domain/models/baby_model.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../domain/models/menu_model.dart';
import '../providers/menu_provider.dart';
import '../../../../core/providers/auth_provider.dart';

class SavedMenusWidget extends ConsumerStatefulWidget {
  final List<BabyModel> babies;

  const SavedMenusWidget({
    super.key,
    required this.babies,
  });

  @override
  ConsumerState<SavedMenusWidget> createState() => _SavedMenusWidgetState();
}

class _SavedMenusWidgetState extends ConsumerState<SavedMenusWidget> with TickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  MenuFilter _selectedFilter = MenuFilter.all;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Barre de recherche et filtres
        _buildSearchAndFilters(),
        const SizedBox(height: 20),
        
        // Onglets
        Container(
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
            children: [
              TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF667eea),
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: const Color(0xFF667eea),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.history),
                    text: 'Historique',
                  ),
                  Tab(
                    icon: Icon(Icons.bookmark),
                    text: 'Favoris',
                  ),
                ],
              ),
              SizedBox(
                height: 400,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildHistoryTab(),
                    _buildFavoritesTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        children: [
          // Barre de recherche
          TextField(
            decoration: InputDecoration(
              hintText: 'Rechercher un menu...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF667eea)),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.clear, color: Colors.grey),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF667eea), width: 2),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 16),
          
          // Filtres
          Row(
            children: [
              const Text(
                'Filtrer par:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: MenuFilter.values.map((filter) {
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_getFilterLabel(filter)),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                          },
                          selectedColor: const Color(0xFF667eea).withOpacity(0.2),
                          checkmarkColor: const Color(0xFF667eea),
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter 
                                ? const Color(0xFF667eea) 
                                : Colors.grey[700],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final menusAsync = ref.watch(menusByParentProvider(currentUser.id));
    
    return menusAsync.when(
      data: (menus) {
        final filteredMenus = _getFilteredMenus(menus);
        
        if (filteredMenus.isEmpty) {
          return _buildEmptyState(
            'Aucun menu dans l\'historique',
            'Vos menus générés apparaîtront ici',
            Icons.history,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: filteredMenus.length,
          itemBuilder: (context, index) {
            final menu = filteredMenus[index];
            return _buildMenuCard(menu, false);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildFavoritesTab() {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final favoritesAsync = ref.watch(favoriteMenusProvider(currentUser.id));
    
    return favoritesAsync.when(
      data: (favorites) {
        if (favorites.isEmpty) {
          return _buildEmptyState(
            'Aucun menu favori',
            'Marquez vos menus préférés pour les retrouver facilement',
            Icons.bookmark,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final menu = favorites[index];
            return _buildMenuCard(menu, true);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildMenuCard(MenuModel menu, bool isFavorite) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // Header du menu
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF667eea).withOpacity(0.1),
                  const Color(0xFF764ba2).withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF667eea).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    color: Color(0xFF667eea),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menu.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pour ${menu.babyId} • ${_getPeriodLabel(menu.period)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    if (menu.isFavorite)
                      const Icon(
                        Icons.star,
                        color: Color(0xFFff9800),
                        size: 20,
                      ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (menu.generatedBy == true || menu.aiNotes != null)
                            ? const Color(0xFF10B981).withOpacity(0.1)
                            : const Color(0xFF2196f3).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        (menu.generatedBy == true || menu.aiNotes != null) ? 'IA' : 'Manuel',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: (menu.generatedBy == true || menu.aiNotes != null)
                              ? const Color(0xFF10B981)
                              : const Color(0xFF2196f3),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Contenu du menu
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Informations du menu
                Row(
                  children: [
                    _buildInfoChip(Icons.calendar_today, _formatDate(menu.createdAt)),
                    const SizedBox(width: 8),
                    _buildInfoChip(Icons.local_fire_department, '${_calculateTotalCalories(menu)} cal/jour'),
                    const SizedBox(width: 8),
                    _buildInfoChip(Icons.restaurant, '${menu.days.length * 4} repas'),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Description
                Text(
                  menu.aiNotes ?? 'Menu personnalisé généré par IA',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Tags
                if (menu.allergies.isNotEmpty || menu.intolerances.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...menu.allergies.map((allergy) => _buildTag('Allergie: $allergy', const Color(0xFFEF4444))),
                      ...menu.intolerances.map((intolerance) => _buildTag('Intolérance: $intolerance', const Color(0xFFff9800))),
                      _buildTag(_getDietTypeLabel(menu.dietType), const Color(0xFF10B981)),
                      _buildTag(_getNutritionGoalLabel(menu.nutritionGoal), const Color(0xFF667eea)),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // TODO: Voir le menu
                          context.go('/menu-detail/${menu.id}');
                        },
                        icon: const Icon(Icons.visibility, size: 16),
                        label: const Text('Voir'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF667eea),
                          side: const BorderSide(color: Color(0xFF667eea)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // TODO: Réutiliser le menu
                        },
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Réutiliser'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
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
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Aller à la génération de menu
                context.go('/menu-generation');
              },
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Générer un menu'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<MenuModel> _getFilteredMenus(List<MenuModel> menus) {
    var filtered = menus;
    
    // Filtrage par recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((menu) =>
          menu.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (menu.aiNotes?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          menu.allergies.any((allergy) => allergy.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          menu.intolerances.any((intolerance) => intolerance.toLowerCase().contains(_searchQuery.toLowerCase()))
      ).toList();
    }
    
    // Filtrage par type
    switch (_selectedFilter) {
      case MenuFilter.all:
        break;
      case MenuFilter.aiGenerated:
        filtered = filtered.where((menu) => menu.aiNotes != null).toList();
        break;
      case MenuFilter.manual:
        filtered = filtered.where((menu) => menu.aiNotes == null).toList();
        break;
      case MenuFilter.favorites:
        filtered = filtered.where((menu) => menu.isFavorite).toList();
        break;
      case MenuFilter.recent:
        // Filtrer les menus des 30 derniers jours
        final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
        filtered = filtered.where((menu) => menu.createdAt.isAfter(thirtyDaysAgo)).toList();
        break;
    }
    
    return filtered;
  }


  String _getFilterLabel(MenuFilter filter) {
    switch (filter) {
      case MenuFilter.all:
        return 'Tous';
      case MenuFilter.aiGenerated:
        return 'IA';
      case MenuFilter.manual:
        return 'Manuel';
      case MenuFilter.favorites:
        return 'Favoris';
      case MenuFilter.recent:
        return 'Récent';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  int _calculateTotalCalories(MenuModel menu) {
    int totalCalories = 0;
    for (final day in menu.days) {
      for (final meal in day.meals) {
        totalCalories += meal.calories;
      }
    }
    return totalCalories ~/ menu.days.length; // Moyenne par jour
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _getPeriodLabel(MenuPeriod period) {
    switch (period) {
      case MenuPeriod.oneWeek:
        return '1 Semaine';
      case MenuPeriod.twoWeeks:
        return '2 Semaines';
      case MenuPeriod.oneMonth:
        return '1 Mois';
    }
  }

  String _getDietTypeLabel(DietType dietType) {
    switch (dietType) {
      case DietType.omnivore:
        return 'Omnivore';
      case DietType.vegetarian:
        return 'Végétarien';
      case DietType.vegan:
        return 'Végan';
      case DietType.glutenFree:
        return 'Sans gluten';
      case DietType.lactoseFree:
        return 'Sans lactose';
    }
  }

  String _getNutritionGoalLabel(NutritionGoal goal) {
    switch (goal) {
      case NutritionGoal.weightGain:
        return 'Prise de poids';
      case NutritionGoal.weightLoss:
        return 'Perte de poids';
      case NutritionGoal.maintenance:
        return 'Maintien';
      case NutritionGoal.balanced:
        return 'Équilibre général';
      case NutritionGoal.immuneBoost:
        return 'Renforcement immunitaire';
      case NutritionGoal.digestion:
        return 'Amélioration digestion';
    }
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Recharger les données
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


enum MenuFilter { all, aiGenerated, manual, favorites, recent }
