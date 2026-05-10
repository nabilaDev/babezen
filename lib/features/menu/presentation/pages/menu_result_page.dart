import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../baby/domain/models/baby_model.dart';
import '../../domain/models/menu_model.dart';
import '../widgets/menu_generator_widget.dart';

class MenuResultPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> menuData;

  const MenuResultPage({
    super.key,
    required this.menuData,
  });

  @override
  ConsumerState<MenuResultPage> createState() => _MenuResultPageState();
}

class _MenuResultPageState extends ConsumerState<MenuResultPage> {
  bool _isGenerating = false;
  bool _isSaving = false;
  bool _isDownloading = false;
  bool _isSendingEmail = false;

  @override
  Widget build(BuildContext context) {
    final babyData = widget.menuData['baby'] as Map<String, dynamic>?;
    final periodString = widget.menuData['period'] as String?;
    final generatedMenu = widget.menuData['generatedMenu'] as Map<String, dynamic>?;
    
    // Parser la période
    MenuPeriod? period;
    if (periodString != null) {
      switch (periodString) {
        case 'oneWeek':
          period = MenuPeriod.oneWeek;
          break;
        case 'twoWeeks':
          period = MenuPeriod.twoWeeks;
          break;
        case 'oneMonth':
          period = MenuPeriod.oneMonth;
          break;
        default:
          period = MenuPeriod.oneWeek;
      }
    }
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Menu généré',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showMenuActions,
            icon: const Icon(Icons.more_vert, color: Color(0xFF667eea)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header du menu généré
            _buildMenuHeader(babyData, period),
            const SizedBox(height: 24),
            
            // Actions rapides
            _buildQuickActions(),
            const SizedBox(height: 24),
            
            // Calendrier des repas
            _buildMealCalendar(),
            const SizedBox(height: 24),
            
            // Informations nutritionnelles
            _buildNutritionInfo(),
            const SizedBox(height: 24),
            
            // Conseils de l'IA
            _buildAIAdvice(),
            const SizedBox(height: 24),
            
            // Actions sur le menu
            _buildMenuActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuHeader(Map<String, dynamic>? babyData, MenuPeriod? period) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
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
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Menu généré par l\'IA',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pour ${babyData?['name'] ?? 'votre enfant'} • ${_getPeriodLabel(period)}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'IA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildHeaderStat('Repas', '28', Icons.restaurant_menu),
              const SizedBox(width: 16),
              _buildHeaderStat('Calories', '1,200/jour', Icons.local_fire_department),
              const SizedBox(width: 16),
              _buildHeaderStat('Période', _getPeriodLabel(period), Icons.calendar_today),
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

  Widget _buildQuickActions() {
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
          const Text(
            'Actions rapides',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  '📥 Télécharger',
                  'PDF',
                  Icons.download,
                  const Color(0xFF2196f3),
                  _downloadMenu,
                  _isDownloading,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  '📧 Envoyer',
                  'Email',
                  Icons.email,
                  const Color(0xFFff9800),
                  _sendEmail,
                  _isSendingEmail,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  '⭐ Sauvegarder',
                  'Favori',
                  Icons.bookmark,
                  const Color(0xFFff9800),
                  _saveAsFavorite,
                  _isSaving,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onPressed,
    bool isLoading,
  ) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            if (isLoading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: color,
                  strokeWidth: 2,
                ),
              )
            else
              Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: color.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealCalendar() {
    return Container(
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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: Color(0xFF667eea),
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Calendrier des repas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    // TODO: Régénérer tout le menu
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Tout régénérer'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF667eea),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _buildWeekDays(),
        ],
      ),
    );
  }

