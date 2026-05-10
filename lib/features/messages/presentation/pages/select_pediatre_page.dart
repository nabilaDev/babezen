import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../providers/message_provider.dart';
import '../providers/pediatre_provider.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../features/auth/domain/models/user_model.dart';
import '../../../baby/domain/models/baby_model.dart';
import '../../../../core/providers/baby_provider.dart';

class SelectPediatrePage extends ConsumerStatefulWidget {
  const SelectPediatrePage({super.key});

  @override
  ConsumerState<SelectPediatrePage> createState() => _SelectPediatrePageState();
}

class _SelectPediatrePageState extends ConsumerState<SelectPediatrePage> {
  UserModel? _selectedPediatre;
  BabyModel? _selectedBaby;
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
    final pediatres = ref.watch(pediatresProvider);
    
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    final babies = ref.watch(babiesByParentProvider(currentUser.id));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isArabic ? 'اختيار طبيب الأطفال' : 'Sélectionner un pédiatre',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Sélection du bébé
          _buildBabySelector(isArabic),
          
          const SizedBox(height: 16),
          
          // Barre de recherche
          _buildSearchBar(isArabic),
          
          // Liste des pédiatres
          Expanded(
            child: pediatres.when(
              data: (pediatresList) {
                final filteredPediatres = _filterPediatres(pediatresList);
                
                if (filteredPediatres.isEmpty) {
                  return _buildEmptyState(isArabic);
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredPediatres.length,
                  itemBuilder: (context, index) {
                    final pediatre = filteredPediatres[index];
                    return _buildPediatreCard(pediatre, isArabic);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => _buildErrorState(isArabic),
            ),
          ),
          
          // Bouton de sélection
          if (_selectedPediatre != null) _buildSelectionButton(isArabic),
        ],
      ),
    );
  }

  Widget _buildBabySelector(bool isArabic) {
    final currentUser = ref.watch(currentUserProvider);
    if (currentUser == null) return const SizedBox.shrink();
    
    final babies = ref.watch(babiesByParentProvider(currentUser.id));
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.child_care,
                color: const Color(0xFF10B981),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'اختيار الطفل' : 'Sélectionner l\'enfant',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          babies.when(
            data: (babiesList) {
              if (babiesList.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.child_care_outlined,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isArabic ? 'لا يوجد أطفال' : 'Aucun enfant',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isArabic 
                          ? 'أضف طفلاً أولاً للبدء في المحادثة'
                          : 'Ajoutez un enfant d\'abord pour commencer la conversation',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => context.go('/add-baby'),
                        icon: const Icon(Icons.add, size: 16),
                        label: Text(isArabic ? 'إضافة طفل' : 'Ajouter un enfant'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              return DropdownButtonFormField<String>(
                value: _selectedBaby?.id,
                decoration: InputDecoration(
                  hintText: isArabic ? 'اختر طفلاً...' : 'Choisissez un enfant...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF10B981)),
                  ),
                ),
                items: babiesList.map((baby) {
                  return DropdownMenuItem<String>(
                    value: baby.id,
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: Text(
                              baby.name[0],
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              baby.name,
                              style: const TextStyle(
                                fontSize: 14,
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
                onChanged: (value) {
                  if (value != null) {
                    final baby = babiesList.firstWhere((b) => b.id == value);
                    setState(() {
                      _selectedBaby = baby;
                    });
                  }
                },
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (error, _) => Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red[400],
                  ),
                  const SizedBox(height: 12),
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
                    error.toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isArabic) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: isArabic 
            ? 'البحث عن طبيب الأطفال...'
            : 'Rechercher un pédiatre...',
          hintStyle: TextStyle(
            color: Colors.grey[400],
            fontSize: 16,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: Colors.grey[400],
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildPediatreCard(UserModel pediatre, bool isArabic) {
    final isSelected = _selectedPediatre?.id == pediatre.id;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected 
            ? const Color(0xFF3B82F6) 
            : const Color(0xFFE2E8F0),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedPediatre = pediatre;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isSelected 
                    ? const Color(0xFF3B82F6).withOpacity(0.1)
                    : const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(
                  Icons.medical_services,
                  color: isSelected 
                    ? const Color(0xFF3B82F6)
                    : const Color(0xFF10B981),
                  size: 30,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Informations
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pediatre.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isSelected 
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFF1E293B),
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
                          color: Colors.amber[600],
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '4.8',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.amber[600],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.people,
                          color: Colors.grey[500],
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '150+ patients',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Indicateur de sélection
              if (isSelected)
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3B82F6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionButton(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_services,
                color: const Color(0xFF3B82F6),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic 
                    ? 'تم اختيار: ${_selectedPediatre!.name}'
                    : 'Sélectionné: ${_selectedPediatre!.name}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: isArabic ? 'إرسال رسالة' : 'Envoyer un message',
                  onPressed: () {
                    if (_selectedBaby != null) {
                      context.go('/parent-chat/${_selectedPediatre!.id}?name=${Uri.encodeComponent(_selectedPediatre!.name)}&baby=${Uri.encodeComponent(_selectedBaby!.name)}');
                    }
                  },
                  backgroundColor: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: isArabic ? 'تأكيد الاختيار' : 'Confirmer',
                  onPressed: () {
                    _confirmSelection();
                  },
                  backgroundColor: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.medical_services,
                size: 64,
                color: Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic 
                ? 'لا توجد أطباء أطفال متاحين'
                : 'Aucun pédiatre disponible',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic 
                ? 'حاول البحث بكلمات مختلفة أو تحقق لاحقاً'
                : 'Essayez une recherche différente ou revenez plus tard',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(bool isArabic) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Color(0xFFEF4444),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic 
                ? 'خطأ في التحميل'
                : 'Erreur de chargement',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic 
                ? 'تعذر تحميل قائمة أطباء الأطفال'
                : 'Impossible de charger la liste des pédiatres',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: isArabic ? 'إعادة المحاولة' : 'Réessayer',
              onPressed: () {
                // TODO: Implémenter le rechargement
              },
              backgroundColor: const Color(0xFF3B82F6),
            ),
          ],
        ),
      ),
    );
  }

  List<UserModel> _filterPediatres(List<UserModel> pediatres) {
    if (_searchQuery.isEmpty) return pediatres;
    
    return pediatres.where((pediatre) {
      return pediatre.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             pediatre.email.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _confirmSelection() {
    if (_selectedPediatre != null && _selectedBaby != null) {
      // TODO: Sauvegarder la sélection du pédiatre et de l'enfant
      final isArabic = ref.read(languageProvider) == 'ar';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic 
              ? 'تم اختيار الطبيب ${_selectedPediatre!.name} للطفل ${_selectedBaby!.name}'
              : 'Pédiatre ${_selectedPediatre!.name} sélectionné pour ${_selectedBaby!.name}',
          ),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
      context.pop();
    } else {
      final isArabic = ref.read(languageProvider) == 'ar';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic 
              ? 'يرجى اختيار طبيب وطفل'
              : 'Veuillez sélectionner un pédiatre et un enfant',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }
}
