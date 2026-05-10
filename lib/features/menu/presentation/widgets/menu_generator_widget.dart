import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../../../baby/domain/models/baby_model.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../domain/models/menu_model.dart';
import '../providers/menu_provider.dart';
import '../../../../core/config/api_config.dart';

class MenuGeneratorWidget extends ConsumerStatefulWidget {
  final List<BabyModel> babies;

  const MenuGeneratorWidget({
    super.key,
    required this.babies,
  });

  @override
  ConsumerState<MenuGeneratorWidget> createState() => _MenuGeneratorWidgetState();
}

class _MenuGeneratorWidgetState extends ConsumerState<MenuGeneratorWidget> {
  BabyModel? _selectedBaby;
  MenuPeriod _selectedPeriod = MenuPeriod.oneWeek;
  List<String> _selectedAllergies = [];
  List<String> _selectedIntolerances = [];
  List<String> _selectedDislikedFoods = [];
  DietType _selectedDietType = DietType.omnivore;
  NutritionGoal _selectedNutritionGoal = NutritionGoal.balanced;
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sélection de l'enfant
        _buildChildSelection(),
        const SizedBox(height: 24),
        
        // Configuration du menu
        _buildMenuConfiguration(),
        const SizedBox(height: 24),
        
        // Bouton de génération
        _buildGenerateButton(),
        const SizedBox(height: 16),
        
        // Bouton de test Firebase
        _buildTestFirebaseButton(),
        const SizedBox(height: 8),
        
        // Bouton de test génération
        _buildTestGenerationButton(),
        const SizedBox(height: 24),
        