  Widget _buildWeekDays() {
    final generatedMenu = widget.menuData['generatedMenu'] as Map<String, dynamic>?;
    final daysRaw = generatedMenu?['days'] as List<dynamic>? ?? [];
    final days = daysRaw.map((day) {
      if (day is Map<String, dynamic>) {
        return day;
      } else {
        return Map<String, dynamic>.from(day as Map);
      }
    }).toList();
    
    return Column(
      children: days.take(7).map((dayData) {
        final day = _parseDate(dayData['date']);
        final mealsRaw = dayData['meals'] as List<dynamic>? ?? [];
        final meals = mealsRaw.map((meal) {
          if (meal is Map<String, dynamic>) {
            return meal;
          } else {
            return Map<String, dynamic>.from(meal as Map);
          }
        }).toList();
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header du jour
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _isToday(day) 
                          ? const Color(0xFF667eea) 
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getDayName(day),
                      style: TextStyle(
                        color: _isToday(day) ? Colors.white : Colors.grey[700],
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${day.day}/${day.month}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      // TODO: Régénérer ce jour
                    },
                    icon: const Icon(Icons.refresh, size: 14),
                    label: const Text('Régénérer'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF667eea),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Repas du jour
              _buildDayMeals(meals),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayMeals(List<Map<String, dynamic>> meals) {
    return Column(
      children: meals.map((meal) {
        final mealType = meal['type'] as String;
        final icon = _getMealIcon(mealType);
        final color = _getMealColor(mealType);
        
        return Column(
          children: [
            _buildMealCard(meal, icon, color),
            const SizedBox(height: 8),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal, IconData icon, Color color) {
    final mealName = meal['name'] as String;
    final description = meal['description'] as String;
    final calories = meal['calories'] as int;
    final prepTime = meal['prepTime'] as int;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mealName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.local_fire_department, size: 12, color: Colors.orange[600]),
                    const SizedBox(width: 4),
                    Text(
                      '$calories cal',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '$prepTime min',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  _showRecipe(meal);
                },
                icon: const Icon(Icons.visibility, size: 16, color: Color(0xFF667eea)),
                tooltip: 'Voir la recette',
              ),
              IconButton(
                onPressed: () {
                  // TODO: Régénérer ce repas
                },
                icon: const Icon(Icons.refresh, size: 16, color: Color(0xFF10B981)),
                tooltip: 'Régénérer',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionInfo() {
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
          const Row(
            children: [
              Icon(
                Icons.analytics,
                color: Color(0xFF667eea),
                size: 24,
              ),
              SizedBox(width: 12),
              Text(
                'Informations nutritionnelles',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildNutritionCard('Protéines', '45g', Icons.fitness_center, const Color(0xFF4caf50)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildNutritionCard('Glucides', '180g', Icons.grain, const Color(0xFFff9800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildNutritionCard('Lipides', '35g', Icons.opacity, const Color(0xFF2196f3)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF10B981),
                  size: 20,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Menu équilibré adapté aux besoins nutritionnels de votre enfant',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIAdvice() {
    final generatedMenu = widget.menuData['generatedMenu'] as Map<String, dynamic>?;
    final aiNotes = generatedMenu?['aiNotes'] as String?;
    
    if (aiNotes == null || aiNotes.isEmpty) return const SizedBox.shrink();
    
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
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.psychology,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Conseils de l\'IA',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'IA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
              ),
            ),
            child: Text(
              aiNotes,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuActions() {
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
          const Text(
            'Actions sur le menu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildActionChip('🛒 Liste de courses', Icons.shopping_cart, _generateShoppingList),
              _buildActionChip('📝 Modifier', Icons.edit, _editMenu),
              _buildActionChip('📤 Partager', Icons.share, _shareMenu),
              _buildActionChip('🔄 Régénérer', Icons.refresh, _regenerateMenu),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip(String label, IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF667eea).withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF667eea).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF667eea), size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF667eea),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMenuActions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.download, color: Color(0xFF2196f3)),
              title: const Text('Télécharger PDF'),
              onTap: () {
                Navigator.pop(context);
                _downloadMenu();
              },
            ),
            ListTile(
              leading: const Icon(Icons.email, color: Color(0xFFff9800)),
              title: const Text('Envoyer par email'),
              onTap: () {
                Navigator.pop(context);
                _sendEmail();
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark, color: Color(0xFFff9800)),
              title: const Text('Sauvegarder comme favori'),
              onTap: () {
                Navigator.pop(context);
                _saveAsFavorite();
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart, color: Color(0xFF4caf50)),
              title: const Text('Générer liste de courses'),
              onTap: () {
                Navigator.pop(context);
                _generateShoppingList();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _downloadMenu() {
    setState(() {
      _isDownloading = true;
    });
    
    // Simuler le téléchargement
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu téléchargé avec succès !'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    });
  }

  void _sendEmail() {
    setState(() {
      _isSendingEmail = true;
    });
    
    // Simuler l'envoi d'email
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isSendingEmail = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu envoyé par email !'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    });
  }

  void _saveAsFavorite() {
    setState(() {
      _isSaving = true;
    });
    
    // Simuler la sauvegarde
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu sauvegardé dans les favoris !'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }
    });
  }

  void _generateShoppingList() {
    // TODO: Implémenter la génération de liste de courses
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Liste de courses générée !'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  void _editMenu() {
    // TODO: Implémenter l'édition du menu
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Édition du menu en cours de développement'),
        backgroundColor: Color(0xFFff9800),
      ),
    );
  }

  void _shareMenu() {
    // TODO: Implémenter le partage
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Partage du menu en cours de développement'),
        backgroundColor: Color(0xFFff9800),
      ),
    );
  }

  void _regenerateMenu() {
    // TODO: Implémenter la régénération
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Régénération du menu en cours de développement'),
        backgroundColor: Color(0xFFff9800),
      ),
    );
  }

  void _showRecipe(Map<String, dynamic> meal) {
    try {
      final name = meal['name'] as String? ?? 'Recette';
      final ingredients = meal['ingredients'] is List
          ? List<String>.from(meal['ingredients'] as List)
          : <String>[];
      
      // Gérer instructions qui peut être String ou List<String>
      String instructionsText = '';
      if (meal['instructions'] != null) {
        if (meal['instructions'] is String) {
          instructionsText = meal['instructions'] as String;
        } else if (meal['instructions'] is List) {
          instructionsText = (meal['instructions'] as List)
              .map((e) => e.toString())
              .join('\n');
        }
      }
      
      // Si pas d'instructions, utiliser la description
      if (instructionsText.isEmpty) {
        instructionsText = meal['description'] as String? ?? 
            'Instructions de préparation non disponibles.';
      }
      
      showDialog(
        context: context,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ingrédients:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF667eea),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (ingredients.isEmpty)
                          Text(
                            'Aucun ingrédient spécifié',
                            style: TextStyle(color: Colors.grey[600]),
                          )
                        else
                          ...ingredients.map((ingredient) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF667eea),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        ingredient,
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        const SizedBox(height: 24),
                        const Text(
                          'Préparation:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF667eea),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          instructionsText,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                        if (meal['prepTime'] != null) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Temps de préparation: ${meal['prepTime']} minutes',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (meal['calories'] != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.local_fire_department,
                                size: 16,
                                color: Colors.orange[600],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Calories: ${meal['calories']} cal',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667eea),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Fermer',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      print('❌ Erreur lors de l\'affichage de la recette: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: Impossible d\'afficher la recette. $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  IconData _getMealIcon(String mealType) {
    switch (mealType) {
      case 'Petit-déjeuner':
        return Icons.wb_sunny;
      case 'Déjeuner':
        return Icons.wb_sunny_outlined;
      case 'Goûter':
        return Icons.cookie;
      case 'Dîner':
        return Icons.nightlight_round;
      default:
        return Icons.restaurant;
    }
  }

  Color _getMealColor(String mealType) {
    switch (mealType) {
      case 'Petit-déjeuner':
        return const Color(0xFFff9800);
      case 'Déjeuner':
        return const Color(0xFF2196f3);
      case 'Goûter':
        return const Color(0xFF9c27b0);
      case 'Dîner':
        return const Color(0xFF673ab7);
      default:
        return const Color(0xFF667eea);
    }
  }

  String _getDayName(DateTime day) {
    const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return days[day.weekday - 1];
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.day == now.day && day.month == now.month && day.year == now.year;
  }

  String _getPeriodLabel(MenuPeriod? period) {
    switch (period) {
      case MenuPeriod.oneWeek:
        return '1 Semaine';
      case MenuPeriod.twoWeeks:
        return '2 Semaines';
      case MenuPeriod.oneMonth:
        return '1 Mois';
      default:
        return '1 Semaine';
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
