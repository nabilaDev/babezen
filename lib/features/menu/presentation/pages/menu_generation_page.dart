import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/baby_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../domain/models/menu_model.dart';
import '../widgets/menu_generation_step_widget.dart';

class MenuGenerationPage extends ConsumerStatefulWidget {
  const MenuGenerationPage({super.key});

  @override
  ConsumerState<MenuGenerationPage> createState() => _MenuGenerationPageState();
}

class _MenuGenerationPageState extends ConsumerState<MenuGenerationPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  
  // État du formulaire
  String? _selectedBabyId;
  MenuPeriod _selectedPeriod = MenuPeriod.oneWeek;
  List<MealType> _selectedMealTypes = [MealType.breakfast, MealType.lunch, MealType.snack, MealType.dinner];
  List<String> _allergies = [];
  List<String> _intolerances = [];
  List<String> _foodsToAvoid = [];
  DietType _dietType = DietType.omnivore;
  NutritionGoal _nutritionGoal = NutritionGoal.balanced;
  CookingPreferences? _cookingPreferences;
  
  final List<String> _steps = [
    'Sélectionner l\'enfant',
    'Paramètres du menu',
    'Préférences',
    'Objectif nutritionnel',
    'Préférences culinaires',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final babies = ref.watch(babiesProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF42A5F5), Color(0xFF2196F3)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Génération de Menu IA',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: Color(0xFF1E293B),
            ),
          ),
          onPressed: () => context.go('/home'),
        ),
        leadingWidth: 60,
      ),
      body: babies.when(
        data: (babiesList) {
          if (babiesList.isEmpty) {
            return _buildNoBabiesState();
          }
          
          return Column(
            children: [
              // Indicateur de progression
              _buildProgressIndicator(),
              
              // Contenu des étapes
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (page) {
                    setState(() {
                      _currentStep = page;
                    });
                  },
                  children: [
                    _buildStep1(babiesList),
                    _buildStep2(),
                    _buildStep3(),
                    _buildStep4(),
                    _buildStep5(),
                  ],
                ),
              ),
              
              // Boutons de navigation
              _buildNavigationButtons(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildErrorState(),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final progress = (_currentStep + 1) / _steps.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Texte de l'étape actuelle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Étape ${_currentStep + 1} sur ${_steps.length}: ${_steps[_currentStep]}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF42A5F5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(_currentStep + 1)}/${_steps.length}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF42A5F5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Barre de progression améliorée
          Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                height: 6,
                width: MediaQuery.of(context).size.width * progress - 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF42A5F5), Color(0xFF2196F3)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF42A5F5).withOpacity(0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep1(List babies) {
    return MenuGenerationStepWidget(
      title: 'Sélectionner l\'enfant',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choisissez l\'enfant pour lequel vous souhaitez générer un menu :',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF64748B),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          
          // Liste des enfants
          ...babies.map<Widget>((baby) {
            final isSelected = _selectedBabyId == baby.id;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.only(bottom: 16),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedBabyId = baby.id;
                      _allergies = List<String>.from(baby.allergies);
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isSelected 
                        ? const Color(0xFF42A5F5).withOpacity(0.08)
                        : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected 
                          ? const Color(0xFF42A5F5)
                          : const Color(0xFFE2E8F0),
                        width: isSelected ? 2.5 : 1.5,
                      ),
                      boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF42A5F5).withOpacity(0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                              spreadRadius: 0,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                              spreadRadius: 0,
                            ),
                          ],
                    ),
                    child: Row(
                      children: [
                        // Avatar avec gradient amélioré
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isSelected
                                ? [const Color(0xFF42A5F5), const Color(0xFF2196F3)]
                                : [const Color(0xFFF8BBD9), const Color(0xFFE1BEE7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: (isSelected 
                                  ? const Color(0xFF42A5F5) 
                                  : const Color(0xFFF8BBD9)).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.child_care,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 20),
                        
                        // Informations de l'enfant
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Nom de l'enfant
                              Text(
                                baby.name,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected 
                                    ? const Color(0xFF42A5F5)
                                    : const Color(0xFF1E293B),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              
                              // Âge et poids avec icônes
                              Row(
                                children: [
                                  Icon(
                                    Icons.cake_outlined,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${baby.ageInMonths} mois',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(
                                    Icons.monitor_weight_outlined,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${baby.weight} kg',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              
                              // Badge d'allergie amélioré
                              if (baby.allergies.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEF4444).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFFEF4444).withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        size: 14,
                                        color: Colors.red[700],
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${baby.allergies.length} allergie${baby.allergies.length > 1 ? 's' : ''} connue${baby.allergies.length > 1 ? 's' : ''}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.red[700],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        const SizedBox(width: 12),
                        
                        // Indicateur de sélection amélioré
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isSelected ? 32 : 0,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF42A5F5),
                            shape: BoxShape.circle,
                            boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF42A5F5).withOpacity(0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : [],
                          ),
                          child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return MenuGenerationStepWidget(
      title: 'Paramètres du menu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Période
          const Text(
            'Période :',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildPeriodOption('1 semaine', MenuPeriod.oneWeek),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPeriodOption('2 semaines', MenuPeriod.twoWeeks),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPeriodOption('1 mois', MenuPeriod.oneMonth),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Type de repas
          const Text(
            'Type de repas :',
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
            children: MealType.values.map((type) {
              final isSelected = _selectedMealTypes.contains(type);
              return FilterChip(
                label: Text(_getMealTypeLabel(type)),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedMealTypes.add(type);
                    } else {
                      _selectedMealTypes.remove(type);
                    }
                  });
                },
                selectedColor: const Color(0xFF42A5F5).withOpacity(0.2),
                checkmarkColor: const Color(0xFF42A5F5),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return MenuGenerationStepWidget(
      title: 'Préférences',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Allergies (pré-remplies)
          _buildPreferenceSection(
            'Allergies',
            _allergies,
            (allergies) => setState(() => _allergies = allergies),
            isReadOnly: true,
          ),
          
          const SizedBox(height: 20),
          
          // Intolérances
          _buildPreferenceSection(
            'Intolérances',
            _intolerances,
            (intolerances) => setState(() => _intolerances = intolerances),
          ),
          
          const SizedBox(height: 20),
          
          // Aliments à éviter
          _buildPreferenceSection(
            'Aliments à éviter',
            _foodsToAvoid,
            (foods) => setState(() => _foodsToAvoid = foods),
          ),
          
          const SizedBox(height: 20),
          
          // Type de régime
          const Text(
            'Type de régime :',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          
          Column(
            children: DietType.values.map((type) {
              return RadioListTile<DietType>(
                title: Text(_getDietTypeLabel(type)),
                value: type,
                groupValue: _dietType,
                onChanged: (value) {
                  setState(() {
                    _dietType = value!;
                  });
                },
                activeColor: const Color(0xFF42A5F5),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep4() {
    return MenuGenerationStepWidget(
      title: 'Objectif nutritionnel',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quel est l\'objectif nutritionnel pour votre enfant ?',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 20),
          
          Column(
            children: NutritionGoal.values.map((goal) {
              return RadioListTile<NutritionGoal>(
                title: Text(_getNutritionGoalLabel(goal)),
                subtitle: Text(_getNutritionGoalDescription(goal)),
                value: goal,
                groupValue: _nutritionGoal,
                onChanged: (value) {
                  setState(() {
                    _nutritionGoal = value!;
                  });
                },
                activeColor: const Color(0xFF42A5F5),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep5() {
    return MenuGenerationStepWidget(
      title: 'Préférences culinaires',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ces préférences sont optionnelles et permettront de personnaliser davantage votre menu.',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 20),
          
          // Temps de préparation
          const Text(
            'Temps de préparation maximum :',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          
          Slider(
            value: (_cookingPreferences?.maxPrepTime ?? 30).toDouble(),
            min: 10,
            max: 120,
            divisions: 11,
            label: '${(_cookingPreferences?.maxPrepTime ?? 30)} min',
            onChanged: (value) {
              setState(() {
                _cookingPreferences = CookingPreferences(
                  maxPrepTime: value.round(),
                  difficulty: _cookingPreferences?.difficulty ?? DifficultyLevel.easy,
                  cuisines: _cookingPreferences?.cuisines ?? [CuisineType.french],
                );
              });
            },
            activeColor: const Color(0xFF42A5F5),
          ),
          
          const SizedBox(height: 20),
          
          // Difficulté
          const Text(
            'Niveau de difficulté :',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          
          Row(
            children: DifficultyLevel.values.map((level) {
              return Expanded(
                child: RadioListTile<DifficultyLevel>(
                  title: Text(_getDifficultyLabel(level)),
                  value: level,
                  groupValue: _cookingPreferences?.difficulty ?? DifficultyLevel.easy,
                  onChanged: (value) {
                    setState(() {
                      _cookingPreferences = CookingPreferences(
                        maxPrepTime: _cookingPreferences?.maxPrepTime ?? 30,
                        difficulty: value!,
                        cuisines: _cookingPreferences?.cuisines ?? [CuisineType.french],
                      );
                    });
                  },
                  activeColor: const Color(0xFF42A5F5),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 20),
          
          // Type de cuisine
          const Text(
            'Type de cuisine :',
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
            children: CuisineType.values.map((cuisine) {
              final isSelected = (_cookingPreferences?.cuisines ?? [CuisineType.french]).contains(cuisine);
              return FilterChip(
                label: Text(_getCuisineLabel(cuisine)),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    final cuisines = List<CuisineType>.from(_cookingPreferences?.cuisines ?? [CuisineType.french]);
                    if (selected) {
                      cuisines.add(cuisine);
                    } else {
                      cuisines.remove(cuisine);
                    }
                    _cookingPreferences = CookingPreferences(
                      maxPrepTime: _cookingPreferences?.maxPrepTime ?? 30,
                      difficulty: _cookingPreferences?.difficulty ?? DifficultyLevel.easy,
                      cuisines: cuisines,
                    );
                  });
                },
                selectedColor: const Color(0xFF42A5F5).withOpacity(0.2),
                checkmarkColor: const Color(0xFF42A5F5),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodOption(String label, MenuPeriod period) {
    final isSelected = _selectedPeriod == period;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected 
            ? const Color(0xFF42A5F5).withOpacity(0.1)
            : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected 
              ? const Color(0xFF42A5F5)
              : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? const Color(0xFF42A5F5) : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Widget _buildPreferenceSection(
    String title,
    List<String> items,
    Function(List<String>) onChanged, {
    bool isReadOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title :',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 8),
        
        if (items.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map((item) {
              return Chip(
                label: Text(item),
                onDeleted: isReadOnly ? null : () {
                  final newItems = List<String>.from(items);
                  newItems.remove(item);
                  onChanged(newItems);
                },
                deleteIcon: isReadOnly ? null : const Icon(Icons.close, size: 18),
                backgroundColor: isReadOnly 
                  ? Colors.orange.withOpacity(0.1)
                  : const Color(0xFF42A5F5).withOpacity(0.1),
                labelStyle: TextStyle(
                  color: isReadOnly ? Colors.orange[700] : const Color(0xFF42A5F5),
                ),
              );
            }).toList(),
          ),
        
        if (!isReadOnly) ...[
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ajouter $title...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF42A5F5), width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                final newItems = List<String>.from(items);
                newItems.add(value.trim());
                onChanged(newItems);
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildNavigationButtons() {
    final canProceed = _canProceed();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    side: BorderSide(
                      color: Colors.grey[300]!,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Précédent',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            
            if (_currentStep > 0) const SizedBox(width: 12),
            
            Expanded(
              flex: _currentStep > 0 ? 1 : 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: ElevatedButton(
                  onPressed: canProceed ? _handleNextOrGenerate : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canProceed 
                      ? const Color(0xFF42A5F5)
                      : Colors.grey[300],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: canProceed ? 4 : 0,
                    shadowColor: const Color(0xFF42A5F5).withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _currentStep == _steps.length - 1 
                          ? '🤖 Générer mon menu avec l\'IA'
                          : 'Suivant',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      if (_currentStep < _steps.length - 1) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _selectedBabyId != null;
      case 1:
        return _selectedMealTypes.isNotEmpty;
      default:
        return true;
    }
  }

  void _handleNextOrGenerate() {
    if (_currentStep < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _generateMenu();
    }
  }

  void _generateMenu() {
    // TODO: Implémenter la génération de menu avec l'IA
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🤖 Génération du menu en cours...'),
        backgroundColor: Color(0xFF42A5F5),
      ),
    );
    
    // Simulation de génération
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Menu généré avec succès !'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        // Naviguer vers le dashboard au lieu de pop
        context.go('/home');
      }
    });
  }

  Widget _buildNoBabiesState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.child_care,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            const Text(
              'Aucun enfant ajouté',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vous devez d\'abord ajouter un enfant pour générer un menu.',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go('/add-baby'),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un enfant'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF42A5F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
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
            const Text(
              'Impossible de charger les données des enfants.',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF64748B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.invalidate(babiesProvider);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF42A5F5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Méthodes utilitaires pour les labels
  String _getMealTypeLabel(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return 'Petit-déjeuner';
      case MealType.lunch:
        return 'Déjeuner';
      case MealType.snack:
        return 'Goûter';
      case MealType.dinner:
        return 'Dîner';
      case MealType.collation:
        return 'Collations';
    }
  }

  String _getDietTypeLabel(DietType type) {
    switch (type) {
      case DietType.omnivore:
        return 'Omnivore (par défaut)';
      case DietType.vegetarian:
        return 'Végétarien';
      case DietType.vegan:
        return 'Végétalien';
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
        return 'Amélioration de la digestion';
    }
  }

  String _getNutritionGoalDescription(NutritionGoal goal) {
    switch (goal) {
      case NutritionGoal.weightGain:
        return 'Augmenter l\'apport calorique pour favoriser la prise de poids';
      case NutritionGoal.weightLoss:
        return 'Réduire l\'apport calorique pour favoriser la perte de poids';
      case NutritionGoal.maintenance:
        return 'Maintenir le poids actuel';
      case NutritionGoal.balanced:
        return 'Équilibrer tous les nutriments essentiels';
      case NutritionGoal.immuneBoost:
        return 'Renforcer le système immunitaire avec des aliments riches en vitamines';
      case NutritionGoal.digestion:
        return 'Améliorer la digestion avec des aliments riches en fibres';
    }
  }

  String _getDifficultyLabel(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.easy:
        return 'Facile';
      case DifficultyLevel.medium:
        return 'Moyen';
      case DifficultyLevel.advanced:
        return 'Avancé';
    }
  }

  String _getCuisineLabel(CuisineType cuisine) {
    switch (cuisine) {
      case CuisineType.french:
        return 'Française';
      case CuisineType.italian:
        return 'Italienne';
      case CuisineType.asian:
        return 'Asiatique';
      case CuisineType.all:
        return 'Toutes';
    }
  }
}
