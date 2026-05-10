import 'package:flutter/material.dart';

class PediatreGrowthTracking extends StatefulWidget {
  final bool isArabic;
  
  const PediatreGrowthTracking({
    super.key,
    required this.isArabic,
  });

  @override
  State<PediatreGrowthTracking> createState() => _PediatreGrowthTrackingState();
}

class _PediatreGrowthTrackingState extends State<PediatreGrowthTracking> {
  String _selectedPatient = 'all';
  String _selectedMetric = 'weight';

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
          
          // Graphiques de croissance
          _buildGrowthCharts(),
          
          const SizedBox(height: 20),
          
          // Tableau de données
          _buildDataTable(),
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
                  color: const Color(0xFF8B5CF6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.trending_up,
                  color: Color(0xFF8B5CF6),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isArabic ? 'تتبع النمو' : 'Suivi de Croissance',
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
                child: _buildPatientSelector(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMetricSelector(),
              ),
            ],
          ),
        ],
      ),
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
              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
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

  Widget _buildMetricSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isArabic ? 'المقياس' : 'Métrique',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedMetric,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: [
            DropdownMenuItem(
              value: 'weight',
              child: Text(widget.isArabic ? 'الوزن' : 'Poids'),
            ),
            DropdownMenuItem(
              value: 'height',
              child: Text(widget.isArabic ? 'الطول' : 'Taille'),
            ),
            DropdownMenuItem(
              value: 'head',
              child: Text(widget.isArabic ? 'محيط الرأس' : 'Périmètre crânien'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedMetric = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildGrowthCharts() {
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
          Text(
            widget.isArabic ? 'منحنى النمو' : 'Courbe de Croissance',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Graphique simulé
          Container(
            height: 200,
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
                    Icons.show_chart,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.isArabic ? 'رسم بياني للوزن حسب العمر' : 'Graphique Poids vs Âge',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.isArabic ? 'سيتم إضافة المخططات قريباً' : 'Les graphiques seront ajoutés bientôt',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Indicateurs de croissance
          Row(
            children: [
              Expanded(
                child: _buildGrowthIndicator(
                  widget.isArabic ? 'الوزن الحالي' : 'Poids Actuel',
                  '7.2 كغ',
                  const Color(0xFF10B981),
                  Icons.monitor_weight,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildGrowthIndicator(
                  widget.isArabic ? 'الطول الحالي' : 'Taille Actuelle',
                  '68 سم',
                  const Color(0xFF3B82F6),
                  Icons.height,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildGrowthIndicator(
                  widget.isArabic ? 'محيط الرأس' : 'Périmètre Crânien',
                  '44 سم',
                  const Color(0xFF8B5CF6),
                  Icons.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthIndicator(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable() {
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
          Text(
            widget.isArabic ? 'البيانات التفصيلية' : 'Données Détaillées',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Tableau
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(
                  label: Text(
                    widget.isArabic ? 'التاريخ' : 'Date',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataColumn(
                  label: Text(
                    widget.isArabic ? 'الوزن (كغ)' : 'Poids (kg)',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataColumn(
                  label: Text(
                    widget.isArabic ? 'الطول (سم)' : 'Taille (cm)',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataColumn(
                  label: Text(
                    widget.isArabic ? 'محيط الرأس (سم)' : 'Périmètre (cm)',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataColumn(
                  label: Text(
                    widget.isArabic ? 'الحالة' : 'Statut',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              rows: [
                _buildDataRow('2024-01-15', '7.2', '68', '44', 'normal'),
                _buildDataRow('2024-01-10', '7.0', '67.5', '43.8', 'normal'),
                _buildDataRow('2024-01-05', '6.8', '67', '43.5', 'normal'),
                _buildDataRow('2024-01-01', '6.5', '66.5', '43', 'normal'),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Ajouter une mesure
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(widget.isArabic ? 'إضافة قياس' : 'Ajouter une mesure'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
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
                    // TODO: Exporter les données
                  },
                  icon: const Icon(Icons.download, size: 18),
                  label: Text(widget.isArabic ? 'تصدير البيانات' : 'Exporter les données'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF8B5CF6),
                    side: const BorderSide(color: Color(0xFF8B5CF6)),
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

  DataRow _buildDataRow(String date, String weight, String height, String head, String status) {
    Color statusColor;
    String statusText;
    
    switch (status) {
      case 'normal':
        statusColor = const Color(0xFF10B981);
        statusText = widget.isArabic ? 'طبيعي' : 'Normal';
        break;
      case 'warning':
        statusColor = const Color(0xFFF59E0B);
        statusText = widget.isArabic ? 'تحذير' : 'Attention';
        break;
      case 'alert':
        statusColor = const Color(0xFFEF4444);
        statusText = widget.isArabic ? 'تنبيه' : 'Alerte';
        break;
      default:
        statusColor = const Color(0xFF64748B);
        statusText = widget.isArabic ? 'غير محدد' : 'Non défini';
    }

    return DataRow(
      cells: [
        DataCell(Text(date)),
        DataCell(Text(weight)),
        DataCell(Text(height)),
        DataCell(Text(head)),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
