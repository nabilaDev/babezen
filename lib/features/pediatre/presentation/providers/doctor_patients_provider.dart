import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/doctor_patients_repository.dart';
import '../../domain/models/doctor_patient_model.dart';

// Provider pour le repository
final doctorPatientsRepositoryProvider = Provider<DoctorPatientsRepository>((ref) {
  return DoctorPatientsRepositoryImpl();
});

// Provider pour la liste des patients d'un médecin
final doctorPatientsProvider = StreamProvider.family<List<DoctorPatientModel>, String>((ref, doctorId) {
  final repository = ref.watch(doctorPatientsRepositoryProvider);
  return repository.getPatientsByDoctorId(doctorId);
});

// Provider pour un patient spécifique
final doctorPatientProvider = FutureProvider.family<DoctorPatientModel?, String>((ref, patientId) {
  final repository = ref.watch(doctorPatientsRepositoryProvider);
  return repository.getPatientById(patientId);
});

// Provider pour les statistiques des patients
final doctorPatientsStatsProvider = StreamProvider.family<Map<String, int>, String>((ref, doctorId) {
  return ref.watch(doctorPatientsProvider(doctorId)).when(
    data: (patients) {
      final totalPatients = patients.length;
      final patientsWithUnreadMessages = patients.where((p) => p.hasUnreadMessages).length;
      final totalUnreadMessages = patients.fold(0, (sum, p) => sum + p.unreadMessagesCount);
      final patientsWithNextAppointment = patients.where((p) => p.nextAppointment != null).length;

      return Stream.value({
        'totalPatients': totalPatients,
        'patientsWithUnreadMessages': patientsWithUnreadMessages,
        'totalUnreadMessages': totalUnreadMessages,
        'patientsWithNextAppointment': patientsWithNextAppointment,
      });
    },
    loading: () => Stream.value({
      'totalPatients': 0,
      'patientsWithUnreadMessages': 0,
      'totalUnreadMessages': 0,
      'patientsWithNextAppointment': 0,
    }),
    error: (_, __) => Stream.value({
      'totalPatients': 0,
      'patientsWithUnreadMessages': 0,
      'totalUnreadMessages': 0,
      'patientsWithNextAppointment': 0,
    }),
  );
});
