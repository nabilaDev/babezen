import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../widgets/parent_info_widget.dart';
import '../widgets/medical_history_widget.dart';
import '../../../messages/data/repositories/message_repository_impl.dart';

class ParentProfilePage extends ConsumerStatefulWidget {
  final String parentId;
  final String parentName;
  final String childName;
  
  const ParentProfilePage({
    super.key,
    required this.parentId,
    required this.parentName,
    required this.childName,
  });

  @override
  ConsumerState<ParentProfilePage> createState() => _ParentProfilePageState();
}

class _ParentProfilePageState extends ConsumerState<ParentProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTabIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.05),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B), size: 20),
          ),
        ),
        title: Text(
          isArabic ? 'ملف ${widget.parentName}' : 'Profil de ${widget.parentName}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              _showOptionsMenu(isArabic);
            },
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B), size: 20),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF42A5F5),
              indicatorWeight: 3,
              labelColor: const Color(0xFF42A5F5),
              unselectedLabelColor: const Color(0xFF64748B),
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              tabs: [
                Tab(
                  icon: const Icon(Icons.person_rounded, size: 22),
                  text: isArabic ? 'الملف الشخصي' : 'Profil',
                ),
                Tab(
                  icon: const Icon(Icons.medical_information_rounded, size: 22),
                  text: isArabic ? 'التاريخ الطبي' : 'Historique',
                ),
                Tab(
                  icon: const Icon(Icons.message_rounded, size: 22),
                  text: isArabic ? 'الرسائل' : 'Messages',
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Onglet Profil
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ParentInfoWidget(
              parentId: widget.parentId,
              parentName: widget.parentName,
              childName: widget.childName,
              onScheduleAppointment: () {
                _scheduleAppointment(isArabic);
              },
              onViewProfile: () async {
                await _openConversation(isArabic);
              },
            ),
          ),
          
          // Onglet Historique médical
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: MedicalHistoryWidget(
              childName: widget.childName,
            ),
          ),
          
          // Onglet Messages
          _buildMessagesTab(isArabic),
        ],
      ),
    );
  }

  Widget _buildMessagesTab(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistiques des messages
          Container(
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
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.message,
                    title: isArabic ? 'إجمالي الرسائل' : 'Total messages',
                    value: '24',
                    color: const Color(0xFF42A5F5),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.schedule,
                    title: isArabic ? 'متوسط الاستجابة' : 'Temps de réponse',
                    value: '2h',
                    color: const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.trending_up,
                    title: isArabic ? 'نشاط هذا الشهر' : 'Activité ce mois',
                    value: '8',
                    color: const Color(0xFF8B5CF6),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Derniers messages
          Container(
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
                  isArabic ? 'آخر الرسائل' : 'Derniers messages',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 16),
                
                ..._getRecentMessages(isArabic).map((message) => _buildMessagePreview(message)).toList(),
                
                const SizedBox(height: 16),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.message, size: 18),
                    label: Text(isArabic ? 'عرض جميع الرسائل' : 'Voir tous les messages'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMessagePreview(MessagePreview message) {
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF42A5F5).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                message.sender[0],
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF42A5F5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.sender,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.preview,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.time,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                ),
              ),
              if (message.isUnread)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF42A5F5),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<MessagePreview> _getRecentMessages(bool isArabic) {
    return [
      MessagePreview(
        sender: isArabic ? 'السيدة فاطمة' : 'Mme. Fatima',
        preview: isArabic ? 'ابني يعاني من الحمى...' : 'Mon fils a de la fièvre...',
        time: '10:30',
        isUnread: true,
      ),
      MessagePreview(
        sender: isArabic ? 'السيدة فاطمة' : 'Mme. Fatima',
        preview: isArabic ? 'شكراً لك على النصيحة' : 'Merci pour le conseil',
        time: 'Hier',
        isUnread: false,
      ),
      MessagePreview(
        sender: isArabic ? 'السيدة فاطمة' : 'Mme. Fatima',
        preview: isArabic ? 'هل يمكنني حجز موعد؟' : 'Puis-je prendre RDV ?',
        time: '2 jours',
        isUnread: false,
      ),
    ];
  }

  void _showOptionsMenu(bool isArabic) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isArabic ? 'خيارات' : 'Options',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 20),
            
            _buildOptionItem(
              icon: Icons.calendar_today,
              title: isArabic ? 'حجز موعد' : 'Planifier RDV',
              onTap: () {
                Navigator.pop(context);
                _scheduleAppointment(isArabic);
              },
            ),
            _buildOptionItem(
              icon: Icons.message,
              title: isArabic ? 'إرسال رسالة' : 'Envoyer message',
              onTap: () {
                Navigator.pop(context);
                _openConversation(isArabic);
              },
            ),
            _buildOptionItem(
              icon: Icons.download,
              title: isArabic ? 'تصدير الملف' : 'Exporter dossier',
              onTap: () {
                Navigator.pop(context);
                // TODO: Exporter le dossier
              },
            ),
            _buildOptionItem(
              icon: Icons.archive,
              title: isArabic ? 'أرشفة المحادثة' : 'Archiver conversation',
              onTap: () {
                Navigator.pop(context);
                // TODO: Archiver
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF42A5F5)),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B),
        ),
      ),
      onTap: onTap,
    );
  }

  void _scheduleAppointment(bool isArabic) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isArabic ? 'حجز موعد' : 'Planifier un RDV'),
        content: Text(
          isArabic 
            ? 'سيتم فتح صفحة حجز المواعيد قريباً'
            : 'La page de réservation sera ouverte bientôt',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? 'إلغاء' : 'Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isArabic ? 'موافق' : 'OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _openConversation(bool isArabic) async {
    try {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic 
                  ? 'يجب تسجيل الدخول أولاً'
                  : 'Vous devez être connecté',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
      
      // Récupérer le babyId depuis l'attribution acceptée
      final firestore = FirebaseFirestore.instance;
      final attributionSnapshot = await firestore
          .collection('attributions')
          .where('pediatreId', isEqualTo: currentUser.id)
          .where('mamanId', isEqualTo: widget.parentId)
          .where('status', isEqualTo: 'accepted')
          .limit(1)
          .get();
      
      if (attributionSnapshot.docs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic 
                  ? 'لا توجد محادثة متاحة. يجب قبول طلب الإسناد أولاً.'
                  : 'Aucune conversation disponible. L\'attribution doit être acceptée d\'abord.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
      
      final attributionData = attributionSnapshot.docs.first.data();
      final babyId = attributionData['babyId'] as String? ?? '';
      
      // Obtenir ou créer la conversation
      final messageRepository = MessageRepositoryImpl();
      final conversationId = await messageRepository.createConversation(
        widget.parentId,
        currentUser.id,
        babyId,
      );
      
      // Naviguer vers la page de conversation
      if (mounted) {
        context.go(
          '/conversation/$conversationId?pediatreName=${Uri.encodeComponent(currentUser.name ?? 'Pédiatre')}&babyName=${Uri.encodeComponent(widget.childName)}',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'خطأ في فتح المحادثة: $e'
                : 'Erreur lors de l\'ouverture de la conversation: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class MessagePreview {
  final String sender;
  final String preview;
  final String time;
  final bool isUnread;

  MessagePreview({
    required this.sender,
    required this.preview,
    required this.time,
    required this.isUnread,
  });
}
