import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'manual_menus_test_data.dart';

class TestMenusAdder {
  static Future<void> addTestMenusToFirebase() async {
    try {
      await Firebase.initializeApp();
      final firestore = FirebaseFirestore.instance;
      
      print('🔥 Firebase: Ajout des menus de test...');
      
      final testMenus = ManualMenusTestData.getTestMenus();
      
      for (final menu in testMenus) {
        try {
          // Vérifier si le menu existe déjà
          final existingDoc = await firestore
              .collection('manual_menus')
              .where('id', isEqualTo: menu.id)
              .get();
          
          if (existingDoc.docs.isEmpty) {
            // Ajouter le menu s'il n'existe pas
            await firestore
                .collection('manual_menus')
                .doc(menu.id)
                .set(menu.toFirestore());
            
            print('✅ Menu ajouté: ${menu.title}');
          } else {
            print('⚠️ Menu déjà existant: ${menu.title}');
          }
        } catch (e) {
          print('❌ Erreur lors de l\'ajout du menu ${menu.title}: $e');
        }
      }
      
      print('🎉 Tous les menus de test ont été ajoutés avec succès !');
    } catch (e) {
      print('❌ Erreur lors de l\'ajout des menus de test: $e');
    }
  }
  
  static Future<void> clearTestMenus() async {
    try {
      await Firebase.initializeApp();
      final firestore = FirebaseFirestore.instance;
      
      print('🗑️ Firebase: Suppression des menus de test...');
      
      final testMenus = ManualMenusTestData.getTestMenus();
      
      for (final menu in testMenus) {
        try {
          await firestore
              .collection('manual_menus')
              .doc(menu.id)
              .delete();
          
          print('✅ Menu supprimé: ${menu.title}');
        } catch (e) {
          print('❌ Erreur lors de la suppression du menu ${menu.title}: $e');
        }
      }
      
      print('🎉 Tous les menus de test ont été supprimés !');
    } catch (e) {
      print('❌ Erreur lors de la suppression des menus de test: $e');
    }
  }
}
