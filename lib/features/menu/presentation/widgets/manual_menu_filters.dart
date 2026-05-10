import 'package:flutter/material.dart';

class ManualMenuFilters extends StatelessWidget {
  final String selectedFilter;
  final String selectedDifficulty;
  final String selectedCuisine;
  final List<String> selectedTags;
  final Function(String) onFilterChanged;
  final Function(String) onDifficultyChanged;
  final Function(String) onCuisineChanged;
  final Function(List<String>) onTagsChanged;

  const ManualMenuFilters({
    super.key,
    required this.selectedFilter,
    required this.selectedDifficulty,
    required this.selectedCuisine,
    required this.selectedTags,
    required this.onFilterChanged,
    required this.onDifficultyChanged,
    required this.onCuisineChanged,
    required this.onTagsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filtres principaux
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('Tous', selectedFilter == 'Tous', onFilterChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Populaires', selectedFilter == 'Populaires', onFilterChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Mieux notés', selectedFilter == 'Mieux notés', onFilterChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Récents', selectedFilter == 'Récents', onFilterChanged),
            ],
          ),
        ),
        const SizedBox(height: 12),
        
        // Filtres par difficulté
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Text(
                'Difficulté: ',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 8),
              _buildFilterChip('Tous', selectedDifficulty == 'Tous', onDifficultyChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Facile', selectedDifficulty == 'Facile', onDifficultyChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Moyen', selectedDifficulty == 'Moyen', onDifficultyChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Difficile', selectedDifficulty == 'Difficile', onDifficultyChanged),
            ],
          ),
        ),
        const SizedBox(height: 12),
        
        // Filtres par cuisine
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Text(
                'Cuisine: ',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 8),
              _buildFilterChip('Tous', selectedCuisine == 'Tous', onCuisineChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Française', selectedCuisine == 'Française', onCuisineChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Méditerranéenne', selectedCuisine == 'Méditerranéenne', onCuisineChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Asiatique', selectedCuisine == 'Asiatique', onCuisineChanged),
              const SizedBox(width: 8),
              _buildFilterChip('Internationale', selectedCuisine == 'Internationale', onCuisineChanged),
            ],
          ),
        ),
        const SizedBox(height: 12),
        
        // Filtres par tags
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              const Text(
                'Tags: ',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(width: 8),
              _buildTagChip('Bio', selectedTags.contains('Bio'), () {
                _toggleTag('Bio');
              }),
              const SizedBox(width: 8),
              _buildTagChip('Sans gluten', selectedTags.contains('Sans gluten'), () {
                _toggleTag('Sans gluten');
              }),
              const SizedBox(width: 8),
              _buildTagChip('Végétarien', selectedTags.contains('Végétarien'), () {
                _toggleTag('Végétarien');
              }),
              const SizedBox(width: 8),
              _buildTagChip('Rapide', selectedTags.contains('Rapide'), () {
                _toggleTag('Rapide');
              }),
              const SizedBox(width: 8),
              _buildTagChip('Économique', selectedTags.contains('Économique'), () {
                _toggleTag('Économique');
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, Function(String) onChanged) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        onChanged(selected ? label : 'Tous');
      },
      selectedColor: const Color(0xFF667eea).withOpacity(0.2),
      checkmarkColor: const Color(0xFF667eea),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF667eea) : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildTagChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFF667eea).withOpacity(0.2)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected 
                ? const Color(0xFF667eea)
                : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF667eea) : Colors.grey[700],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  void _toggleTag(String tag) {
    final newTags = List<String>.from(selectedTags);
    if (newTags.contains(tag)) {
      newTags.remove(tag);
    } else {
      newTags.add(tag);
    }
    onTagsChanged(newTags);
  }
}
