import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _currentEmail;

  String? get currentEmail => _currentEmail;
  bool get isAuthenticated => _currentEmail != null;

  bool register(String email, String birthDate, String password) {
    // Salva o usuário no Hive. Retorna true se salvo corretamente.
    final ok = HiveService.saveUser({
      'email': email,
      'birthDate': birthDate,
      'password': password,
    });
    return ok;
  }

  bool login(String email, String password) {
    // Busca usuário no Hive e valida senha de forma direta.
    final map = HiveService.getUser(email);
    if (map == null) return false;
    if (map['password'] != password) return false;
    _currentEmail = email;
    notifyListeners();
    return true;
  }

  void logout() {
    // Remove estado de autenticação e notifica a UI
    _currentEmail = null;
    notifyListeners();
  }
}
