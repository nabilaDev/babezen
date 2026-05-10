// import 'package:cloud_firestore/cloud_firestore.dart';

enum SubscriptionPlan { monthly, yearly }

class SubscriptionModel {
  final String id;
  final String userId;
  final SubscriptionPlan plan;
  final double amount;
  final String? pediatreId;
  final double commission;
  final DateTime startDate;
  final DateTime endDate;
  final String? paymentMethod;
  final bool isActive;
  final DateTime createdAt;
  
  const SubscriptionModel({
    required this.id,
    required this.userId,
    required this.plan,
    required this.amount,
    this.pediatreId,
    required this.commission,
    required this.startDate,
    required this.endDate,
    this.paymentMethod,
    required this.isActive,
    required this.createdAt,
  });
  
  factory SubscriptionModel.fromFirestore(Map<String, dynamic> data) {
    return SubscriptionModel(
      id: data['id'] ?? '',
      userId: data['userId'] ?? '',
      plan: SubscriptionPlan.values.firstWhere(
        (e) => e.toString().split('.').last == data['plan'],
        orElse: () => SubscriptionPlan.monthly,
      ),
      amount: (data['amount'] ?? 0.0).toDouble(),
      pediatreId: data['pediatreId'],
      commission: (data['commission'] ?? 0.0).toDouble(),
      startDate: DateTime.parse(data['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(data['endDate'] ?? DateTime.now().toIso8601String()),
      paymentMethod: data['paymentMethod'],
      isActive: data['isActive'] ?? false,
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
  
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'plan': plan.toString().split('.').last,
      'amount': amount,
      'pediatreId': pediatreId,
      'commission': commission,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'paymentMethod': paymentMethod,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }
  
  // Vérifier si l'abonnement est valide
  bool get isValid {
    final now = DateTime.now();
    return isActive && now.isBefore(endDate);
  }
  
  // Calculer les jours restants
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }
  
  // Obtenir le prix formaté
  String get formattedPrice {
    return '${amount.toStringAsFixed(0)} TND';
  }
  
  // Obtenir la durée de l'abonnement
  String get durationText {
    return plan == SubscriptionPlan.monthly ? 'Mensuel' : 'Annuel';
  }
}