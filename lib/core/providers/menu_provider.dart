import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/menu/domain/models/menu_model.dart';
import '../../features/menu/domain/repositories/menu_repository.dart';
import '../../features/menu/data/repositories/menu_repository_impl.dart';
import 'baby_provider.dart';

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  return MenuRepositoryImpl();
});

final todayMenuProvider = FutureProvider<MenuModel?>((ref) {
  final menuRepository = ref.watch(menuRepositoryProvider);
  final selectedBaby = ref.watch(selectedBabyProvider);
  
  if (selectedBaby != null) {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return menuRepository.getMenuByDateRange(startOfDay, endOfDay).then((menus) {
      return menus.isNotEmpty ? menus.first : null;
    });
  }
  
  return Future.value(null);
});

final menuHistoryProvider = FutureProvider<List<MenuModel>>((ref) {
  final menuRepository = ref.watch(menuRepositoryProvider);
  final selectedBaby = ref.watch(selectedBabyProvider);
  
  if (selectedBaby != null) {
    return menuRepository.getMenuHistory();
  }
  
  return Future.value([]);
});