import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../attribution/presentation/providers/attribution_provider.dart';
import '../../../attribution/domain/models/attribution_model.dart';

class PediatrePatientsList extends ConsumerStatefulWidget {
  final bool isArabic;
  
  const PediatrePatientsList({
    super.key,
    required this.isArabic,
  });

  @override
  ConsumerState<PediatrePatientsList> createState() => _PediatrePatientsListState();
}

class _PediatrePatientsListState extends ConsumerState<PediatrePatientsList> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final attributionsAsync = ref.watch(acceptedAttributionsByPediatreProvider(currentUser.id));

    return attributionsAsync.when(
      data: (attributions) => _buildContent(attributions),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Erreur: $error'),
      ),
    );
  }

  Widget _buildContent(List<AttributionModel> attributions) {
    // Filtrer par recherche (rechercher par nom d'enfant ou nom de parent)
    final filteredAttributions = attributions.where((attribution) {
      if (_searchController.text.isEmpty) return true;
      final searchLower = _searchController.text.toLowerCase();
      return attribution.babyName.toLowerCase().contains(searchLower) ||
             attribution.mamanName.toLowerCase().contains(searchLower);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec recherche
          _buildHeader(),
          
          const SizedBox(height: 20),
          
          // Liste des patients ou état vide
          filteredAttributions.isEmpty 
            ? _buildEmptyState() 
            : _buildPatientsList(filteredAttributions),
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
                  color: const Color(0xFF42A5F5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.child_care,
                  color: Color(0xFF42A5F5),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isArabic ? 'مرضاي' : 'Mes Patients',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Barre de recherche
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: widget.isArabic ? 'البحث عن مريض...' : 'Rechercher un patient...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF42A5F5), width: 2),
              ),
            ),
            onChanged: (value) {
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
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
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF42A5F5).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.people_outline,
                size: 60,
                color: Color(0xFF42A5F5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.isArabic ? 'لا يوجد مرضى' : 'Aucun patient',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.isArabic 
                ? 'لم تقبل بعد أي طلبات من الأمهات'
                : 'Vous n\'avez pas encore accepté de demandes de parents',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientsList(List<AttributionModel> attributions) {
    return Column(
      children: attributions.map((attribution) => _buildPatientCard(attribution)).toList(),
    );
  }

  Widget _buildPatientCard(AttributionModel attribution) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF10B981).withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar de l'enfant
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Center(
              child: attribution.babyName.isNotEmpty
                ? Text(
                    attribution.babyName[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF8B5CF6),
                    ),
                  )
                : const Icon(
                    Icons.child_care,
                    size: 30,
                    color: Color(0xFF8B5CF6),
                  ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Informations du patient
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nom de l'enfant (principal)
                Row(
                  children: [
                    const Icon(
                      Icons.child_care,
                      size: 18,
                      color: Color(0xFF8B5CF6),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        attribution.babyName.isNotEmpty 
                          ? attribution.babyName
                          : (widget.isArabic ? 'طفل' : 'Enfant'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.isArabic ? 'نشط' : 'Actif',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Nom du parent
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${widget.isArabic ? "الوالد:" : "Parent:"} ${attribution.mamanName}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 4),
                
                // Email du parent
                Row(
                  children: [
                    Icon(
                      Icons.email,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        attribution.mamanEmail,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 4),
                
                // Date d'acceptation
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.isArabic 
                        ? 'منذ ${_getTimeAgo(attribution.acceptedAt ?? attribution.createdAt)}'
                        : 'Depuis ${_getTimeAgo(attribution.acceptedAt ?? attribution.createdAt)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Actions
          Column(
            children: [
              IconButton(
                onPressed: () {
                  // TODO: Voir le profil du patient
                },
                icon: const Icon(Icons.visibility, color: Color(0xFF42A5F5)),
                tooltip: widget.isArabic ? 'عرض التفاصيل' : 'Voir les détails',
              ),
              IconButton(
                onPressed: () {
                  // TODO: Envoyer un message
                },
                icon: const Icon(Icons.message, color: Color(0xFF66BB6A)),
                tooltip: widget.isArabic ? 'إرسال رسالة' : 'Envoyer un message',
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return widget.isArabic ? '$years سنة' : '$years an${years > 1 ? 's' : ''}';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return widget.isArabic ? '$months شهر' : '$months mois';
    } else if (difference.inDays > 0) {
      return widget.isArabic ? '${difference.inDays} يوم' : '${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return widget.isArabic ? '${difference.inHours} ساعة' : '${difference.inHours}h';
    } else {
      return widget.isArabic ? 'الآن' : 'maintenant';
    }
  }
}
