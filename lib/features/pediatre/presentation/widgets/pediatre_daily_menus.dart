import 'package:flutter/material.dart';

class PediatreDailyMenus extends StatefulWidget {
  final bool isArabic;
  
  const PediatreDailyMenus({
    super.key,
    required this.isArabic,
  });

  @override
  State<PediatreDailyMenus> createState() => _PediatreDailyMenusState();
}

class _PediatreDailyMenusState extends State<PediatreDailyMenus> {
  String _selectedDate = 'today';
  String _selectedPatient = 'all';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec sélecteurs
          _buildHeader(),
          
          const SizedBox(height: 20),
          
          // Liste des menus
          _buildMenusList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF66BB6A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.restaurant_menu,
                  color: Color(0xFF66BB6A),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isArabic ? 'القوائم اليومية' : 'Menus Journaliers',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Sélecteurs
          Row(
            children: [
              Expanded(
                child: _buildDateSelector(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildPatientSelector(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isArabic ? 'التاريخ' : 'Date',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedDate,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF66BB6A), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: [
            DropdownMenuItem(
              value: 'today',
              child: Text(widget.isArabic ? 'اليوم' : 'Aujourd\'hui'),
            ),
            DropdownMenuItem(
              value: 'yesterday',
              child: Text(widget.isArabic ? 'أمس' : 'Hier'),
            ),
            DropdownMenuItem(
              value: 'tomorrow',
              child: Text(widget.isArabic ? 'غداً' : 'Demain'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedDate = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildPatientSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isArabic ? 'المريض' : 'Patient',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedPatient,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF66BB6A), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: [
            DropdownMenuItem(
              value: 'all',
              child: Text(widget.isArabic ? 'جميع المرضى' : 'Tous les patients'),
            ),
            DropdownMenuItem(
              value: 'ahmed',
              child: Text(widget.isArabic ? 'أحمد محمد' : 'Ahmed Mohamed'),
            ),
            DropdownMenuItem(
              value: 'fatima',
              child: Text(widget.isArabic ? 'فاطمة علي' : 'Fatima Ali'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedPatient = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildMenusList() {
    // Données mockées pour la démonstration
    final menus = [
      {
        'patientName': 'أحمد محمد',
        'patientAge': '6 أشهر',
        'meals': [
          {
            'name': 'الإفطار',
            'time': '08:00',
            'food': 'حبوب الأرز مع الحليب',
            'calories': '120 سعرة',
            'status': 'completed',
          },
          {
            'name': 'الغداء',
            'time': '12:00',
            'food': 'مهروس الخضار',
            'calories': '180 سعرة',
            'status': 'pending',
          },
          {
            'name': 'العشاء',
            'time': '18:00',
            'food': 'شوربة العدس',
            'calories': '200 سعرة',
            'status': 'pending',
          },
        ],
      },
      {
        'patientName': 'فاطمة علي',
        'patientAge': '8 أشهر',
        'meals': [
          {
            'name': 'الإفطار',
            'time': '08:30',
            'food': 'حبوب القمح مع الفواكه',
            'calories': '140 سعرة',
            'status': 'completed',
          },
          {
            'name': 'الغداء',
            'time': '12:30',
            'food': 'مهروس اللحم والخضار',
            'calories': '220 سعرة',
            'status': 'in_progress',
          },
        ],
      },
    ];

    return Column(
      children: menus.map((menu) => _buildMenuCard(menu)).toList(),
    );
  }

  Widget _buildMenuCard(Map<String, dynamic> menu) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          // Header du patient
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF66BB6A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.child_care,
                  color: Color(0xFF66BB6A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menu['patientName'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      '${menu['patientAge']}',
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
                  // TODO: Modifier le menu
                },
                icon: const Icon(Icons.edit, color: Color(0xFF42A5F5)),
                tooltip: widget.isArabic ? 'تعديل القائمة' : 'Modifier le menu',
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Liste des repas
          ...(menu['meals'] as List).map((meal) => _buildMealItem(meal)).toList(),
          
          const SizedBox(height: 16),
          
          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Envoyer des conseils
                  },
                  icon: const Icon(Icons.lightbulb, size: 18),
                  label: Text(widget.isArabic ? 'إرسال نصائح' : 'Envoyer des conseils'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Voir l'historique
                  },
                  icon: const Icon(Icons.history, size: 18),
                  label: Text(widget.isArabic ? 'التاريخ' : 'Historique'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF42A5F5),
                    side: const BorderSide(color: Color(0xFF42A5F5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  Widget _buildMealItem(Map<String, String> meal) {
    final status = meal['status']!;
    Color statusColor;
    IconData statusIcon;
    
    switch (status) {
      case 'completed':
        statusColor = const Color(0xFF10B981);
        statusIcon = Icons.check_circle;
        break;
      case 'in_progress':
        statusColor = const Color(0xFFF59E0B);
        statusIcon = Icons.access_time;
        break;
      case 'pending':
        statusColor = const Color(0xFF64748B);
        statusIcon = Icons.schedule;
        break;
      default:
        statusColor = const Color(0xFF64748B);
        statusIcon = Icons.schedule;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            statusIcon,
            color: statusColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      meal['name']!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${meal['time']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  meal['food']!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${meal['calories']}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (status == 'pending')
            IconButton(
              onPressed: () {
                // TODO: Marquer comme terminé
              },
              icon: const Icon(Icons.play_arrow, color: Color(0xFF10B981)),
              tooltip: widget.isArabic ? 'بدء الوجبة' : 'Commencer le repas',
            ),
        ],
      ),
    );
  }
}
