import 'package:flutter/material.dart';
class Validators {
  // Validation email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre email';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Veuillez entrer un email valide';
    }
    
    return null;
  }
  
  // Validation mot de passe
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre mot de passe';
    }
    
    if (value.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères';
    }
    
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Le mot de passe doit contenir au moins une majuscule';
    }
    
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Le mot de passe doit contenir au moins une minuscule';
    }
    
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Le mot de passe doit contenir au moins un chiffre';
    }
    
    return null;
  }
  
  // Validation nom
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre nom';
    }
    
    if (value.length < 2) {
      return 'Le nom doit contenir au moins 2 caractères';
    }
    
    if (value.length > 50) {
      return 'Le nom ne peut pas dépasser 50 caractères';
    }
    
    if (!RegExp(r'^[a-zA-ZÀ-ÿ\s]+$').hasMatch(value)) {
      return 'Le nom ne peut contenir que des lettres et des espaces';
    }
    
    return null;
  }
  
  // Validation âge bébé
  static String? validateBabyAge(DateTime? birthDate) {
    if (birthDate == null) {
      return 'Veuillez sélectionner une date de naissance';
    }
    
    final now = DateTime.now();
    final age = now.difference(birthDate);
    final ageInMonths = (age.inDays / 30.44).floor().toInt();
    
    if (ageInMonths < 6) {
      return 'L\'âge minimum est de 6 mois';
    }
    
    if (ageInMonths > 36) {
      return 'L\'âge maximum est de 36 mois';
    }
    
    return null;
  }
  
  // Validation poids bébé
  static String? validateBabyWeight(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer le poids du bébé';
    }
    
    final weight = double.tryParse(value);
    if (weight == null) {
      return 'Veuillez entrer un poids valide';
    }
    
    if (weight < 3.0) {
      return 'Le poids minimum est de 3 kg';
    }
    
    if (weight > 25.0) {
      return 'Le poids maximum est de 25 kg';
    }
    
    return null;
  }
  
  // Validation message
  static String? validateMessage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer un message';
    }
    
    if (value.length > 1000) {
      return 'Le message ne peut pas dépasser 1000 caractères';
    }
    
    return null;
  }
  
  // Validation numéro de téléphone
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre numéro de téléphone';
    }
    
    final phoneRegex = RegExp(r'^[0-9+\-\s()]+$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Veuillez entrer un numéro de téléphone valide';
    }
    
    final cleanNumber = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanNumber.length < 8) {
      return 'Le numéro de téléphone doit contenir au moins 8 chiffres';
    }
    
    return null;
  }
  
  // Validation code postal
  static String? validatePostalCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre code postal';
    }
    
    if (!RegExp(r'^[0-9]{4}$').hasMatch(value)) {
      return 'Le code postal doit contenir 4 chiffres';
    }
    
    return null;
  }
  
  // Validation URL
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL optionnelle
    }
    
    final urlRegex = RegExp(r'^https?:\/\/[\w\-]+(\.[\w\-]+)+([\w\-\.,@?^=%&:/~\+#]*[\w\-\@?^=%&/~\+#])?$');
    if (!urlRegex.hasMatch(value)) {
      return 'Veuillez entrer une URL valide';
    }
    
    return null;
  }
  
  // Validation date
  static String? validateDate(DateTime? date) {
    if (date == null) {
      return 'Veuillez sélectionner une date';
    }
    
    final now = DateTime.now();
    if (date.isAfter(now)) {
      return 'La date ne peut pas être dans le futur';
    }
    
    return null;
  }
  
  // Validation heure
  static String? validateTime(TimeOfDay? time) {
    if (time == null) {
      return 'Veuillez sélectionner une heure';
    }
    
    return null;
  }
}