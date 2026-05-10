import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/baby_provider.dart';
import '../../../messages/presentation/providers/pediatre_provider.dart';
import '../../../baby/domain/models/baby_model.dart';
import '../providers/attribution_provider.dart';
import '../../domain/models/attribution_model.dart';

class PediatreAttributionWidget extends ConsumerStatefulWidget {
  const PediatreAttributionWidget({super.key});

  @override
  ConsumerState<PediatreAttributionWidget> createState() => _PediatreAttributionWidgetState();
}

class _PediatreAttributionWidgetState extends ConsumerState<PediatreAttributionWidget> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final activeAttribution = ref.watch(activeAttributionByMamanProvider(currentUser.id));
    final pediatres = ref.watch(pediatresProvider);

    return Container(
      margin: const EdgeInsets.all(16),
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
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.medical_services,
                  color: Color(0xFF3B82F6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'طبيب الأطفال المخصص' : 'Mon Pédiatre',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      isArabic 
                        ? 'اختر طبيب الأطفال الخاص بك'
                        : 'Choisissez votre pédiatre',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Bouton de rafraîchissement
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'حالة الطبيب' : 'État de l\'Attribution',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              IconButton(
                onPressed: () {
                  // Forcer la mise à jour des providers
                  ref.invalidate(activeAttributionByMamanProvider(currentUser.id));
                  ref.invalidate(attributionsByMamanProvider(currentUser.id));
                },
                icon: const Icon(Icons.refresh, color: Color(0xFF3B82F6)),
                tooltip: isArabic ? 'تحديث' : 'Actualiser',
              ),
            ],
          ),

          const SizedBox(height: 12),

          // État de l'attribution actuelle
          activeAttribution.when(
            data: (attribution) {
              if (attribution != null) {
                return _buildActiveAttribution(attribution, isArabic);
              } else {
                // Vérifier s'il y a des demandes en attente
                return ref.watch(attributionsByMamanProvider(currentUser.id)).when(
                  data: (attributions) {
                    final pendingAttributions = attributions.where((a) => a.isPending).toList();
                    if (pendingAttributions.isNotEmpty) {
                      return _buildPendingAttribution(pendingAttributions.first, isArabic);
                    } else {
                      return _buildNoAttribution(isArabic);
                    }
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => _buildErrorState(error.toString(), isArabic),
                );
              }
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _buildErrorState(error.toString(), isArabic),
          ),

          const SizedBox(height: 20),

          // Message d'information sur la limitation
          if (activeAttribution.value != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: const Color(0xFF3B82F6),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic
                        ? 'يمكنك اختيار طبيب واحد فقط في كل مرة. لحذف الطبيب الحالي، استخدم زر الحذف أعلاه.'
                        : 'Vous ne pouvez avoir qu\'un seul pédiatre à la fois. Pour changer, supprimez l\'attribution actuelle.',
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF3B82F6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Liste des pédiatres disponibles
          if (activeAttribution.value == null) ...[
            Text(
              isArabic ? 'الأطباء المتاحون' : 'Pédiatres Disponibles',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 12),

            // Barre de recherche
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: isArabic ? 'البحث عن طبيب...' : 'Rechercher un pédiatre...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),

            const SizedBox(height: 16),

            // Liste des pédiatres
            pediatres.when(
              data: (pediatresList) {
                final filteredPediatres = _filterPediatres(pediatresList);
                
                if (filteredPediatres.isEmpty) {
                  return _buildEmptyPediatres(isArabic);
                }

                return SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: filteredPediatres.length,
                    itemBuilder: (context, index) {
                      final pediatre = filteredPediatres[index];
                      return _buildPediatreCard(pediatre, isArabic);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _buildErrorState(error.toString(), isArabic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveAttribution(AttributionModel attribution, bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle,
                color: const Color(0xFF10B981),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'تم قبول طلبك' : 'Demande Acceptée',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    attribution.pediatreName[0],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attribution.pediatreName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      attribution.pediatreEmail,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isArabic ? 'نشط' : 'Actif',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _showPediatreDetails(attribution, isArabic),
                    icon: const Icon(Icons.info_outline, color: Color(0xFF3B82F6)),
                    tooltip: isArabic ? 'تفاصيل' : 'Détails',
                  ),
                  IconButton(
                    onPressed: () => _showDeleteConfirmation(attribution, isArabic),
                    icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
                    tooltip: isArabic ? 'حذف' : 'Supprimer',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoAttribution(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.person_search,
            size: 48,
            color: Colors.orange[400],
          ),
          const SizedBox(height: 12),
          Text(
            isArabic ? 'لا يوجد طبيب مخصص' : 'Aucun pédiatre attribué',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isArabic 
              ? 'اختر طبيباً من القائمة أدناه'
              : 'Choisissez un pédiatre dans la liste ci-dessous',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPediatreCard(dynamic pediatre, bool isArabic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                pediatre.name[0],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Infos pédiatre
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pediatre.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pediatre.email,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 16,
                      color: Colors.amber[600],
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '4.8',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.people,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '150+ patients',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bouton de sélection
          ElevatedButton(
            onPressed: () => _showAttributionDialog(pediatre, isArabic),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              isArabic ? 'اختيار' : 'Choisir',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPediatres(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.medical_services_outlined,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            isArabic ? 'لا يوجد أطباء متاحون' : 'Aucun pédiatre disponible',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isArabic 
              ? 'تحقق لاحقاً أو اتصل بالدعم'
              : 'Vérifiez plus tard ou contactez le support',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            isArabic ? 'خطأ في التحميل' : 'Erreur de chargement',
            style: const TextStyle(
              fontSize: 16,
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
        ],
      ),
    );
  }

  List<dynamic> _filterPediatres(List<dynamic> pediatres) {
    if (_searchQuery.isEmpty) return pediatres;
    
    return pediatres.where((pediatre) {
      return pediatre.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             pediatre.email.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _showAttributionDialog(dynamic pediatre, bool isArabic) {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;
    
    final babiesAsync = ref.read(babiesByParentProvider(currentUser.id));
    
    babiesAsync.when(
      loading: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isArabic ? 'جاري التحميل...' : 'Chargement...'),
          ),
        );
      },
      error: (_, __) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'خطأ في تحميل قائمة الأطفال'
                : 'Erreur de chargement des enfants',
            ),
            backgroundColor: Colors.red,
          ),
        );
      },
      data: (babies) {
        if (babies.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic 
                  ? 'يرجى إضافة طفل أولاً'
                  : 'Veuillez ajouter un enfant d\'abord',
              ),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }
        
        BabyModel? selectedBaby;
        
        showDialog(
          context: context,
          builder: (context) => StatefulBuilder(
            builder: (context, setState) => AlertDialog(
              title: Text(
                isArabic ? 'اختيار الطفل' : 'Choisir l\'enfant',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic 
                        ? 'اختر ${pediatre.name} كطبيب لـ:'
                        : 'Choisir ${pediatre.name} comme pédiatre pour :',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ...babies.map((baby) {
                      final isSelected = selectedBaby?.id == baby.id;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedBaby = baby;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected 
                              ? const Color(0xFF3B82F6).withOpacity(0.1)
                              : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                ? const Color(0xFF3B82F6)
                                : const Color(0xFFE2E8F0),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B5CF6).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.child_care,
                                  color: Color(0xFF8B5CF6),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      baby.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    Text(
                                      '${baby.ageInMonths} ${isArabic ? "شهر" : "mois"}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF3B82F6),
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 12),
                    Text(
                      isArabic 
                        ? 'سيتم إرسال طلب إلى الطبيب للموافقة عليه.'
                        : 'Une demande sera envoyée au pédiatre pour approbation.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    isArabic ? 'إلغاء' : 'Annuler',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: selectedBaby != null
                    ? () {
                        Navigator.pop(context);
                        _createAttributionRequest(pediatre, selectedBaby!, isArabic);
                      }
                    : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isArabic ? 'تأكيد' : 'Confirmer'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _createAttributionRequest(dynamic pediatre, BabyModel baby, bool isArabic) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    try {
      final actions = ref.read(attributionActionsProvider);
      
      await actions.createAttributionRequest(
        mamanId: currentUser.id,
        mamanName: currentUser.name,
        mamanEmail: currentUser.email,
        babyId: baby.id,
        babyName: baby.name,
        pediatreId: pediatre.id,
        pediatreName: pediatre.name,
        pediatreEmail: pediatre.email,
        message: isArabic 
          ? 'مرحباً، أود أن يكون طفلي ${baby.name} تحت رعايتكم الطبية.'
          : 'Bonjour, j\'aimerais que mon enfant ${baby.name} soit sous votre supervision médicale.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'تم إرسال الطلب لـ ${baby.name} بنجاح'
                : 'Demande envoyée avec succès pour ${baby.name}',
            ),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'خطأ في إرسال الطلب: $e'
                : 'Erreur lors de l\'envoi: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showPediatreDetails(AttributionModel attribution, bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isArabic ? 'تفاصيل الطبيب' : 'Détails du Pédiatre',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(
              isArabic ? 'الاسم' : 'Nom',
              attribution.pediatreName,
              Icons.person,
            ),
            _buildDetailRow(
              isArabic ? 'البريد الإلكتروني' : 'Email',
              attribution.pediatreEmail,
              Icons.email,
            ),
            _buildDetailRow(
              isArabic ? 'الحالة' : 'Statut',
              attribution.statusText,
              Icons.info,
            ),
            _buildDetailRow(
              isArabic ? 'تاريخ الطلب' : 'Date de demande',
              attribution.createdAt.toString().split(' ')[0],
              Icons.calendar_today,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              isArabic ? 'إغلاق' : 'Fermer',
              style: const TextStyle(color: Color(0xFF3B82F6)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingAttribution(AttributionModel attribution, bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule,
                color: Colors.orange[600],
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'طلب في الانتظار' : 'Demande en Attente',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    attribution.pediatreName[0],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attribution.pediatreName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      attribution.pediatreEmail,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isArabic ? 'في الانتظار' : 'En attente',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (attribution.message != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? 'رسالتك:' : 'Votre message:',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    attribution.message!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showDeleteConfirmation(AttributionModel attribution, bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange[600],
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              isArabic ? 'تأكيد الحذف' : 'Confirmer la Suppression',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic 
                ? 'هل أنت متأكد من أنك تريد حذف هذا الطبيب؟'
                : 'Êtes-vous sûr de vouloir supprimer ce pédiatre ?',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange[600],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic
                        ? 'بعد الحذف، يمكنك اختيار طبيب آخر'
                        : 'Après suppression, vous pourrez choisir un autre pédiatre',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.orange[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              isArabic ? 'إلغاء' : 'Annuler',
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteAttribution(attribution);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              isArabic ? 'حذف' : 'Supprimer',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAttribution(AttributionModel attribution) async {
    try {
      final attributionActions = ref.read(attributionActionsProvider);
      await attributionActions.deleteAttribution(attribution.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(languageProvider) == 'ar' 
                ? 'تم حذف الطبيب بنجاح'
                : 'Pédiatre supprimé avec succès',
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(languageProvider) == 'ar' 
                ? 'خطأ في حذف الطبيب'
                : 'Erreur lors de la suppression',
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
