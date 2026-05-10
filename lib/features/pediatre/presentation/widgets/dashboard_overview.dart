import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/auth/domain/models/user_model.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../attribution/presentation/providers/attribution_provider.dart';
import '../../../messages/presentation/providers/message_provider.dart';
import '../../../messages/domain/models/message_model.dart';

class DashboardOverview extends ConsumerWidget {
  final UserModel currentUser;
  
  const DashboardOverview({
    super.key,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    // Récupérer le nombre réel de patients (attributions acceptées)
    final acceptedAttributionsAsync = ref.watch(acceptedAttributionsByPediatreProvider(currentUser.id));
    final patientsCount = acceptedAttributionsAsync.when(
      data: (attributions) => attributions.length,
      loading: () => 0,
      error: (_, __) => 0,
    );
    
    // Récupérer le nombre de messages non lus
    final conversationsAsync = ref.watch(conversationsProvider(currentUser.id));
    final unreadMessagesCount = conversationsAsync.when(
      data: (conversations) => conversations.fold(0, (sum, conv) => sum + conv.unreadCount),
      loading: () => 0,
      error: (_, __) => 0,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistiques principales
          _buildMainStats(ref, isArabic, patientsCount, unreadMessagesCount),
          
          const SizedBox(height: 24),
          
          // Graphiques et tendances - Responsive
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final isMobile = screenWidth < 768;
              
              if (isMobile) {
                return Column(
                  children: [
                    _buildRevenueChart(),
                    const SizedBox(height: 16),
                    _buildQuickActions(),
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildRevenueChart(),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildQuickActions(),
                    ),
                  ],
                );
              }
            },
          ),
          
          const SizedBox(height: 24),
          
