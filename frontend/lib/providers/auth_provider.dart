import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _api;
  final StorageService _storage;

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._api, this._storage);

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  Future<void> tryAutoLogin() async {
    final info = await _storage.getUserInfo();
    if (info != null && info['role'] != null) {
      _user = UserModel(
        id: info['id'] ?? 0,
        name: info['name'] ?? '',
        email: info['email'] ?? '',
        role: info['role'] ?? 'tenant',
      );
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _api.login({'email': email, 'password': password});
      final data = response.data;
      final token = data['access_token'];
      final userData = data['user'];

      await _storage.saveToken(token);
      await _storage.saveUserInfo(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        role: userData['role'],
      );

      _user = UserModel.fromJson(userData);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _api.register({
        'name': name,
        'email': email,
        'password': password,
        'role': 'tenant',
      });
      final data = response.data;
      final token = data['access_token'];
      final userData = data['user'];

      await _storage.saveToken(token);
      await _storage.saveUserInfo(
        id: userData['id'],
        name: userData['name'],
        email: userData['email'],
        role: userData['role'],
      );

      _user = UserModel.fromJson(userData);
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _isLoading = false;
      _error = _extractError(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}
    await _storage.clearAll();
    _user = null;
    notifyListeners();
  }

  String _extractError(DioException e) {
    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map) {
        if (data['message'] != null) return data['message'];
        if (data['errors'] != null) {
          final errors = data['errors'] as Map;
          return errors.values.first[0];
        }
      }
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}

