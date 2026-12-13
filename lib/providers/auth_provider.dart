import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestiona el inicio de sesion OPCIONAL y el bloqueo de la app
/// (huella o PIN). Todo se guarda localmente, sin conexion.
class AuthProvider extends ChangeNotifier {
  static const _accountsKey = 'local_accounts';
  static const _sessionKey = 'session_email';
  static const _pinKey = 'app_pin_hash';
  static const _pinSaltKey = 'app_pin_salt';

  final _secure = const FlutterSecureStorage();
  final _localAuth = LocalAuthentication();

  bool _loggedIn = false;
  bool get isLoggedIn => _loggedIn;

  bool _locked = false;
  bool get isLocked => _locked;

  bool _hasPin = false;
  bool get hasPin => _hasPin;

  bool _biometricAvailable = false;
  bool get biometricAvailable => _biometricAvailable;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _loggedIn = prefs.getString(_sessionKey) != null;
    _hasPin = (await _secure.read(key: _pinKey)) != null;
    try {
      _biometricAvailable =
          await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
    } catch (_) {
      _biometricAvailable = false;
    }
    notifyListeners();
  }

  // ----------------------------- Login ---------------------------------

  List<Map<String, String>> _accounts(SharedPreferences prefs) {
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Map<String, String>.from(e as Map))
        .toList();
  }

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt::$password')).toString();

  Future<String?> register(String email, String password) async {
    if (email.trim().isEmpty || password.length < 4) {
      return 'Datos invalidos (contrasena min. 4 caracteres)';
    }
    final prefs = await SharedPreferences.getInstance();
    final accounts = _accounts(prefs);
    if (accounts.any((a) => a['email'] == email.trim().toLowerCase())) {
      return 'La cuenta ya existe';
    }
    final salt = DateTime.now().microsecondsSinceEpoch.toString();
    accounts.add({
      'email': email.trim().toLowerCase(),
      'salt': salt,
      'hash': _hash(password, salt),
    });
    await prefs.setString(_accountsKey, jsonEncode(accounts));
    await prefs.setString(_sessionKey, email.trim().toLowerCase());
    _loggedIn = true;
    notifyListeners();
    return null;
  }

  Future<String?> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = _accounts(prefs);
    final match = accounts
        .where((a) => a['email'] == email.trim().toLowerCase())
        .toList();
    if (match.isEmpty) return 'Cuenta no encontrada';
    if (_hash(password, match.first['salt']!) != match.first['hash']) {
      return 'Contrasena incorrecta';
    }
    await prefs.setString(_sessionKey, email.trim().toLowerCase());
    _loggedIn = true;
    notifyListeners();
    return null;
  }

  /// Continuar sin cuenta (el login es opcional).
  Future<void> continueWithoutAccount() async {
    _loggedIn = false;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _loggedIn = false;
    notifyListeners();
  }

  // ------------------------------ Bloqueo ------------------------------

  Future<void> setPin(String pin) async {
    final salt = DateTime.now().microsecondsSinceEpoch.toString();
    await _secure.write(key: _pinSaltKey, value: salt);
    await _secure.write(key: _pinKey, value: _hash(pin, salt));
    _hasPin = true;
    notifyListeners();
  }

  Future<void> clearPin() async {
    await _secure.delete(key: _pinKey);
    await _secure.delete(key: _pinSaltKey);
    _hasPin = false;
    notifyListeners();
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _secure.read(key: _pinSaltKey);
    final hash = await _secure.read(key: _pinKey);
    if (salt == null || hash == null) return false;
    return _hash(pin, salt) == hash;
  }

  Future<bool> authenticateBiometric() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Desbloquea para ver tus recordatorios',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  void lock() {
    _locked = true;
    notifyListeners();
  }

  void unlock() {
    _locked = false;
    notifyListeners();
  }
}
