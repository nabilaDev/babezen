import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/domain/models/user_model.dart';

class ProfilMamanWidget extends StatelessWidget {
  final UserModel currentUser;

  const ProfilMamanWidget({
    super.key,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mon profil',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gérez vos informations personnelles',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          
          // Informations personnelles
          _buildPersonalInfo(context),
          const SizedBox(height: 24),
          
          // Informations de contact
          _buildContactInfo(context),
          const SizedBox(height: 24),
          
          // Actions
          _buildActions(context),
        ],
      ),
    );
  }

  Widget _buildPersonalInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
              const Icon(
                Icons.person,
                color: Color(0xFF667eea),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Informations personnelles',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  // TODO: Implémenter l'édition
                },
                icon: const Icon(Icons.edit, color: Color(0xFF667eea)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoRow('Nom complet', currentUser.name),
          _buildInfoRow('Email', currentUser.email),
          _buildInfoRow('Téléphone', currentUser.phone ?? 'Non renseigné'),
          _buildInfoRow('Adresse', currentUser.address ?? 'Non renseignée'),
        ],
      ),
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
              const Icon(
                Icons.contact_phone,
                color: Color(0xFF4caf50),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Informations de contact',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  // TODO: Implémenter l'édition
                },
                icon: const Icon(Icons.edit, color: Color(0xFF4caf50)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInfoRow('Téléphone principal', currentUser.phone ?? 'Non renseigné'),
          _buildInfoRow('Email de contact', currentUser.email),
          _buildInfoRow('Adresse postale', currentUser.address ?? 'Non renseignée'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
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
              _buildActionItem(
                'Modifier le profil',
                'Mettre à jour vos informations',
                Icons.edit,
                const Color(0xFF667eea),
                () {
                  // TODO: Implémenter la modification
                },
              ),
              _buildActionItem(
                'Changer le mot de passe',
                'Sécuriser votre compte',
                Icons.lock,
                const Color(0xFFff9800),
                () {
                  // TODO: Implémenter le changement de mot de passe
                },
              ),
              _buildActionItem(
                'Paramètres de confidentialité',
                'Gérer vos données personnelles',
                Icons.privacy_tip,
                const Color(0xFF4caf50),
                () {
                  // TODO: Implémenter les paramètres de confidentialité
                },
              ),
              _buildActionItem(
                'Supprimer le compte',
                'Supprimer définitivement votre compte',
                Icons.delete,
                const Color(0xFFEF4444),
                () {
                  // TODO: Implémenter la suppression du compte
                },
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionItem(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isLast = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: isLast 
              ? null 
              : const Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0)),
                ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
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
      ),
    );
  }
}
