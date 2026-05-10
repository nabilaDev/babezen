import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/doctor_patient_model.dart';

abstract class DoctorPatientsRepository {
  Stream<List<DoctorPatientModel>> getPatientsByDoctorId(String doctorId);
  Future<void> acceptPatient(String doctorId, String babyId, String parentId);
  Future<void> rejectPatient(String doctorId, String babyId, String parentId);
  Future<void> updatePatientNotes(String patientId, String notes);
  Future<void> updateUnreadMessages(String patientId, bool hasUnread, int count);
  Future<DoctorPatientModel?> getPatientById(String patientId);
}

class DoctorPatientsRepositoryImpl implements DoctorPatientsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<DoctorPatientModel>> getPatientsByDoctorId(String doctorId) {
    try {
      // Lire depuis la collection 'attributions' au lieu de 'doctor_patients'
      return _firestore
          .collection('attributions')
          .where('pediatreId', isEqualTo: doctorId)
          .where('status', isEqualTo: 'accepted')
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          
          // Mapper les données des attributions vers DoctorPatientModel
          return DoctorPatientModel.fromFirestore({
            'id': doc.id,
            'babyId': '',  // Non disponible dans attributions pour l'instant
            'babyName': data['mamanName'] ?? 'Patient',  // Utiliser le nom de la maman comme nom du patient
            'babyAgeInMonths': 0,  // Non disponible, peut être ajouté plus tard
            'babyWeight': 0.0,  // Non disponible, peut être ajouté plus tard
            'parentId': data['mamanId'] ?? '',
            'parentName': data['mamanName'] ?? '',
            'parentEmail': data['mamanEmail'] ?? '',
            'parentPhone': '',  // Non disponible dans attributions
            'lastAppointment': data['updatedAt'] ?? data['createdAt'] ?? Timestamp.now(),  // Garder en Timestamp
            'nextAppointment': null,  // Non disponible, peut être ajouté plus tard
            'hasUnreadMessages': false,  // Non disponible, peut être implémenté plus tard
            'unreadMessagesCount': 0,  // Non disponible, peut être implémenté plus tard
            'status': data['status'] ?? 'accepted',
            'acceptedAt': data['acceptedAt'] ?? data['createdAt'] ?? Timestamp.now(),  // Garder en Timestamp
            'notes': data['message'] ?? '',  // Utiliser le message comme notes
            'allergies': [],  // Non disponible, peut être ajouté plus tard
            'medicalHistory': [],  // Non disponible, peut être ajouté plus tard
          });
        }).toList();
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error getting patients from attributions: $e');
      }
      return Stream.value([]);
    }
  }

  @override
  Future<void> acceptPatient(String doctorId, String babyId, String parentId) async {
    try {
      // Récupérer les informations du bébé et du parent
      final babyDoc = await _firestore.collection('babies').doc(babyId).get();
      final parentDoc = await _firestore.collection('users').doc(parentId).get();
      
      if (!babyDoc.exists || !parentDoc.exists) {
        throw Exception('Baby or parent not found');
      }

      final babyData = babyDoc.data()!;
      final parentData = parentDoc.data()!;

      // Créer l'entrée dans doctor_patients
      await _firestore.collection('doctor_patients').add({
        'doctorId': doctorId,
        'babyId': babyId,
        'babyName': babyData['name'] ?? '',
        'babyAgeInMonths': babyData['ageInMonths'] ?? 0,
        'babyWeight': babyData['weight'] ?? 0.0,
        'parentId': parentId,
        'parentName': parentData['name'] ?? '',
        'parentEmail': parentData['email'] ?? '',
        'parentPhone': parentData['phone'] ?? '',
        'lastAppointment': Timestamp.fromDate(DateTime.now()),
        'nextAppointment': null,
        'hasUnreadMessages': false,
        'unreadMessagesCount': 0,
        'status': 'accepted',
        'acceptedAt': Timestamp.fromDate(DateTime.now()),
        'notes': '',
        'allergies': babyData['allergies'] ?? [],
        'medicalHistory': babyData['medicalHistory'] ?? [],
      });

      // Mettre à jour le statut dans la collection des demandes
      final requestQuery = await _firestore
          .collection('pediatre_requests')
          .where('doctorId', isEqualTo: doctorId)
          .where('babyId', isEqualTo: babyId)
          .where('status', isEqualTo: 'pending')
          .get();

      for (final doc in requestQuery.docs) {
        await doc.reference.update({
          'status': 'accepted',
          'acceptedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error accepting patient: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> rejectPatient(String doctorId, String babyId, String parentId) async {
    try {
      // Mettre à jour le statut dans la collection des demandes
      final requestQuery = await _firestore
          .collection('pediatre_requests')
          .where('doctorId', isEqualTo: doctorId)
          .where('babyId', isEqualTo: babyId)
          .where('status', isEqualTo: 'pending')
          .get();

      for (final doc in requestQuery.docs) {
        await doc.reference.update({
          'status': 'rejected',
          'rejectedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error rejecting patient: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> updatePatientNotes(String patientId, String notes) async {
    try {
      await _firestore.collection('doctor_patients').doc(patientId).update({
        'notes': notes,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error updating patient notes: $e');
      }
      rethrow;
    }
  }

  @override
  Future<void> updateUnreadMessages(String patientId, bool hasUnread, int count) async {
    try {
      await _firestore.collection('doctor_patients').doc(patientId).update({
        'hasUnreadMessages': hasUnread,
        'unreadMessagesCount': count,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error updating unread messages: $e');
      }
      rethrow;
    }
  }

  @override
  Future<DoctorPatientModel?> getPatientById(String patientId) async {
    try {
      final doc = await _firestore.collection('doctor_patients').doc(patientId).get();
      if (doc.exists) {
        return DoctorPatientModel.fromFirestore({
          'id': doc.id,
          ...doc.data()!,
        });
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting patient by ID: $e');
      }
      return null;
    }
  }
}
