import 'package:flutter/material.dart';

class ParametresWidget extends StatelessWidget {
  const ParametresWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Notifications
          _buildSection(
            title: 'Notifications',
            icon: Icons.notifications,
            children: [
              _buildSwitchItem('Nouveau RDV', true),
              _buildSwitchItem('Annulation RDV', true),
              _buildSwitchItem('Nouveau message', true),
              _buildSwitchItem('Rappel RDV', true),
              _buildSwitchItem('Résumé quotidien', false),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Sécurité
          _buildSection(
            title: 'Sécurité',
            icon: Icons.security,
            children: [
              _buildActionItem('Modifier le mot de passe', Icons.lock, () {}),
              _buildActionItem('Authentification 2FA', Icons.verified_user, () {}),
              _buildActionItem('Sessions actives', Icons.devices, () {}),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Préférences
          _buildSection(
            title: 'Préférences',
            icon: Icons.settings,
            children: [
              _buildActionItem('Langue', Icons.language, () {}),
              _buildActionItem('Fuseau horaire', Icons.schedule, () {}),
              _buildActionItem('Thème', Icons.palette, () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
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
              Icon(icon, color: const Color(0xFF42A5F5), size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchItem(String title, bool value) {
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
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: (newValue) {},
            activeColor: const Color(0xFF42A5F5),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(String title, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF42A5F5)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF64748B)),
        onTap: onTap,
      ),
    );
  }
}
