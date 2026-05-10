import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../baby/domain/models/baby_model.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../../core/providers/pediatre_provider.dart';

class PediatreSelectionWidget extends ConsumerStatefulWidget {
  final BabyModel baby;

  const PediatreSelectionWidget({
    super.key,
    required this.baby,
  });

  @override
  ConsumerState<PediatreSelectionWidget> createState() => _PediatreSelectionWidgetState();
}

class _PediatreSelectionWidgetState extends ConsumerState<PediatreSelectionWidget> {
  UserModel? _selectedPediatre;
  final _messageController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pediatresAsync = ref.watch(pediatresProvider);
    
    return pediatresAsync.when(
      data: (pediatres) => _buildContent(context, pediatres),
      loading: () => _buildLoadingState(context),
      error: (_, __) => _buildErrorState(context),
    );
  }

  Widget _buildContent(BuildContext context, List<UserModel> pediatres) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isMobile = screenWidth < 600;
        final isTablet = screenWidth >= 600 && screenWidth < 900;
        
        return Container(
          padding: EdgeInsets.all(isMobile ? 20 : 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // En-tête responsive
              Row(
                children: [
                  Container(
                    width: isMobile ? 36 : 40,
                    height: isMobile ? 36 : 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(isMobile ? 18 : 20),
                    ),
                    child: Icon(
                      Icons.medical_services,
                      color: Colors.white,
                      size: isMobile ? 18 : 20,
                    ),
                  ),
                  SizedBox(width: isMobile ? 10 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Attribuer un pédiatre',
                          style: TextStyle(
                            fontSize: isMobile ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          'Pour ${widget.baby.name}',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
          
              SizedBox(height: isMobile ? 16 : 20),
              
              // Sélection du pédiatre responsive
              Text(
                'Choisissez un pédiatre',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: isMobile ? 10 : 12),
              
              if (pediatres.isEmpty)
                _buildNoPediatresAvailable(isMobile)
              else
                SizedBox(
                  height: isMobile ? 150 : isTablet ? 180 : 200,
                  child: SingleChildScrollView(
                    child: _buildPediatresList(pediatres, isMobile),
                  ),
                ),
          
              SizedBox(height: isMobile ? 16 : 20),
              
              // Message optionnel responsive
              Text(
                'Message (optionnel)',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: isMobile ? 10 : 12),
              
              SizedBox(
                height: isMobile ? 70 : 80,
                child: TextField(
                  controller: _messageController,
                  maxLines: 3,
                  style: TextStyle(fontSize: isMobile ? 14 : 16),
                  decoration: InputDecoration(
                    hintText: 'Expliquez pourquoi vous souhaitez ce pédiatre...',
                    hintStyle: TextStyle(fontSize: isMobile ? 14 : 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      borderSide: const BorderSide(color: Color(0xFF42A5F5), width: 2),
                    ),
                    contentPadding: EdgeInsets.all(isMobile ? 12 : 16),
                  ),
                ),
              ),
          
              SizedBox(height: isMobile ? 20 : 24),
              
              // Boutons d'action responsive
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 12 : 16,
                        ),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                        ),
                      ),
                      child: Text(
                        'Annuler',
                        style: TextStyle(
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: isMobile ? 12 : 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selectedPediatre != null ? _handleSubmit : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF42A5F5),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 12 : 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                        ? SizedBox(
                            width: isMobile ? 18 : 20,
                            height: isMobile ? 18 : 20,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Envoyer la demande',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: isMobile ? 14 : 16,
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoPediatresAvailable(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.medical_services_outlined,
            size: isMobile ? 40 : 48,
            color: Colors.grey[400],
          ),
          SizedBox(height: isMobile ? 10 : 12),
          Text(
            'Aucun pédiatre disponible',
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: isMobile ? 6 : 8),
          Text(
            'Aucun pédiatre n\'est actuellement disponible sur la plateforme.',
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPediatresList(List<UserModel> pediatres, bool isMobile) {
    return Column(
      children: pediatres.map((pediatre) {
        final isSelected = _selectedPediatre?.id == pediatre.id;
        
        return Container(
          margin: EdgeInsets.only(bottom: isMobile ? 8 : 12),
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedPediatre = pediatre;
              });
            },
            borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
            child: Container(
              padding: EdgeInsets.all(isMobile ? 12 : 16),
              decoration: BoxDecoration(
                color: isSelected 
                  ? const Color(0xFF42A5F5).withOpacity(0.1)
                  : Colors.white,
                borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                border: Border.all(
                  color: isSelected 
                    ? const Color(0xFF42A5F5)
                    : const Color(0xFFE2E8F0),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  // Avatar du pédiatre responsive
                  Container(
                    width: isMobile ? 40 : 50,
                    height: isMobile ? 40 : 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(isMobile ? 20 : 25),
                    ),
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: isMobile ? 20 : 24,
                    ),
                  ),
                  SizedBox(width: isMobile ? 12 : 16),
                  
                  // Informations du pédiatre responsive
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${pediatre.name}',
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        SizedBox(height: isMobile ? 2 : 4),
                        Text(
                          pediatre.speciality ?? 'Pédiatrie générale',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: isMobile ? 2 : 4),
                        Text(
                          '${pediatre.experience ?? 'N/A'} ans d\'expérience',
                          style: TextStyle(
                            fontSize: isMobile ? 10 : 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Indicateur de sélection responsive
                  if (isSelected)
                    Container(
                      width: isMobile ? 20 : 24,
                      height: isMobile ? 20 : 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFF42A5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        color: Colors.white,
                        size: isMobile ? 12 : 16,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _handleSubmit() async {
    if (_selectedPediatre == null) return;

    setState(() => _isLoading = true);

    try {
      // TODO: Implémenter l'envoi de la demande d'attribution
      await Future.delayed(const Duration(seconds: 1)); // Simulation
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Demande envoyée à Dr. ${_selectedPediatre!.name}',
            ),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Chargement des pédiatres...',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'Erreur de chargement',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Impossible de charger la liste des pédiatres.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              ref.invalidate(pediatresProvider);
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
    );
  }
}
