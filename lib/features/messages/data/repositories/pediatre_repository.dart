import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../auth/domain/models/user_model.dart';

abstract class PediatreRepository {
  Stream<List<UserModel>> getPediatres();
  Future<UserModel?> getPediatreById(String id);
  Future<List<UserModel>> searchPediatres(String query);
}

class PediatreRepositoryImpl implements PediatreRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<UserModel>> getPediatres() {
    try {
      return _firestore
          .collection('users')
          .where('role', isEqualTo: 'pediatre')
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return UserModel.fromFirestore(data);
            })
            .toList();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error getting pediatres: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Future<UserModel?> getPediatreById(String id) async {
    try {
      final doc = await _firestore.collection('users').doc(id).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return UserModel.fromFirestore(data);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting pediatre by ID: $e');
      }
      rethrow;
    }
  }

  @override
  Future<List<UserModel>> searchPediatres(String query) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'pediatre')
          .get();
      
      final pediatres = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return UserModel.fromFirestore(data);
          })
          .toList();
      
      // Filtrage côté client pour éviter les index complexes
      return pediatres.where((pediatre) {
        return pediatre.name.toLowerCase().contains(query.toLowerCase()) ||
               pediatre.email.toLowerCase().contains(query.toLowerCase());
      }).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error searching pediatres: $e');
      }
      return [];
    }
  }
}
