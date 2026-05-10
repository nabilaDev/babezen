import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/subscription/domain/models/subscription_model.dart';
import '../../features/subscription/domain/repositories/subscription_repository.dart';
import '../../features/subscription/data/repositories/subscription_repository_impl.dart';
import 'auth_provider.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepositoryImpl();
});

final currentSubscriptionProvider = StreamProvider<SubscriptionModel?>((ref) {
  final subscriptionRepository = ref.watch(subscriptionRepositoryProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  if (currentUser != null) {
    return subscriptionRepository.getCurrentSubscription(currentUser.id);
  }
  return Stream.value(null);
});