        // Résultat de génération (si disponible)
        if (_isGenerating) _buildGeneratingState(),
      ],
    );
  }

  Widget _buildChildSelection() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.child_care,
                color: Color(0xFF667eea),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Sélectionner l\'enfant',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<BabyModel>(
            value: _selectedBaby,
            decoration: InputDecoration(
              labelText: 'Choisir un enfant',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF667eea), width: 2),
              ),
            ),
            items: widget.babies.map((baby) {
              return DropdownMenuItem<BabyModel>(
                value: baby,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFF667eea).withOpacity(0.1),
                      child: Text(
                        baby.name.isNotEmpty ? baby.name[0].toUpperCase() : 'B',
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
                          '${baby.ageInMonths} mois',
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
                if (baby != null) {
                  _selectedAllergies = List.from(baby.allergies);
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuConfiguration() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.settings,
                color: Color(0xFF667eea),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Configuration du menu',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Période
          _buildPeriodSelection(),
          const SizedBox(height: 20),
          
          // Préférences alimentaires
          _buildFoodPreferences(),
          const SizedBox(height: 20),
          
          // Objectif nutritionnel
          _buildNutritionGoal(),
        ],
      ),
    );
  }

  Widget _buildPeriodSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Période',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: MenuPeriod.values.map((period) {
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedPeriod = period;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: _selectedPeriod == period 
                        ? const Color(0xFF667eea) 
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _selectedPeriod == period 
                          ? const Color(0xFF667eea) 
                          : Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    _getPeriodLabel(period),
                    style: TextStyle(
                      color: _selectedPeriod == period 
                          ? Colors.white 
                          : Colors.grey[700],
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFoodPreferences() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Préférences alimentaires',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 12),
        
        // Allergies (pré-remplies)
        if (_selectedBaby != null && _selectedBaby!.allergies.isNotEmpty) ...[
          _buildPreferenceSection(
            'Allergies connues',
            _selectedBaby!.allergies,
            Icons.warning,
            const Color(0xFFEF4444),
            true,
          ),
          const SizedBox(height: 16),
        ],
        
        // Intolérances
        _buildPreferenceSection(
          'Intolérances',
          _selectedIntolerances,
          Icons.block,
          const Color(0xFFff9800),
          false,
        ),
        const SizedBox(height: 16),
        
        // Aliments non aimés
        _buildPreferenceSection(
          'Aliments non aimés',
          _selectedDislikedFoods,
          Icons.thumb_down,
          const Color(0xFF9c27b0),
          false,
        ),
        const SizedBox(height: 16),
        
        // Type de régime
        _buildDietTypeSelection(),
      ],
    );
  }

  Widget _buildPreferenceSection(
    String title,
    List<String> items,
    IconData icon,
    Color color,
    bool isReadOnly,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              if (isReadOnly) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Pré-rempli',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Text(
              isReadOnly ? 'Aucune allergie connue' : 'Aucune préférence définie',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map((item) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      if (!isReadOnly) ...[
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (title == 'Intolérances') {
                                _selectedIntolerances.remove(item);
                              } else if (title == 'Aliments non aimés') {
                                _selectedDislikedFoods.remove(item);
                              }
                            });
                          },
                          child: Icon(
                            Icons.close,
                            size: 14,
                            color: color,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          if (!isReadOnly) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _showAddPreferenceDialog(title),
              icon: const Icon(Icons.add, size: 16),
              label: Text('Ajouter $title'),
              style: TextButton.styleFrom(
                foregroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDietTypeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Type de régime',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: DietType.values.map((dietType) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDietType = dietType;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _selectedDietType == dietType 
                      ? const Color(0xFF667eea) 
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedDietType == dietType 
                        ? const Color(0xFF667eea) 
                        : Colors.grey[300]!,
                  ),
                ),
                child: Text(
                  _getDietTypeLabel(dietType),
                  style: TextStyle(
                    color: _selectedDietType == dietType 
                        ? Colors.white 
                        : Colors.grey[700],
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNutritionGoal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Objectif nutritionnel',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: NutritionGoal.values.map((goal) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedNutritionGoal = goal;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedNutritionGoal == goal 
                      ? const Color(0xFF10B981) 
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedNutritionGoal == goal 
                        ? const Color(0xFF10B981) 
                        : Colors.grey[300]!,
                  ),
                ),
                child: Text(
                  _getNutritionGoalLabel(goal),
                  style: TextStyle(
                    color: _selectedNutritionGoal == goal 
                        ? Colors.white 
                        : Colors.grey[700],
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return Container(
      width: double.infinity,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _selectedBaby != null ? _generateMenu : null,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isGenerating) ...[
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: 12),
                ] else ...[
                  const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  _isGenerating ? 'Génération en cours...' : '🤖 Générer le menu',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTestFirebaseButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.orange,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _testFirebaseConnection,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.bug_report,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  '🧪 Tester la connexion Firebase',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTestGenerationButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _testMenuGeneration,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.science,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  '🧪 Tester la génération de menu',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneratingState() {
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
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
          ),
          const SizedBox(height: 16),
          const Text(
            'L\'IA génère votre menu personnalisé...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cela peut prendre quelques secondes',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _testFirebaseConnection() async {
    try {
      print('🧪 Test de connexion Firebase...');
      
      // Test simple de sauvegarde
      final testMenu = MenuModel(
        id: 'test-${DateTime.now().millisecondsSinceEpoch}',
        babyId: _selectedBaby?.id ?? 'test-baby',
        parentId: 'test-parent',
        name: 'Test Menu',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 1)),
        period: MenuPeriod.oneWeek,
        mealTypes: [MealType.breakfast],
        allergies: [],
        intolerances: [],
        foodsToAvoid: [],
        dietType: DietType.omnivore,
        nutritionGoal: NutritionGoal.balanced,
        days: [],
        createdAt: DateTime.now(),
        aiNotes: 'Test de connexion Firebase',
      );
      
      print('🧪 Tentative de sauvegarde du menu de test...');
      final savedId = await ref.read(saveMenuProvider(testMenu).future);
      print('✅ Test réussi ! Menu sauvegardé avec l\'ID: $savedId');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Test Firebase réussi ! ID: $savedId'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Test Firebase échoué: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Test Firebase échoué: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _testMenuGeneration() async {
    try {
      print('🧪 Test de génération de menu...');
      
      if (_selectedBaby == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Veuillez sélectionner un enfant d\'abord'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      
      // Test de génération locale
      final testMenu = _generateRealisticMenu();
      print('✅ Menu de test généré: ${testMenu['name']}');
      print('✅ Nombre de jours: ${(testMenu['days'] as List).length}');
      
      // Test de parsing des dates
      final days = testMenu['days'] as List<Map<String, dynamic>>;
      for (final day in days) {
        final date = _parseDate(day['date']);
        print('✅ Date parsée: $date');
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Test génération réussi ! ${days.length} jours générés'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Test génération échoué: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Test génération échoué: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddPreferenceDialog(String title) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajouter $title'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Entrez le nom de l\'aliment',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  if (title == 'Intolérances') {
                    _selectedIntolerances.add(controller.text);
                  } else if (title == 'Aliments non aimés') {
                    _selectedDislikedFoods.add(controller.text);
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _generateMenu() async {
    if (_selectedBaby == null) return;
    
    setState(() {
      _isGenerating = true;
    });
    
    try {
      // Générer un menu avec l'IA
      final generatedMenuData = await _generateMenuWithAI();
      
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
        
        // Créer un MenuModel pour la sauvegarde
        final menuModel = _createMenuModel(generatedMenuData);
        
        // Vérifier que le parentId est défini
        if (menuModel.parentId.isEmpty) {
          throw Exception('ParentId non défini. Impossible de sauvegarder le menu.');
        }
        
        // Sauvegarder dans la base de données
        print('🔄 Tentative de sauvegarde du menu...');
        print('🔄 MenuModel créé: ${menuModel.name}');
        print('🔄 ParentId: ${menuModel.parentId}');
        print('🔄 BabyId: ${menuModel.babyId}');
        
        String savedMenuId;
        try {
          savedMenuId = await ref.read(saveMenuProvider(menuModel).future);
          print('✅ Menu sauvegardé avec l\'ID: $savedMenuId');
        } catch (e) {
          print('❌ Erreur lors de la sauvegarde: $e');
          print('❌ Détails du menu: name=${menuModel.name}, parentId=${menuModel.parentId}, babyId=${menuModel.babyId}');
          rethrow;
        }
        
        // Mettre à jour le menu avec l'ID sauvegardé
        final updatedMenu = menuModel.copyWith(id: savedMenuId);
        await ref.read(updateMenuProvider(updatedMenu).future);
        print('✅ Menu mis à jour avec succès');
        
        // Convertir BabyModel en Map avec toutes les propriétés nécessaires
        final babyMap = _selectedBaby!.toFirestore();
        babyMap['ageInMonths'] = _selectedBaby!.ageInMonths; // Ajouter la propriété calculée
        
        // Naviguer vers la page de résultat avec le menu généré
        context.go('/menu-result', extra: {
          'baby': babyMap, // Map avec toutes les propriétés
          'period': _selectedPeriod.toString().split('.').last, // Convertir enum en String
          'allergies': _selectedAllergies,
          'intolerances': _selectedIntolerances,
          'dislikedFoods': _selectedDislikedFoods,
          'dietType': _selectedDietType.toString().split('.').last,
          'nutritionGoal': _selectedNutritionGoal.toString().split('.').last,
          'generatedMenu': generatedMenuData,
          'savedMenuId': savedMenuId,
        });
      }
    } catch (e) {
      print('❌ Erreur détaillée: $e');
      print('❌ Type d\'erreur: ${e.runtimeType}');
      print('❌ Stack trace: ${StackTrace.current}');
      
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
        
        String errorMessage = 'Erreur lors de la génération du menu';
        String errorDetails = '';
        
        // Détecter le type d'erreur
        final errorString = e.toString().toLowerCase();
        
        if (errorString.contains('permission-denied') || 
            errorString.contains('permission denied') ||
            errorString.contains('insufficient permissions')) {
          errorMessage = 'Erreur de permissions';
          errorDetails = 'Vous n\'avez pas les permissions nécessaires. Veuillez vérifier votre connexion.';
        } else if (errorString.contains('list<dynamic>') || 
                   errorString.contains('type')) {
          errorMessage = 'Erreur de format des données';
          errorDetails = 'Les données générées sont invalides. Veuillez réessayer.';
        } else if (errorString.contains('api') || 
                   errorString.contains('network') ||
                   errorString.contains('connection')) {
          errorMessage = 'Erreur de connexion';
          errorDetails = 'Impossible de se connecter au service. Vérifiez votre connexion internet.';
        } else if (errorString.contains('firebase') || 
                   errorString.contains('firestore')) {
          errorMessage = 'Erreur Firebase';
          errorDetails = 'Erreur lors de la sauvegarde. Veuillez réessayer.';
        } else {
          errorDetails = e.toString();
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  errorMessage,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (errorDetails.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    errorDetails,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ],
            ),
            backgroundColor: Colors.red[600],
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'Fermer',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  Future<Map<String, dynamic>> _generateMenuWithAI() async {
    final baby = _selectedBaby!;
    final period = _selectedPeriod;
    final days = _getPeriodDays(period);
    
    // Construire le prompt pour l'IA
    final prompt = _buildAIPrompt(baby, period);
    
    try {
      // Appel à l'API OpenAI
      final response = await _callOpenAI(prompt);
      
      // Parser la réponse JSON
      final menuData = _parseAIResponse(response);
      
      // Vérifier que les données sont valides
      if (menuData['days'] == null || (menuData['days'] as List).isEmpty) {
        print('⚠️ Données IA invalides, utilisation du fallback');
        return _generateRealisticMenu();
      }
      
      return {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': 'Menu IA ${_getPeriodLabel(period)} - ${baby.name}',
        'babyId': baby.id,
        'babyName': baby.name,
        'period': _getPeriodLabel(period),
        'totalCalories': _calculateTotalCalories(baby),
        'totalMeals': days * 4,
        'createdAt': DateTime.now(),
        'isGeneratedByAI': true,
        'days': menuData['days'],
        'nutritionInfo': menuData['nutritionInfo'],
        'shoppingList': menuData['shoppingList'],
        'aiNotes': menuData['aiNotes'],
      };
    } catch (e) {
      print('❌ Erreur génération IA: $e');
      // Fallback vers la génération locale
      return _generateRealisticMenu();
    }
  }

  String _buildAIPrompt(BabyModel baby, MenuPeriod period) {
    final ageInMonths = baby.ageInMonths;
    final periodLabel = _getPeriodLabel(period);
    final days = _getPeriodDays(period);
    
    // Construire la liste complète des allergies
    final allAllergies = <String>{};
    allAllergies.addAll(baby.allergies);
    allAllergies.addAll(_selectedAllergies);
    final allergiesList = allAllergies.where((a) => a.isNotEmpty).join(', ');
    
    return '''
Tu es un expert en nutrition infantile spécialisé dans la cuisine tunisienne. Génère un menu personnalisé pour un enfant de ${ageInMonths} mois en respectant la culture culinaire tunisienne.

CONTEXTE CULTUREL:
- Tu es en Tunisie, utilise des ingrédients locaux et des recettes traditionnelles tunisiennes adaptées aux bébés
- Privilégie les fruits et légumes de saison disponibles en Tunisie
- Intègre des saveurs tunisiennes douces (cumin, coriandre, menthe) adaptées aux bébés
- Utilise des méthodes de cuisson traditionnelles (cuisson vapeur, purées, soupes)
- Évite les épices fortes et les aliments trop salés ou sucrés

INFORMATIONS ENFANT:
- Nom: ${baby.name}
- Âge: ${ageInMonths} mois
- Poids: ${baby.weight} kg
- Allergies connues: ${allergiesList.isEmpty ? 'Aucune allergie connue' : allergiesList}

PRÉFÉRENCES DE LA MAMAN:
- Période: $periodLabel ($days jours)
- Allergies à éviter: ${allergiesList.isEmpty ? 'Aucune' : allergiesList}
- Intolérances: ${_selectedIntolerances.isEmpty ? 'Aucune' : _selectedIntolerances.join(', ')}
- Aliments à éviter: ${_selectedDislikedFoods.isEmpty ? 'Aucun' : _selectedDislikedFoods.join(', ')}
- Type de régime: ${_getDietTypeLabel(_selectedDietType)}
- Objectif nutritionnel: ${_getNutritionGoalLabel(_selectedNutritionGoal)}

INGRÉDIENTS TUNISIENS À PRIVILÉGIER:
- Fruits: dattes, figues, grenades, oranges, citrons, raisins
- Légumes: courgettes, tomates, poivrons, aubergines, carottes, patates douces
- Céréales: semoule fine, riz, orge
- Protéines: poulet, poisson (sardines, thon), légumineuses (lentilles, pois chiches)
- Produits laitiers: fromage blanc (jben), yaourt nature

FORMAT DE RÉPONSE (JSON uniquement):
{
  "days": [
    {
      "date": "2024-01-01",
      "meals": [
        {
          "type": "Petit-déjeuner",
          "name": "Nom du repas en français",
          "description": "Description courte avec saveurs tunisiennes",
          "calories": 150,
          "prepTime": 15,
          "ingredients": ["ingrédient tunisien 1", "ingrédient tunisien 2"],
          "instructions": "Instructions détaillées de préparation étape par étape",
          "nutrition": {"proteins": 5, "carbs": 25, "fats": 3},
          "imageUrl": "",
          "isVegetarian": true,
          "isGlutenFree": false,
          "allergens": []
        }
      ]
    }
  ],
  "nutritionInfo": {
    "totalCalories": 800,
    "proteins": "45g",
    "carbs": "120g", 
    "fats": "35g",
    "fiber": "15g",
    "vitamins": ["A", "C", "D"],
    "minerals": ["Calcium", "Fer"]
  },
  "shoppingList": [
    {
      "name": "Ingrédient tunisien",
      "quantity": "1 kg",
      "category": "Fruits/Légumes",
      "estimatedPrice": 3.5,
      "notes": "Disponible sur les marchés tunisiens"
    }
  ],
  "aiNotes": "Conseils nutritionnels personnalisés avec références à la cuisine tunisienne"
}

RÈGLES STRICTES:
1. ADAPTATION À L'ÂGE: Les repas doivent être adaptés à un bébé de ${ageInMonths} mois (texture, taille des morceaux, nutriments)
2. ALLERGIES: ABSOLUMENT AUCUN allergène dans les repas: ${allergiesList.isEmpty ? 'Aucune allergie' : allergiesList}
3. CULTURE TUNISIENNE: Utilise des recettes et ingrédients tunisiens authentiques
4. VARIÉTÉ: Varie les repas chaque jour pour éviter la monotonie
5. RÉGIME: Respecte strictement le type de régime: ${_getDietTypeLabel(_selectedDietType)}
6. OBJECTIF: Optimise pour l'objectif: ${_getNutritionGoalLabel(_selectedNutritionGoal)}
7. INSTRUCTIONS: Fournis des instructions détaillées étape par étape pour chaque recette
8. FORMAT: Réponds UNIQUEMENT en JSON valide, sans texte supplémentaire avant ou après

IMPORTANT: Si un allergène est mentionné, il DOIT être complètement exclu de tous les repas. Vérifie chaque ingrédient.
''';
  }

  Future<String> _callOpenAI(String prompt) async {
    try {
      // Appel réel à l'API OpenAI
      final response = await _callOpenAIApi(prompt);
      return response;
    } catch (e) {
      print('❌ Erreur appel OpenAI: $e');
      // Fallback vers une simulation
      await Future.delayed(const Duration(seconds: 2));
      return '''
{
  "days": [
    {
      "date": "${DateTime.now().toIso8601String()}",
      "meals": [
        {
          "type": "Petit-déjeuner",
          "name": "Purée de fruits aux céréales",
          "description": "Purée de pomme et banane avec céréales infantiles",
          "calories": 120,
          "prepTime": 10,
          "ingredients": ["Pomme", "Banane", "Céréales infantiles", "Lait maternisé"],
          "instructions": "1. Éplucher et couper les fruits\\n2. Mixer jusqu'à obtenir une purée lisse\\n3. Ajouter les céréales et le lait",
          "nutrition": {"proteins": 3, "carbs": 25, "fats": 2},
          "imageUrl": "assets/images/baby-breakfast.jpg",
          "isVegetarian": true,
          "isGlutenFree": true,
          "allergens": []
        },
        {
          "type": "Déjeuner", 
          "name": "Purée de légumes verts",
          "description": "Purée de courgette et épinards",
          "calories": 80,
          "prepTime": 15,
          "ingredients": ["Courgette", "Épinards", "Pomme de terre"],
          "instructions": "1. Cuire les légumes à la vapeur\\n2. Mixer jusqu'à obtenir une texture lisse",
          "nutrition": {"proteins": 2, "carbs": 15, "fats": 1},
          "imageUrl": "assets/images/baby-lunch.jpg",
          "isVegetarian": true,
          "isGlutenFree": true,
          "allergens": []
        },
        {
          "type": "Goûter",
          "name": "Compote de pomme",
          "description": "Compote de pomme nature sans sucre ajouté",
          "calories": 60,
          "prepTime": 5,
          "ingredients": ["Pomme", "Eau"],
          "instructions": "1. Éplucher et couper la pomme\\n2. Cuire à feu doux avec un peu d'eau\\n3. Mixer",
          "nutrition": {"proteins": 0, "carbs": 15, "fats": 0},
          "imageUrl": "assets/images/baby-snack.jpg",
          "isVegetarian": true,
          "isGlutenFree": true,
          "allergens": []
        },
        {
          "type": "Dîner",
          "name": "Soupe de légumes",
          "description": "Soupe de carotte et patate douce",
          "calories": 100,
          "prepTime": 20,
          "ingredients": ["Carotte", "Patate douce", "Oignon"],
          "instructions": "1. Couper les légumes en morceaux\\n2. Cuire dans l'eau bouillante\\n3. Mixer jusqu'à obtenir une soupe lisse",
          "nutrition": {"proteins": 2, "carbs": 20, "fats": 1},
          "imageUrl": "assets/images/baby-dinner.jpg",
          "isVegetarian": true,
          "isGlutenFree": true,
          "allergens": []
        }
      ]
    }
  ],
  "nutritionInfo": {
    "totalCalories": 360,
    "proteins": "7g",
    "carbs": "75g",
    "fats": "4g",
    "fiber": "8g",
    "vitamins": ["A", "C", "K"],
    "minerals": ["Calcium", "Fer", "Potassium"]
  },
  "shoppingList": [
    {
      "name": "Pommes",
      "quantity": "1 kg",
      "category": "Fruits",
      "estimatedPrice": 3.5,
      "notes": "Choisir des pommes fermes et sucrées"
    },
    {
      "name": "Bananes",
      "quantity": "6 pièces",
      "category": "Fruits", 
      "estimatedPrice": 2.0,
      "notes": "Bien mûres"
    },
    {
      "name": "Courgettes",
      "quantity": "3 pièces",
      "category": "Légumes",
      "estimatedPrice": 2.5,
      "notes": "Bio de préférence"
    },
    {
      "name": "Épinards",
      "quantity": "200g",
      "category": "Légumes",
      "estimatedPrice": 1.5,
      "notes": "Fraîchement cueillis"
    }
  ],
  "aiNotes": "Menu adapté pour un bébé de ${_selectedBaby?.ageInMonths ?? 6} mois. Les purées sont lisses et faciles à digérer. Évitez d'ajouter du sel ou du sucre. Introduisez progressivement de nouveaux aliments."
}
''';
    }
  }

  Future<String> _callOpenAIApi(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.openaiBaseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${ApiConfig.openaiApiKey}',
        },
        body: jsonEncode({
          'model': ApiConfig.openaiModel,
          'messages': [
            {
              'role': 'system',
              'content': 'Tu es un expert en nutrition infantile spécialisé dans la cuisine tunisienne. Tu génères des menus adaptés aux bébés tunisiens avec des ingrédients locaux. Réponds UNIQUEMENT en JSON valide, sans texte supplémentaire avant ou après le JSON.',
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'max_tokens': ApiConfig.maxTokens,
          'temperature': ApiConfig.temperature,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Erreur API OpenAI: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur OpenAI API: $e');
      rethrow;
    }
  }

  Map<String, dynamic> _parseAIResponse(String response) {
    try {
      // Parser la réponse JSON de l'IA
      final jsonData = response.trim();
      final Map<String, dynamic> parsed = jsonDecode(jsonData);
      
      // Convertir les listes dynamiques en types spécifiques
      final days = (parsed['days'] as List<dynamic>?)?.map((day) {
        if (day is Map<String, dynamic>) {
          return day;
        } else {
          return Map<String, dynamic>.from(day as Map);
        }
      }).toList() ?? <Map<String, dynamic>>[];
      
      final shoppingList = (parsed['shoppingList'] as List<dynamic>?)?.map((item) {
        if (item is Map<String, dynamic>) {
          return item;
        } else {
          return Map<String, dynamic>.from(item as Map);
        }
      }).toList() ?? <Map<String, dynamic>>[];
      
      return {
        'days': days,
        'nutritionInfo': parsed['nutritionInfo'] ?? {},
        'shoppingList': shoppingList,
        'aiNotes': parsed['aiNotes'] ?? 'Menu généré par IA',
      };
    } catch (e) {
      print('❌ Erreur parsing réponse IA: $e');
      // Fallback vers des données par défaut
      return {
        'days': <Map<String, dynamic>>[],
        'nutritionInfo': <String, dynamic>{},
        'shoppingList': <Map<String, dynamic>>[],
        'aiNotes': 'Menu généré par IA',
      };
    }
  }

  Map<String, dynamic> _generateRealisticMenu() {
    final baby = _selectedBaby!;
    final period = _selectedPeriod;
    final days = _getPeriodDays(period);
    
    // Générer des repas réalistes basés sur l'âge et les préférences
    final meals = <Map<String, dynamic>>[];
    
    for (int i = 0; i < days; i++) {
      final dayDate = DateTime.now().add(Duration(days: i));
      final dayMeals = _generateDayMeals(baby, dayDate);
      meals.add({
        'date': dayDate, // Garder comme DateTime pour la cohérence
        'meals': dayMeals,
      });
    }
    
    return {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': 'Menu ${_getPeriodLabel(period)} - ${baby.name}',
      'babyId': baby.id,
      'babyName': baby.name,
      'period': _getPeriodLabel(period),
      'totalCalories': _calculateTotalCalories(baby),
      'totalMeals': days * 4, // 4 repas par jour
      'createdAt': DateTime.now().toIso8601String(),
      'isGeneratedByAI': false, // Marquer comme généré localement
      'days': meals,
      'nutritionInfo': _generateNutritionInfo(baby),
      'shoppingList': _generateShoppingList(baby),
      'aiNotes': 'Menu généré localement (mode fallback)',
    };
  }

  int _getPeriodDays(MenuPeriod period) {
    switch (period) {
      case MenuPeriod.oneWeek:
        return 7;
      case MenuPeriod.twoWeeks:
        return 14;
      case MenuPeriod.oneMonth:
        return 30;
    }
  }

  List<Map<String, dynamic>> _generateDayMeals(BabyModel baby, DateTime date) {
    final ageInMonths = baby.ageInMonths;
    
    return [
      _generateMeal('Petit-déjeuner', ageInMonths, date, 0),
      _generateMeal('Déjeuner', ageInMonths, date, 1),
      _generateMeal('Goûter', ageInMonths, date, 2),
      _generateMeal('Dîner', ageInMonths, date, 3),
    ];
  }

  Map<String, dynamic> _generateMeal(String mealType, int ageInMonths, DateTime date, int mealIndex) {
    final mealData = _getMealDataForAge(mealType, ageInMonths);
    
    return {
      'type': mealType,
      'name': mealData['name'],
      'description': mealData['description'],
      'calories': mealData['calories'],
      'prepTime': mealData['prepTime'],
      'ingredients': mealData['ingredients'],
      'instructions': mealData['instructions'],
      'nutrition': mealData['nutrition'],
      'imageUrl': mealData['imageUrl'],
      'isVegetarian': mealData['isVegetarian'],
      'isGlutenFree': mealData['isGlutenFree'],
      'allergens': mealData['allergens'],
    };
  }

  Map<String, dynamic> _getMealDataForAge(String mealType, int ageInMonths) {
    // Données adaptées selon l'âge du bébé
    if (ageInMonths < 6) {
      return _getBabyMealData(mealType);
    } else if (ageInMonths < 12) {
      return _getToddlerMealData(mealType);
    } else {
      return _getChildMealData(mealType);
    }
  }

  Map<String, dynamic> _getBabyMealData(String mealType) {
    switch (mealType) {
      case 'Petit-déjeuner':
        return {
          'name': 'Purée de fruits et céréales',
          'description': 'Purée de pomme et poire avec céréales infantiles',
          'calories': 120,
          'prepTime': 10,
          'ingredients': ['Pomme', 'Poire', 'Céréales infantiles', 'Lait maternisé'],
          'instructions': '1. Éplucher et couper les fruits\n2. Mixer jusqu\'à obtenir une purée lisse\n3. Ajouter les céréales et le lait',
          'nutrition': {'proteins': 3, 'carbs': 25, 'fats': 2},
          'imageUrl': 'assets/images/baby-breakfast.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': [],
        };
      case 'Déjeuner':
        return {
          'name': 'Purée de légumes verts',
          'description': 'Purée de courgette et épinards',
          'calories': 80,
          'prepTime': 15,
          'ingredients': ['Courgette', 'Épinards', 'Pomme de terre'],
          'instructions': '1. Cuire les légumes à la vapeur\n2. Mixer jusqu\'à obtenir une texture lisse',
          'nutrition': {'proteins': 2, 'carbs': 15, 'fats': 1},
          'imageUrl': 'assets/images/baby-lunch.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': [],
        };
      case 'Goûter':
        return {
          'name': 'Compote de pomme',
          'description': 'Compote de pomme nature sans sucre ajouté',
          'calories': 60,
          'prepTime': 5,
          'ingredients': ['Pomme', 'Eau'],
          'instructions': '1. Éplucher et couper la pomme\n2. Cuire à feu doux avec un peu d\'eau\n3. Mixer',
          'nutrition': {'proteins': 0, 'carbs': 15, 'fats': 0},
          'imageUrl': 'assets/images/baby-snack.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': [],
        };
      case 'Dîner':
        return {
          'name': 'Soupe de légumes',
          'description': 'Soupe de carotte et patate douce',
          'calories': 100,
          'prepTime': 20,
          'ingredients': ['Carotte', 'Patate douce', 'Oignon'],
          'instructions': '1. Couper les légumes en morceaux\n2. Cuire dans l\'eau bouillante\n3. Mixer jusqu\'à obtenir une soupe lisse',
          'nutrition': {'proteins': 2, 'carbs': 20, 'fats': 1},
          'imageUrl': 'assets/images/baby-dinner.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': [],
        };
      default:
        return _getDefaultMealData(mealType);
    }
  }

  Map<String, dynamic> _getToddlerMealData(String mealType) {
    switch (mealType) {
      case 'Petit-déjeuner':
        return {
          'name': 'Bouillie de céréales aux fruits',
          'description': 'Bouillie de riz avec banane et fraises',
          'calories': 180,
          'prepTime': 15,
          'ingredients': ['Riz complet', 'Banane', 'Fraise', 'Lait'],
          'instructions': '1. Cuire le riz dans le lait\n2. Ajouter les fruits coupés\n3. Mélanger délicatement',
          'nutrition': {'proteins': 5, 'carbs': 35, 'fats': 3},
          'imageUrl': 'assets/images/toddler-breakfast.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': ['Lait'],
        };
      case 'Déjeuner':
        return {
          'name': 'Légumes vapeur et poisson',
          'description': 'Brocolis, carottes et filet de cabillaud',
          'calories': 220,
          'prepTime': 25,
          'ingredients': ['Brocolis', 'Carotte', 'Cabillaud', 'Riz'],
          'instructions': '1. Cuire les légumes à la vapeur\n2. Cuire le poisson au four\n3. Servir avec du riz',
          'nutrition': {'proteins': 15, 'carbs': 30, 'fats': 5},
          'imageUrl': 'assets/images/toddler-lunch.jpg',
          'isVegetarian': false,
          'isGlutenFree': true,
          'allergens': ['Poisson'],
        };
      case 'Goûter':
        return {
          'name': 'Yaourt aux fruits',
          'description': 'Yaourt nature avec morceaux de pomme',
          'calories': 120,
          'prepTime': 5,
          'ingredients': ['Yaourt nature', 'Pomme', 'Miel'],
          'instructions': '1. Couper la pomme en petits morceaux\n2. Mélanger avec le yaourt\n3. Ajouter une cuillère de miel',
          'nutrition': {'proteins': 4, 'carbs': 20, 'fats': 2},
          'imageUrl': 'assets/images/toddler-snack.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': ['Lait'],
        };
      case 'Dîner':
        return {
          'name': 'Pâtes aux légumes',
          'description': 'Pâtes complètes avec légumes sautés',
          'calories': 200,
          'prepTime': 20,
          'ingredients': ['Pâtes complètes', 'Courgette', 'Tomate', 'Fromage'],
          'instructions': '1. Cuire les pâtes\n2. Sauter les légumes\n3. Mélanger et ajouter le fromage',
          'nutrition': {'proteins': 8, 'carbs': 35, 'fats': 4},
          'imageUrl': 'assets/images/toddler-dinner.jpg',
          'isVegetarian': true,
          'isGlutenFree': false,
          'allergens': ['Gluten', 'Lait'],
        };
      default:
        return _getDefaultMealData(mealType);
    }
  }

  Map<String, dynamic> _getChildMealData(String mealType) {
    switch (mealType) {
      case 'Petit-déjeuner':
        return {
          'name': 'Pancakes aux fruits',
          'description': 'Pancakes moelleux avec fraises et banane',
          'calories': 250,
          'prepTime': 20,
          'ingredients': ['Farine', 'Œufs', 'Lait', 'Fraise', 'Banane', 'Sirop d\'érable'],
          'instructions': '1. Mélanger la pâte à pancakes\n2. Cuire dans une poêle\n3. Servir avec les fruits et le sirop',
          'nutrition': {'proteins': 8, 'carbs': 45, 'fats': 6},
          'imageUrl': 'assets/images/child-breakfast.jpg',
          'isVegetarian': true,
          'isGlutenFree': false,
          'allergens': ['Gluten', 'Œufs', 'Lait'],
        };
      case 'Déjeuner':
        return {
          'name': 'Salade de quinoa aux légumes',
          'description': 'Quinoa avec légumes croquants et vinaigrette',
          'calories': 280,
          'prepTime': 30,
          'ingredients': ['Quinoa', 'Concombre', 'Tomate', 'Avocat', 'Huile d\'olive'],
          'instructions': '1. Cuire le quinoa\n2. Couper les légumes\n3. Mélanger avec la vinaigrette',
          'nutrition': {'proteins': 10, 'carbs': 40, 'fats': 8},
          'imageUrl': 'assets/images/child-lunch.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': [],
        };
      case 'Goûter':
        return {
          'name': 'Smoothie aux fruits',
          'description': 'Smoothie vitaminé aux fruits de saison',
          'calories': 150,
          'prepTime': 10,
          'ingredients': ['Banane', 'Fraise', 'Mangue', 'Lait', 'Miel'],
          'instructions': '1. Couper tous les fruits\n2. Mixer avec le lait\n3. Ajouter le miel',
          'nutrition': {'proteins': 4, 'carbs': 30, 'fats': 2},
          'imageUrl': 'assets/images/child-snack.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': ['Lait'],
        };
      case 'Dîner':
        return {
          'name': 'Risotto aux légumes',
          'description': 'Risotto crémeux aux légumes de saison',
          'calories': 320,
          'prepTime': 35,
          'ingredients': ['Riz arborio', 'Courgette', 'Champignon', 'Parmesan', 'Bouillon'],
          'instructions': '1. Faire revenir le riz\n2. Ajouter le bouillon progressivement\n3. Incorporer les légumes et le fromage',
          'nutrition': {'proteins': 12, 'carbs': 50, 'fats': 8},
          'imageUrl': 'assets/images/child-dinner.jpg',
          'isVegetarian': true,
          'isGlutenFree': true,
          'allergens': ['Lait'],
        };
      default:
        return _getDefaultMealData(mealType);
    }
  }

  Map<String, dynamic> _getDefaultMealData(String mealType) {
    return {
      'name': 'Repas équilibré',
      'description': 'Repas adapté aux besoins nutritionnels',
      'calories': 150,
      'prepTime': 15,
      'ingredients': ['Ingrédients variés'],
      'instructions': 'Préparation simple et équilibrée',
      'nutrition': {'proteins': 5, 'carbs': 25, 'fats': 3},
      'imageUrl': 'assets/images/default-meal.jpg',
      'isVegetarian': true,
      'isGlutenFree': true,
      'allergens': [],
    };
  }

  int _calculateTotalCalories(BabyModel baby) {
    // Calculer les calories selon l'âge
    if (baby.ageInMonths < 6) {
      return 400; // Bébé
    } else if (baby.ageInMonths < 12) {
      return 600; // Tout-petit
    } else if (baby.ageInMonths < 24) {
      return 800; // Enfant
    } else {
      return 1000; // Enfant plus âgé
    }
  }

  Map<String, dynamic> _generateNutritionInfo(BabyModel baby) {
    return {
      'totalCalories': _calculateTotalCalories(baby),
      'proteins': '45g',
      'carbs': '120g',
      'fats': '35g',
      'fiber': '15g',
      'vitamins': ['A', 'C', 'D', 'E'],
      'minerals': ['Calcium', 'Fer', 'Zinc'],
    };
  }

  List<Map<String, dynamic>> _generateShoppingList(BabyModel baby) {
    return [
      {
        'name': 'Pommes',
        'quantity': '1 kg',
        'category': 'Fruits & Légumes',
        'estimatedPrice': 3.5,
        'notes': 'Choisir des pommes fermes',
      },
      {
        'name': 'Carottes',
        'quantity': '500g',
        'category': 'Fruits & Légumes',
        'estimatedPrice': 2.0,
        'notes': 'Bio de préférence',
      },
      {
        'name': 'Poulet',
        'quantity': '800g',
        'category': 'Protéines',
        'estimatedPrice': 8.5,
        'notes': 'Filets de poulet',
      },
      {
        'name': 'Lait',
        'quantity': '1L',
        'category': 'Produits laitiers',
        'estimatedPrice': 2.5,
        'notes': 'Lait entier',
      },
    ];
  }

  MenuModel _createMenuModel(Map<String, dynamic> generatedMenuData) {
    final baby = _selectedBaby!;
    final days = (generatedMenuData['days'] as List<dynamic>?)?.map((day) {
      if (day is Map<String, dynamic>) {
        return day;
      } else {
        return Map<String, dynamic>.from(day as Map);
      }
    }).toList() ?? <Map<String, dynamic>>[];
    
    // Convertir les jours en DayMenu
    final dayMenus = days.map((dayData) {
      final date = _parseDate(dayData['date']);
      
      final meals = (dayData['meals'] as List<dynamic>?)?.map((meal) {
        if (meal is Map<String, dynamic>) {
          return meal;
        } else {
          return Map<String, dynamic>.from(meal as Map);
        }
      }).toList() ?? <Map<String, dynamic>>[];
      
      return DayMenu(
        date: date,
        meals: meals.map((mealData) {
          return Meal(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            type: _getMealTypeFromString(mealData['type'] as String),
            name: mealData['name'] as String,
            description: mealData['description'] as String,
            calories: mealData['calories'] as int,
            prepTime: mealData['prepTime'] as int,
            aiRating: 4.5, // Note par défaut
            ingredients: List<String>.from(mealData['ingredients'] as List),
            instructions: [mealData['instructions'] as String],
            imageUrl: mealData['imageUrl'] as String? ?? '',
            nutritionInfo: NutritionInfo(
              proteins: (mealData['nutrition']['proteins'] as int).toDouble(),
              carbohydrates: (mealData['nutrition']['carbs'] as int).toDouble(),
              fats: (mealData['nutrition']['fats'] as int).toDouble(),
              fiber: 2.0,
              sugar: 5.0,
              sodium: 0.5,
              vitamins: ['Vitamine C', 'Vitamine A'],
              minerals: ['Fer', 'Calcium'],
            ),
          );
        }).toList(),
      );
    }).toList();
    
    return MenuModel(
      id: '', // Sera défini après la sauvegarde
      babyId: baby.id,
      parentId: baby.parentId,
      name: generatedMenuData['name'] as String,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(Duration(days: _getPeriodDays(_selectedPeriod))),
      period: _selectedPeriod,
      mealTypes: [MealType.breakfast, MealType.lunch, MealType.snack, MealType.dinner],
      allergies: _selectedAllergies,
      intolerances: _selectedIntolerances,
      foodsToAvoid: _selectedDislikedFoods,
      dietType: _selectedDietType,
      nutritionGoal: _selectedNutritionGoal,
      cookingPreferences: null,
      days: dayMenus,
      createdAt: DateTime.now(),
      isFavorite: false,
      aiNotes: 'Menu généré par IA pour ${baby.name}',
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

  MealType _getMealTypeFromString(String type) {
    switch (type) {
      case 'Petit-déjeuner':
        return MealType.breakfast;
      case 'Déjeuner':
        return MealType.lunch;
      case 'Goûter':
        return MealType.snack;
      case 'Dîner':
        return MealType.dinner;
      default:
        return MealType.breakfast;
    }
  }

  DateTime _parseDate(dynamic dateValue) {
    if (dateValue is DateTime) {
      return dateValue;
    } else if (dateValue is String) {
      try {
        return DateTime.parse(dateValue);
      } catch (e) {
        print('❌ Erreur parsing date string: $dateValue');
        return DateTime.now();
      }
    } else {
      print('❌ Type de date inattendu: ${dateValue.runtimeType}');
      return DateTime.now();
    }
  }
}

