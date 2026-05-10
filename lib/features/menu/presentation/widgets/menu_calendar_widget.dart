import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../baby/domain/models/baby_model.dart';

class MenuCalendarWidget extends ConsumerStatefulWidget {
  final List<BabyModel> babies;

  const MenuCalendarWidget({
    super.key,
    required this.babies,
  });

  @override
  ConsumerState<MenuCalendarWidget> createState() => _MenuCalendarWidgetState();
}

class _MenuCalendarWidgetState extends ConsumerState<MenuCalendarWidget> {
  DateTime _selectedDate = DateTime.now();
  BabyModel? _selectedBaby;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sélecteur de date et enfant
        _buildDateAndBabySelector(),
        const SizedBox(height: 24),
        
        // Calendrier des menus
        _buildMenuCalendar(),
      ],
    );
  }

  Widget _buildDateAndBabySelector() {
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
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                color: Color(0xFF667eea),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Sélectionner la période',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Sélecteur de date
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667eea).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF667eea).withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.date_range,
                          color: Color(0xFF667eea),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Date de début',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<BabyModel>(
                  value: _selectedBaby,
                  decoration: InputDecoration(
                    labelText: 'Enfant',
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
                            radius: 12,
                            backgroundColor: const Color(0xFF667eea).withOpacity(0.1),
                            child: Text(
                              baby.name.isNotEmpty ? baby.name[0].toUpperCase() : 'B',
                              style: const TextStyle(
                                color: Color(0xFF667eea),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(baby.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (baby) {
                    setState(() {
                      _selectedBaby = baby;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCalendar() {
    if (_selectedBaby == null) {
      return Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(
                Icons.child_care,
                size: 48,
                color: Colors.grey,
              ),
              SizedBox(height: 16),
              Text(
                'Sélectionnez un enfant pour voir ses menus',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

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
        children: [
          // Header du calendrier
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF667eea).withOpacity(0.1),
                  child: Text(
                    _selectedBaby!.name.isNotEmpty ? _selectedBaby!.name[0].toUpperCase() : 'B',
                    style: const TextStyle(
                      color: Color(0xFF667eea),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Menus de ${_selectedBaby!.name}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        'Semaine du ${_selectedDate.day}/${_selectedDate.month}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    // TODO: Implémenter les actions
                  },
                  icon: const Icon(Icons.more_vert, color: Color(0xFF667eea)),
                ),
              ],
            ),
          ),
          
          // Calendrier des jours
          _buildWeekCalendar(),
        ],
      ),
    );
  }

  Widget _buildWeekCalendar() {
    final weekDays = _getWeekDays(_selectedDate);
    
    return Column(
      children: weekDays.map((day) {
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
                  if (_hasMenuForDay(day))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Menu généré',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Repas du jour
              if (_hasMenuForDay(day))
                _buildDayMeals(day)
              else
                _buildNoMenuForDay(day),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayMeals(DateTime day) {
    return Column(
      children: [
        _buildMealCard('Petit-déjeuner', Icons.wb_sunny, const Color(0xFFff9800), day),
        const SizedBox(height: 8),
        _buildMealCard('Déjeuner', Icons.wb_sunny_outlined, const Color(0xFF2196f3), day),
        const SizedBox(height: 8),
        _buildMealCard('Goûter', Icons.cookie, const Color(0xFF9c27b0), day),
        const SizedBox(height: 8),
        _buildMealCard('Dîner', Icons.nightlight_round, const Color(0xFF673ab7), day),
      ],
    );
  }

  Widget _buildMealCard(String mealName, IconData icon, Color color, DateTime day) {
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
                  _getMealName(mealName),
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
                      '${_getMealCalories(mealName)} cal',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${_getMealPrepTime(mealName)} min',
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
          IconButton(
            onPressed: () {
              // TODO: Ouvrir la recette
            },
            icon: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF667eea)),
          ),
        ],
      ),
    );
  }

  Widget _buildNoMenuForDay(DateTime day) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(
            Icons.restaurant_menu,
            size: 32,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            'Aucun menu généré',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Générez un menu pour cette journée',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Générer un menu pour ce jour
            },
            icon: const Icon(Icons.auto_awesome, size: 16),
            label: const Text('Générer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667eea),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  List<DateTime> _getWeekDays(DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }

  String _getDayName(DateTime day) {
    const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return days[day.weekday - 1];
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.day == now.day && day.month == now.month && day.year == now.year;
  }

  bool _hasMenuForDay(DateTime day) {
    // TODO: Vérifier si un menu existe pour ce jour
    return day.weekday <= 5; // Simuler des menus pour les jours de semaine
  }

  String _getMealName(String mealType) {
    // TODO: Récupérer le nom réel du repas
    switch (mealType) {
      case 'Petit-déjeuner':
        return 'Purée de fruits et céréales';
      case 'Déjeuner':
        return 'Légumes vapeur et poisson';
      case 'Goûter':
        return 'Compote de pomme';
      case 'Dîner':
        return 'Soupe de légumes';
      default:
        return 'Repas équilibré';
    }
  }

  int _getMealCalories(String mealType) {
    // TODO: Récupérer les calories réelles
    switch (mealType) {
      case 'Petit-déjeuner':
        return 180;
      case 'Déjeuner':
        return 250;
      case 'Goûter':
        return 120;
      case 'Dîner':
        return 200;
      default:
        return 150;
    }
  }

  int _getMealPrepTime(String mealType) {
    // TODO: Récupérer le temps de préparation réel
    switch (mealType) {
      case 'Petit-déjeuner':
        return 10;
      case 'Déjeuner':
        return 25;
      case 'Goûter':
        return 5;
      case 'Dîner':
        return 20;
      default:
        return 15;
    }
  }
}
