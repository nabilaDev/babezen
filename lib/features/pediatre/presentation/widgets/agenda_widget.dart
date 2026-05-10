import 'package:flutter/material.dart';

class AgendaWidget extends StatefulWidget {
  const AgendaWidget({super.key});

  @override
  State<AgendaWidget> createState() => _AgendaWidgetState();
}

class _AgendaWidgetState extends State<AgendaWidget> {
  String _selectedView = 'jour';
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec contrôles
          _buildHeader(),
          
          const SizedBox(height: 24),
          
          // Vue sélectionnée
          if (_selectedView == 'jour')
            _buildDayView()
          else if (_selectedView == 'semaine')
            _buildWeekView()
          else
            _buildMonthView(),
          
          const SizedBox(height: 24),
          
          // Actions rapides
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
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
        children: [
          Row(
            children: [
              // Sélecteur de vue
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildViewButton('jour', 'Jour'),
                    _buildViewButton('semaine', 'Semaine'),
                    _buildViewButton('mois', 'Mois'),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Navigation de date
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                      });
                    },
                    icon: const Icon(Icons.chevron_left),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5).withOpacity(0.1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getFormattedDate(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedDate = _selectedDate.add(const Duration(days: 1));
                      });
                    },
                    icon: const Icon(Icons.chevron_right),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5).withOpacity(0.1),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(width: 16),
              
              // Bouton aujourd'hui
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime.now();
                  });
                },
                icon: const Icon(Icons.today, size: 18),
                label: const Text('Aujourd\'hui'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF42A5F5),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Légende des statuts
          Row(
            children: [
              _buildStatusLegend('Disponible', const Color(0xFF10B981)),
              const SizedBox(width: 16),
              _buildStatusLegend('Confirmé', const Color(0xFF3B82F6)),
              const SizedBox(width: 16),
              _buildStatusLegend('En attente', const Color(0xFFF59E0B)),
              const SizedBox(width: 16),
              _buildStatusLegend('Bloqué', const Color(0xFFEF4444)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildViewButton(String view, String label) {
    final isSelected = _selectedView == view;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedView = view;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF42A5F5) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildDayView() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          const Text(
            'Planning du jour',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          
          // Créneaux horaires
          ..._getTimeSlots().map((slot) => _buildTimeSlot(slot)).toList(),
        ],
      ),
    );
  }

  Widget _buildWeekView() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          const Text(
            'Planning de la semaine',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          
          // Tableau de la semaine
          Container(
            height: 400,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_view_week,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Vue semaine',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Les vues calendrier seront ajoutées bientôt',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthView() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          const Text(
            'Planning du mois',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          
          // Calendrier du mois
          Container(
            height: 400,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_view_month,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Vue mois',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Les vues calendrier seront ajoutées bientôt',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlot(TimeSlot slot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: slot.statusColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: slot.statusColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Heure
          Container(
            width: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: slot.statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              slot.time,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: slot.statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Détails
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (slot.patient != null) ...[
                  Text(
                    slot.patient!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Parent: ${slot.parent!}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (slot.type != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      slot.type!,
                      style: TextStyle(
                        fontSize: 12,
                        color: slot.statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ] else ...[
                  Text(
                    slot.status,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: slot.statusColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Actions
          if (slot.patient != null)
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    // TODO: Voir détails
                  },
                  icon: const Icon(Icons.visibility, color: Color(0xFF42A5F5)),
                  tooltip: 'Voir détails',
                ),
                IconButton(
                  onPressed: () {
                    // TODO: Modifier
                  },
                  icon: const Icon(Icons.edit, color: Color(0xFFF59E0B)),
                  tooltip: 'Modifier',
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(24),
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
          const Text(
            'Actions Rapides',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  icon: Icons.add,
                  title: 'Nouveau RDV',
                  subtitle: 'Planifier un rendez-vous',
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionCard(
                  icon: Icons.block,
                  title: 'Bloquer Créneau',
                  subtitle: 'Indisponible',
                  color: const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionCard(
                  icon: Icons.settings,
                  title: 'Disponibilités',
                  subtitle: 'Configurer l\'agenda',
                  color: const Color(0xFF42A5F5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<TimeSlot> _getTimeSlots() {
    return [
      TimeSlot(
        time: '09:00',
        patient: 'Ahmed Mohamed',
        parent: 'Mme. Fatima',
        type: 'Consultation',
        status: 'Confirmé',
        statusColor: const Color(0xFF3B82F6),
      ),
      TimeSlot(
        time: '09:30',
        status: 'Disponible',
        statusColor: const Color(0xFF10B981),
      ),
      TimeSlot(
        time: '10:00',
        patient: 'Zainab Ali',
        parent: 'M. Hassan',
        type: 'Téléconsultation',
        status: 'En attente',
        statusColor: const Color(0xFFF59E0B),
      ),
      TimeSlot(
        time: '10:30',
        status: 'Disponible',
        statusColor: const Color(0xFF10B981),
      ),
      TimeSlot(
        time: '11:00',
        status: 'Pause déjeuner',
        statusColor: const Color(0xFFEF4444),
      ),
      TimeSlot(
        time: '11:30',
        status: 'Pause déjeuner',
        statusColor: const Color(0xFFEF4444),
      ),
      TimeSlot(
        time: '14:00',
        patient: 'Omar Ben Ali',
        parent: 'Mme. Aicha',
        type: 'Consultation',
        status: 'Confirmé',
        statusColor: const Color(0xFF3B82F6),
      ),
      TimeSlot(
        time: '14:30',
        status: 'Disponible',
        statusColor: const Color(0xFF10B981),
      ),
    ];
  }

  String _getFormattedDate() {
    final months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
      'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return '${_selectedDate.day} ${months[_selectedDate.month - 1]} ${_selectedDate.year}';
  }
}

class TimeSlot {
  final String time;
  final String? patient;
  final String? parent;
  final String? type;
  final String status;
  final Color statusColor;

  TimeSlot({
    required this.time,
    this.patient,
    this.parent,
    this.type,
    required this.status,
    required this.statusColor,
  });
}
