import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../baby/domain/models/baby_model.dart';
import '../../../../core/providers/baby_provider.dart';
import '../../domain/models/manual_menu_model.dart';
import '../providers/manual_menu_provider.dart';
import '../widgets/manual_menu_card.dart';
import '../widgets/manual_menu_filters.dart';
import '../../data/test_data/add_test_menus.dart';

class ManualMenusPage extends ConsumerStatefulWidget {
  const ManualMenusPage({super.key});

  @override
  ConsumerState<ManualMenusPage> createState() => _ManualMenusPageState();
}

class _ManualMenusPageState extends ConsumerState<ManualMenusPage> {
  String _selectedFilter = 'Tous';
  String _searchQuery = '';
  String _selectedDifficulty = 'Tous';
  String _selectedCuisine = 'Tous';
  List<String> _selectedTags = [];
  BabyModel? _selectedBaby;

  @override
  Widget build(BuildContext context) {
    final babiesAsync = ref.watch(babiesProvider);
    final selectedBaby = ref.watch(selectedBabyProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 900;
    final isTablet = screenWidth >= 900 && screenWidth < 1200;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Menus Manuels',
          style: TextStyle(
            fontSize: isMobile ? 20 : 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E293B),
          ),
        ),
        leading: IconButton(
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF667eea)),
        ),
        actions: [
          if (!isMobile) ...[
            IconButton(
              onPressed: () => _addTestMenus(),
              icon: const Icon(Icons.add_box, color: Color(0xFF10B981)),
              tooltip: 'Ajouter des données de test',
            ),
            IconButton(
              onPressed: () => context.go('/menu-generation'),
              icon: const Icon(Icons.auto_awesome, color: Color(0xFF667eea)),
              tooltip: 'Générer avec IA',
            ),
          ] else ...[
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'add_test') {
                  _addTestMenus();
                } else if (value == 'generate_ai') {
                  context.go('/menu-generation');
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'add_test',
                  child: Row(
                    children: [
                      Icon(Icons.add_box, color: Color(0xFF10B981)),
                      SizedBox(width: 8),
                      Text('Ajouter des données de test'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'generate_ai',
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Color(0xFF667eea)),
                      SizedBox(width: 8),
                      Text('Générer avec IA'),
                    ],
                  ),
                ),
              ],
              icon: const Icon(Icons.more_vert, color: Color(0xFF667eea)),
            ),
          ],
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 900) {
            // Mobile layout
            return _buildMobileLayout(babiesAsync);
          } else if (constraints.maxWidth < 1200) {
            // Tablet layout
            return _buildTabletLayout(babiesAsync);
          } else {
            // Desktop layout
            return _buildDesktopLayout(babiesAsync);
          }
        },
      ),
    );
  }

  Widget _buildMobileLayout(AsyncValue<List<BabyModel>> babiesAsync) {
    return Column(
      children: [
        // Sélection du bébé
        _buildBabySelector(babiesAsync),
        
        // Filtres et recherche
        _buildFiltersAndSearch(),
        
        // Liste des menus
        Expanded(
          child: _buildMenusList(),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(AsyncValue<List<BabyModel>> babiesAsync) {
    return Row(
      children: [
        // Sidebar avec filtres
        Container(
          width: 280,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              right: BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          child: Column(
            children: [
              // Sélection du bébé
              _buildBabySelector(babiesAsync),
              
              // Filtres
              Expanded(
                child: _buildFiltersAndSearch(),
              ),
            ],
          ),
        ),
        
        // Contenu principal
        Expanded(
          child: _buildMenusList(),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(AsyncValue<List<BabyModel>> babiesAsync) {
    return Row(
      children: [
        // Sidebar avec filtres
        Container(
          width: 320,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              right: BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          child: Column(
            children: [
              // Sélection du bébé
              _buildBabySelector(babiesAsync),
              
              // Filtres
              Expanded(
                child: _buildFiltersAndSearch(),
              ),
            ],
          ),
        ),
        
        // Contenu principal
        Expanded(
          child: _buildMenusList(),
        ),
      ],
    );
  }

  Widget _buildBabySelector(AsyncValue<List<BabyModel>> babiesAsync) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sélectionner un bébé',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          babiesAsync.when(
            data: (babies) {
              if (babies.isEmpty) {
                return _buildNoBabiesCard();
              }
              
              return DropdownButtonFormField<BabyModel>(
                value: _selectedBaby,
                decoration: InputDecoration(
                  hintText: 'Choisir un bébé',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF667eea)),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                ),
                items: babies.map((baby) {
                  return DropdownMenuItem<BabyModel>(
                    value: baby,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(0xFF667eea).withOpacity(0.1),
                          child: Text(
                            baby.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF667eea),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              baby.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              '${baby.ageInMonths} mois • ${baby.weight}kg',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (baby) {
                  setState(() {
                    _selectedBaby = baby;
                  });
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Erreur de chargement'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoBabiesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF667eea).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF667eea).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.child_care,
            color: Color(0xFF667eea),
            size: 24,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Aucun profil bébé trouvé. Ajoutez d\'abord un bébé pour voir les menus compatibles.',
              style: TextStyle(
                color: Color(0xFF667eea),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () => context.go('/add-baby'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667eea),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersAndSearch() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Barre de recherche
            TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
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
                  borderSide: const BorderSide(color: Color(0xFF667eea)),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
              ),
            ),
            const SizedBox(height: 12),
            
            // Filtres
            ManualMenuFilters(
              selectedFilter: _selectedFilter,
              selectedDifficulty: _selectedDifficulty,
              selectedCuisine: _selectedCuisine,
              selectedTags: _selectedTags,
              onFilterChanged: (filter) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              onDifficultyChanged: (difficulty) {
                setState(() {
                  _selectedDifficulty = difficulty;
                });
              },
              onCuisineChanged: (cuisine) {
                setState(() {
                  _selectedCuisine = cuisine;
                });
              },
              onTagsChanged: (tags) {
                setState(() {
                  _selectedTags = tags;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenusList() {
    // Utiliser le provider de tous les menus approuvés
    final allMenus = ref.watch(allApprovedMenusProvider);

    return allMenus.when(
      data: (menus) {
        // Appliquer les filtres supplémentaires
        final filteredMenus = _applyFilters(menus);
        
        if (filteredMenus.isEmpty) {
          return _buildEmptyState();
        }
        
        return LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isMobile = screenWidth < 900;
            final isTablet = screenWidth >= 900 && screenWidth < 1200;
            
            if (isMobile) {
              // Mobile: Liste verticale
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredMenus.length,
                itemBuilder: (context, index) {
                  final menu = filteredMenus[index];
                  return ManualMenuCard(
                    menu: menu,
                    baby: _selectedBaby ?? BabyModel(
                      id: 'temp',
                      parentId: 'temp',
                      name: 'Bébé temporaire',
                      birthDate: DateTime.now().subtract(const Duration(days: 365)),
                      weight: 8.0,
                      allergies: [],
                      restrictions: [],
                      createdAt: DateTime.now(),
                    ),
                    onSelect: () => _selectMenu(menu),
                  );
                },
              );
            } else if (isTablet) {
              // Tablet: Grille 2 colonnes
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: filteredMenus.length,
                itemBuilder: (context, index) {
                  final menu = filteredMenus[index];
                  return ManualMenuCard(
                    menu: menu,
                    baby: _selectedBaby ?? BabyModel(
                      id: 'temp',
                      parentId: 'temp',
                      name: 'Bébé temporaire',
                      birthDate: DateTime.now().subtract(const Duration(days: 365)),
                      weight: 8.0,
                      allergies: [],
                      restrictions: [],
                      createdAt: DateTime.now(),
                    ),
                    onSelect: () => _selectMenu(menu),
                  );
                },
              );
            } else {
              // Desktop: Grille 3 colonnes
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: filteredMenus.length,
                itemBuilder: (context, index) {
                  final menu = filteredMenus[index];
                  return ManualMenuCard(
                    menu: menu,
                    baby: _selectedBaby ?? BabyModel(
                      id: 'temp',
                      parentId: 'temp',
                      name: 'Bébé temporaire',
                      birthDate: DateTime.now().subtract(const Duration(days: 365)),
                      weight: 8.0,
                      allergies: [],
                      restrictions: [],
                      createdAt: DateTime.now(),
                    ),
                    onSelect: () => _selectMenu(menu),
                  );
                },
              );
            }
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildNoBabySelected() {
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
                Icons.child_care,
                size: 64,
                color: Color(0xFF667eea),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sélectionnez un bébé',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choisissez un bébé pour voir les menus compatibles',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isMobile = screenWidth < 900;
        
        return Center(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
                  ),
                  child: Icon(
                    Icons.restaurant_menu,
                    size: isMobile ? 48 : 64,
                    color: const Color(0xFF10B981),
                  ),
                ),
                SizedBox(height: isMobile ? 16 : 24),
                Text(
                  'Aucun menu trouvé',
                  style: TextStyle(
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: isMobile ? 4 : 8),
                Text(
                  'Aucun menu manuel ne correspond à vos critères de recherche.\nAjoutez des données de test pour commencer.',
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: isMobile ? 16 : 24),
                if (isMobile) ...[
                  // Mobile: Boutons empilés
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _addTestMenus(),
                          icon: const Icon(Icons.add_box),
                          label: const Text('Ajouter des données de test'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _selectedFilter = 'Tous';
                              _selectedDifficulty = 'Tous';
                              _selectedCuisine = 'Tous';
                              _selectedTags = [];
                            });
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réinitialiser'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF667eea),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Desktop/Tablet: Boutons côte à côte
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _addTestMenus(),
                        icon: const Icon(Icons.add_box),
                        label: const Text('Ajouter des données de test'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _selectedFilter = 'Tous';
                            _selectedDifficulty = 'Tous';
                            _selectedCuisine = 'Tous';
                            _selectedTags = [];
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réinitialiser'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF667eea),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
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
                ref.invalidate(compatibleMenusProvider);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  List<ManualMenuModel> _applyFilters(List<ManualMenuModel> menus) {
    var filteredMenus = menus;

    // Filtre par recherche
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filteredMenus = filteredMenus.where((menu) {
        return menu.title.toLowerCase().contains(query) ||
               menu.description.toLowerCase().contains(query) ||
               menu.tags.any((tag) => tag.toLowerCase().contains(query)) ||
               menu.nutritionistName.toLowerCase().contains(query);
      }).toList();
    }

    // Filtre par difficulté
    if (_selectedDifficulty != 'Tous') {
      filteredMenus = filteredMenus.where((menu) {
        return menu.difficulty == _selectedDifficulty;
      }).toList();
    }

    // Filtre par cuisine
    if (_selectedCuisine != 'Tous') {
      filteredMenus = filteredMenus.where((menu) {
        return menu.cuisine == _selectedCuisine;
      }).toList();
    }

    // Filtre par tags
    if (_selectedTags.isNotEmpty) {
      filteredMenus = filteredMenus.where((menu) {
        return _selectedTags.any((tag) => menu.tags.contains(tag));
      }).toList();
    }

    return filteredMenus;
  }

  void _selectMenu(ManualMenuModel menu) {
    // Incrémenter le compteur d'utilisation
    ref.read(incrementUsageProvider(menu.id));
    
    // Naviguer vers la page de détail du menu
    context.go('/manual-menu-detail', extra: {
      'menu': menu,
      'baby': _selectedBaby,
    });
  }

  Future<void> _addTestMenus() async {
    try {
      // Afficher un dialogue de confirmation
      final shouldAdd = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Ajouter des données de test'),
          content: const Text(
            'Voulez-vous ajouter des menus de test à la base de données ? '
            'Cela vous permettra de tester le système de menus manuels.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Ajouter'),
            ),
          ],
        ),
      );

      if (shouldAdd == true) {
        // Afficher un indicateur de chargement
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Ajout des données de test...'),
              ],
            ),
          ),
        );

        // Ajouter les données de test
        await TestMenusAdder.addTestMenusToFirebase();

        // Fermer le dialogue de chargement
        if (mounted) {
          Navigator.of(context).pop();
        }

        // Afficher un message de succès
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Données de test ajoutées avec succès !'),
              backgroundColor: Color(0xFF10B981),
            ),
          );
        }

        // Rafraîchir la liste des menus
        ref.invalidate(allApprovedMenusProvider);
      }
    } catch (e) {
      // Fermer le dialogue de chargement s'il est ouvert
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Afficher un message d'erreur
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de l\'ajout des données de test: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
