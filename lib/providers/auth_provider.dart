import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final firebase_storage.FirebaseStorage _firebaseStorage = firebase_storage.FirebaseStorage.instance;

  final bool noFirebaseMode;

  // Mock user for non-mobile platforms
  UserModel? _mockUser;
  bool _isFirebaseAvailable = true;
  Uint8List? _localPhotoBytes;

  auth.User? get firebaseUser => _firebaseAuth.currentUser;
  String? get userId => firebaseUser?.uid ?? _userModel?.uid;

  bool get isFirebaseAvailable => _isFirebaseAvailable;

  UserModel? _userModel;
  UserModel? get userModel => _userModel ?? _mockUser;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Uint8List? get localPhotoBytes => _localPhotoBytes;
  String? get photoUrl => _userModel?.photoUrl ?? _mockUser?.photoUrl;

  AuthProvider({this.noFirebaseMode = false}) {
    _initializeAuth();
  }

  void _initializeAuth() {
    if (noFirebaseMode) {
      _isFirebaseAvailable = false;
      _mockUser = UserModel(
        uid: 'mock_uid',
        name: 'Demo User',
        email: 'demo@example.com',
        phone: '08123456789',
      );
      notifyListeners();
      return;
    }

    try {
      _firebaseAuth.authStateChanges().listen((user) async {
        if (user != null) {
          await _fetchUserData(user.uid);
        } else {
          _userModel = null;
        }
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Firebase Auth initialization error: $e');
      _isFirebaseAvailable = false;
      _mockUser = UserModel(
        uid: 'mock_uid',
        name: 'Demo User',
        email: 'demo@example.com',
        phone: '08123456789',
      );
      notifyListeners();
    }
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        _userModel = UserModel.fromMap(doc.data()!, uid);
      } else {
        // fallback user data jika dokumen user tidak ditemukan
        _userModel = UserModel(
          uid: uid,
          name: 'Pengguna',
          email: 'user@example.com',
          phone: '08123456789',
          address: '',
          photoUrl: '',
        );
      }
    } catch (e) {
      debugPrint('Error fetching user: $e');
      if (!_isFirebaseAvailable) {
        _mockUser = UserModel(
          uid: uid,
          name: 'User',
          email: 'user@example.com',
          phone: '08123456789',
          address: '',
          photoUrl: '',
        );
        _userModel = _mockUser;
      }
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (noFirebaseMode || !_isFirebaseAvailable) {
        if (password.length < 6) {
          _errorMessage = 'Password minimal 6 karakter.';
          return false;
        }
        await _setMockUser(name: name, email: email, phone: phone);
        return true;
      }

      String targetHost = '10.0.2.2';
      if (kIsWeb) targetHost = 'localhost';

      final url = Uri.parse('http://$targetHost/toko_iboe_backend/register.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          // Berhasil mendaftar
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Gagal mendaftar';
          return false;
        }
      } else {
        _errorMessage = 'Terjadi kesalahan HTTP ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan koneksi: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (noFirebaseMode || !_isFirebaseAvailable) {
        if (email.trim().isEmpty || password.trim().isEmpty) {
          _errorMessage = 'Email dan password wajib diisi.';
          return false;
        }
        final displayName = email.split('@').first.trim();
        await _setMockUser(
          name: displayName.isEmpty ? 'Demo User' : displayName,
          email: email.trim(),
          phone: '08123456789',
        );
        return true;
      }

      String targetHost = '10.0.2.2';
      if (kIsWeb) targetHost = 'localhost';

      final url = Uri.parse('http://$targetHost/toko_iboe_backend/login.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          final userData = data['data'];
          
          _userModel = UserModel(
            uid: userData['id'].toString(),
            name: userData['name'] ?? '',
            email: userData['email'] ?? '',
            phone: 'User MySQL API',
            address: '',
            photoUrl: '',
          );
          
          _isFirebaseAvailable = false; // Bypass mode demo/firebase 
          
          return true;
        } else {
          _errorMessage = data['message'] ?? 'Gagal login';
          return false;
        }
      } else {
        _errorMessage = 'Terjadi kesalahan HTTP ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan koneksi: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateName(String name) async {
    if (_userModel == null && _mockUser == null) return false;
    if (!_isFirebaseAvailable || noFirebaseMode) {
      final current = _userModel ?? _mockUser;
      if (current == null) return false;
      _userModel = UserModel(
        uid: current.uid,
        name: name,
        email: current.email,
        phone: current.phone,
        address: current.address,
        photoUrl: current.photoUrl,
      );
      _mockUser = _userModel;
      notifyListeners();
      return true;
    }

    try {
      final uid = userId;
      if (uid == null || uid.isEmpty) return false;
      await _firestore.collection('users').doc(uid).update({'name': name});
      if (_userModel != null) {
        _userModel = UserModel(
          uid: _userModel!.uid,
          name: name,
          email: _userModel!.email,
          phone: _userModel!.phone,
          address: _userModel!.address,
          photoUrl: _userModel!.photoUrl,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating name: $e');
      return false;
    }
  }

  Future<bool> updatePhoto(Uint8List bytes) async {
    if (_userModel == null && _mockUser == null) return false;
    final current = _userModel ?? _mockUser;

    if (!_isFirebaseAvailable || noFirebaseMode) {
      _localPhotoBytes = bytes;
      _mockUser = UserModel(
        uid: current!.uid,
        name: current.name,
        email: current.email,
        phone: current.phone,
        address: current.address,
        photoUrl: current.photoUrl,
      );
      notifyListeners();
      return true;
    }

    try {
      final uid = userId;
      if (uid == null || uid.isEmpty) return false;
      final ref = _firebaseStorage.ref('users/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putData(bytes, firebase_storage.SettableMetadata(contentType: 'image/jpeg'));
      final url = await ref.getDownloadURL();
      await _firestore.collection('users').doc(uid).update({'photoUrl': url});
      if (_userModel != null) {
        _userModel = UserModel(
          uid: _userModel!.uid,
          name: _userModel!.name,
          email: _userModel!.email,
          phone: _userModel!.phone,
          address: _userModel!.address,
          photoUrl: url,
        );
      }
      _mockUser = _userModel;
      _localPhotoBytes = bytes;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating photo: $e');
      return false;
    }
  }

  Future<bool> deletePhoto() async {
    if (_userModel == null && _mockUser == null) return false;
    final current = _userModel ?? _mockUser;
    _localPhotoBytes = null;

    if (!_isFirebaseAvailable || noFirebaseMode) {
      _userModel = UserModel(
        uid: current!.uid,
        name: current.name,
        email: current.email,
        phone: current.phone,
        address: current.address,
        photoUrl: '',
      );
      _mockUser = _userModel;
      notifyListeners();
      return true;
    }

    try {
      final uid = userId;
      if (uid == null || uid.isEmpty) return false;

      await _firestore.collection('users').doc(uid).update({'photoUrl': ''});
      if (_userModel != null) {
        _userModel = UserModel(
          uid: _userModel!.uid,
          name: _userModel!.name,
          email: _userModel!.email,
          phone: _userModel!.phone,
          address: _userModel!.address,
          photoUrl: '',
        );
      }
      _mockUser = _userModel;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting photo: $e');
      return false;
    }
  }

  Future<void> _setMockUser({required String name, required String email, String phone = ''}) async {
    _mockUser = UserModel(
      uid: 'mock_uid_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      photoUrl: '',
    );
    _userModel = _mockUser;
    await Future.delayed(const Duration(milliseconds: 300));
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      if (_isFirebaseAvailable) {
        await _firebaseAuth.signOut();
      }
    } catch (e) {
      debugPrint('Logout error: $e');
    }
    _userModel = null;
    _mockUser = null;
    _localPhotoBytes = null;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password minimal 6 karakter.';
      case 'invalid-api-key':
        return 'Konfigurasi API Firebase tidak valid. Silakan periksa firebase_options dan apiKey.';
      case 'user-not-found':
        return 'Akun tidak ditemukan.';
      case 'wrong-password':
        return 'Password salah.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      default:
        return 'Terjadi kesalahan. Silakan coba lagi.';
    }
  }
}
