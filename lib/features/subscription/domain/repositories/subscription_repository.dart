import '../models/subscription_model.dart';

abstract class SubscriptionRepository {
  Stream<SubscriptionModel?> getCurrentSubscription(String userId);
  Future<void> subscribe({
    required String userId,
    required String plan,
    required double amount,
    required String paymentMethod,
  });
  Future<void> cancelSubscription(String subscriptionId);
}