          // Messages récents - Responsive
          _buildRecentMessages(ref, isArabic),
        ],
      ),
    );
  }

  Widget _buildMainStats(WidgetRef ref, bool isArabic, int patientsCount, int unreadMessagesCount) {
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
            'Vue d\'ensemble',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          
          // Layout responsive pour les statistiques
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final isMobile = screenWidth < 768;
              final isTablet = screenWidth >= 768 && screenWidth < 1024;
              
              if (isMobile) {
                // Layout mobile : 3 cartes
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: isArabic ? 'المرضى النشطون' : 'Patients Actifs',
                            value: '$patientsCount',
                            subtitle: isArabic ? 'مرضى مقبولون' : 'Patients acceptés',
                            icon: Icons.people,
                            color: const Color(0xFF10B981),
                            trend: '',
                            isMobile: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatCard(
                            title: isArabic ? 'الرسائل غير المقروءة' : 'Messages Non Lus',
                            value: '$unreadMessagesCount',
                            subtitle: isArabic ? 'رسائل جديدة' : 'Nouveaux messages',
                            icon: Icons.message,
                            color: const Color(0xFF8B5CF6),
                            trend: '',
                            isMobile: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: isArabic ? 'إيرادات الشهر' : 'Revenus du Mois',
                            value: '2,400 TND',
                            subtitle: isArabic ? 'العمولة: 240 دينار' : 'Commission: 240 TND',
                            icon: Icons.account_balance_wallet,
                            color: const Color(0xFFF59E0B),
                            trend: '',
                            isMobile: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(child: SizedBox()), // Espace vide pour garder le layout
                      ],
                    ),
                  ],
                );
              } else if (isTablet) {
                // Layout tablette : 3 cartes
                return Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: isArabic ? 'المرضى النشطون' : 'Patients Actifs',
                        value: '$patientsCount',
                        subtitle: isArabic ? 'مرضى مقبولون' : 'Patients acceptés',
                        icon: Icons.people,
                        color: const Color(0xFF10B981),
                        trend: '',
                        isMobile: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: isArabic ? 'الرسائل غير المقروءة' : 'Messages Non Lus',
                        value: '$unreadMessagesCount',
                        subtitle: isArabic ? 'رسائل جديدة' : 'Nouveaux messages',
                        icon: Icons.message,
                        color: const Color(0xFF8B5CF6),
                        trend: '',
                        isMobile: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: isArabic ? 'إيرادات الشهر' : 'Revenus du Mois',
                        value: '2,400 TND',
                        subtitle: isArabic ? 'العمولة: 240 دينار' : 'Commission: 240 TND',
                        icon: Icons.account_balance_wallet,
                        color: const Color(0xFFF59E0B),
                        trend: '',
                        isMobile: false,
                      ),
                    ),
                  ],
                );
              } else {
                // Layout desktop : 3 colonnes
                return Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: isArabic ? 'المرضى النشطون' : 'Patients Actifs',
                        value: '$patientsCount',
                        subtitle: isArabic ? 'مرضى مقبولون' : 'Patients acceptés',
                        icon: Icons.people,
                        color: const Color(0xFF10B981),
                        trend: '',
                        isMobile: false,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        title: isArabic ? 'الرسائل غير المقروءة' : 'Messages Non Lus',
                        value: '$unreadMessagesCount',
                        subtitle: isArabic ? 'رسائل جديدة' : 'Nouveaux messages',
                        icon: Icons.message,
                        color: const Color(0xFF8B5CF6),
                        trend: '',
                        isMobile: false,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        title: isArabic ? 'إيرادات الشهر' : 'Revenus du Mois',
                        value: '2,400 TND',
                        subtitle: isArabic ? 'العمولة: 240 دينار' : 'Commission: 240 TND',
                        icon: Icons.account_balance_wallet,
                        color: const Color(0xFFF59E0B),
                        trend: '',
                        isMobile: false,
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String trend,
    bool isMobile = false,
  }) {
    final isPositive = trend.isNotEmpty && trend.startsWith('+');
    final showTrend = trend.isNotEmpty;
    
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: isMobile ? _buildMobileStatCard(title, value, subtitle, icon, color, trend, isPositive, showTrend) : _buildDesktopStatCard(title, value, subtitle, icon, color, trend, isPositive, showTrend),
    );
  }

  Widget _buildMobileStatCard(String title, String value, String subtitle, IconData icon, Color color, String trend, bool isPositive, bool showTrend) {
    return Column(
      children: [
        // Header avec icône et trend
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const Spacer(),
            if (showTrend)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isPositive ? const Color(0xFF10B981).withOpacity(0.1) : const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  trend,
                  style: TextStyle(
                    color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        
        // Valeur principale
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        
        // Titre
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        
        // Sous-titre
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 9,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildDesktopStatCard(String title, String value, String subtitle, IconData icon, Color color, String trend, bool isPositive, bool showTrend) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const Spacer(),
            if (showTrend)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive ? const Color(0xFF10B981).withOpacity(0.1) : const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  trend,
                  style: TextStyle(
                    color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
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
        ),
      ],
    );
  }

  Widget _buildRevenueChart() {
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
            'Évolution des Revenus',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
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
                    'Graphique des revenus',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Les graphiques seront ajoutés bientôt',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Légende
          Row(
            children: [
              _buildLegendItem('Ce mois', const Color(0xFF3B82F6)),
              const SizedBox(width: 16),
              _buildLegendItem('Mois dernier', const Color(0xFF10B981)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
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
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF64748B),
          ),
        ),
      ],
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
          
          _buildQuickActionItem(
            icon: Icons.calendar_today,
            title: 'Nouveau RDV',
            subtitle: 'Planifier un rendez-vous',
            color: const Color(0xFF3B82F6),
          ),
          const SizedBox(height: 12),
          _buildQuickActionItem(
            icon: Icons.message,
            title: 'Envoyer Message',
            subtitle: 'Contacter un parent',
            color: const Color(0xFF8B5CF6),
          ),
          const SizedBox(height: 12),
          _buildQuickActionItem(
            icon: Icons.person_add,
            title: 'Nouveau Patient',
            subtitle: 'Ajouter un patient',
            color: const Color(0xFF10B981),
          ),
          const SizedBox(height: 12),
          _buildQuickActionItem(
            icon: Icons.settings,
            title: 'Paramètres',
            subtitle: 'Configurer l\'agenda',
            color: const Color(0xFFF59E0B),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.grey[400],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentMessages(WidgetRef ref, bool isArabic) {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const SizedBox.shrink();
    }
    
    // Récupérer les conversations depuis Firestore
    final conversationsAsync = ref.watch(conversationsProvider(currentUser.id));
    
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
          Row(
            children: [
              Text(
                isArabic ? 'الرسائل الأخيرة' : 'Messages Récents',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: Text(isArabic ? 'عرض الكل' : 'Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          conversationsAsync.when(
            data: (conversations) {
              if (conversations.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.message_outlined,
                          size: 48,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isArabic ? 'لا توجد رسائل' : 'Aucun message',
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
              
              // Prendre les 3 conversations les plus récentes
              final recentConversations = conversations.take(3).toList();
              
              return Column(
                children: recentConversations.map((conversation) {
                  final lastMessage = conversation.lastMessage;
                  final isUnread = conversation.unreadCount > 0;
                  final isRead = lastMessage != null && 
                      (lastMessage.status == MessageStatus.read || 
                       (lastMessage.senderId == currentUser.id));
                  
                  return _buildMessageItem(
                    sender: conversation.parentName,
                    child: conversation.babyName,
                    message: lastMessage?.text ?? (isArabic ? 'لا توجد رسائل' : 'Aucun message'),
                    time: _formatMessageTime(lastMessage?.timestamp ?? conversation.lastActivity, isArabic),
                    isUnread: isUnread,
                    isRead: isRead,
                    messageStatus: lastMessage?.status,
                    isArabic: isArabic,
                  );
                }).toList(),
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isArabic ? 'خطأ في تحميل الرسائل' : 'Erreur de chargement',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.red[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatMessageTime(DateTime timestamp, bool isArabic) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inDays == 0) {
      // Aujourd'hui - afficher l'heure
      final hour = timestamp.hour.toString().padLeft(2, '0');
      final minute = timestamp.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } else if (difference.inDays == 1) {
      return isArabic ? 'أمس' : 'Hier';
    } else if (difference.inDays < 7) {
      return isArabic ? 'منذ ${difference.inDays} أيام' : 'Il y a ${difference.inDays}j';
    } else {
      final day = timestamp.day;
      final month = timestamp.month;
      final monthNames = isArabic 
        ? ['', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر']
        : ['', 'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
      return '$day ${monthNames[month]}';
    }
  }

  Widget _buildMessageItem({
    required String sender,
    required String child,
    required String message,
    required String time,
    required bool isUnread,
    required bool isRead,
    MessageStatus? messageStatus,
    required bool isArabic,
  }) {
    
    // Déterminer le statut du message pour l'affichage
    String statusText = '';
    Color statusColor = Colors.grey;
    
    if (messageStatus != null) {
      switch (messageStatus) {
        case MessageStatus.read:
          statusText = isArabic ? 'مقروء' : 'Vu';
          statusColor = const Color(0xFF10B981);
          break;
        case MessageStatus.delivered:
          statusText = isArabic ? 'تم التسليم' : 'Livré';
          statusColor = const Color(0xFF3B82F6);
          break;
        case MessageStatus.sent:
          statusText = isArabic ? 'تم الإرسال' : 'Envoyé';
          statusColor = Colors.grey[600]!;
          break;
        case MessageStatus.failed:
          statusText = isArabic ? 'فشل' : 'Échec';
          statusColor = const Color(0xFFEF4444);
          break;
      }
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread ? const Color(0xFF3B82F6).withOpacity(0.05) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUnread ? const Color(0xFF3B82F6).withOpacity(0.2) : const Color(0xFFE2E8F0),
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
              Icons.person,
              color: Color(0xFF8B5CF6),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      sender,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '($child)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (messageStatus != null && !isUnread)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Row(
                              children: [
                                Icon(
                                  messageStatus == MessageStatus.read 
                                    ? Icons.done_all 
                                    : messageStatus == MessageStatus.delivered
                                      ? Icons.done_all
                                      : Icons.done,
                                  size: 14,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statusText,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: statusColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        message,
                        style: TextStyle(
                          fontSize: 12,
                          color: isUnread ? const Color(0xFF1E293B) : Colors.grey[600],
                          fontWeight: isUnread ? FontWeight.w500 : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isUnread)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isArabic ? 'جديد' : 'Nouveau',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (isUnread)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF3B82F6),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
