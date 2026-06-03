import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/models/database_models.dart';
import '../data/services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  User? _user;
  Cliente? _cliente;
  Usuario? _usuario;
  bool _isAdmin = false;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  Cliente? get cliente => _cliente;
  Usuario? get usuario => _usuario;
  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    // Listen to Firebase auth changes
    _firebaseService.userStream.listen((User? user) async {
      _user = user;
      if (user != null) {
        _isLoading = true;
        notifyListeners();
        
        try {
          // Fetch client profile
          final clientDoc = await _firebaseService.getDocument('cliente', user.uid);
          if (clientDoc.exists) {
            _cliente = Cliente.fromFirestore(clientDoc);
          } else {
            _cliente = null;
          }

          // Fetch user profile (admin/employee)
          final userDoc = await _firebaseService.getDocument('usuario', user.uid);
          if (userDoc.exists) {
            _usuario = Usuario.fromFirestore(userDoc);
            _isAdmin = _usuario?.rol == 'admin';
          } else {
            _usuario = null;
            _isAdmin = false;
          }
        } catch (e) {
          debugPrint('Error loading user profile: $e');
        } finally {
          _isLoading = false;
          notifyListeners();
        }
      } else {
        _cliente = null;
        _usuario = null;
        _isAdmin = false;
        notifyListeners();
      }
    });
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _firebaseService.signIn(email.trim(), password);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(String email, String password, String nombre) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cred = await _firebaseService.signUp(email.trim(), password);
      final user = cred.user;
      if (user != null) {
        // Create client document
        await _firebaseService.setData('cliente', user.uid, {
          'nombre': nombre,
          'email': email.trim(),
          'fecha_registro': DateTime.now(),
        });

        // Check if email contains 'admin', if so register as admin role automatically for convenience
        if (email.trim().toLowerCase().contains('admin')) {
          await _firebaseService.setData('usuario', user.uid, {
            'nombre': nombre,
            'email': email.trim(),
            'rol': 'admin',
            'activo': true,
            'created_at': DateTime.now(),
          });
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _firebaseService.signOut();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
