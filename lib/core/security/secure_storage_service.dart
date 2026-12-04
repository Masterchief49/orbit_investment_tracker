import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:orbit_investment_tracker/core/utils/app_logger.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _authTokenKey = 'orbit_auth_token';
  static const String _investorIdKey = 'orbit_investor_id';
  static const String _investorNameKey = 'orbit_investor_name';
  static const String _tokenExpiryKey = 'orbit_token_expiry';
  static const String _hiveKeyStorageKey = 'orbit_hive_aes_key';

  Future<void> saveSession({
    required String token,
    required String investorId,
    required String investorName,
    required DateTime expiresAt,
  }) async {
    await _storage.write(key: _authTokenKey, value: token);
    await _storage.write(key: _investorIdKey, value: investorId);
    await _storage.write(key: _investorNameKey, value: investorName);
    await _storage.write(
      key: _tokenExpiryKey,
      value: expiresAt.toIso8601String(),
    );
    AppLogger.info('SecureStorage', 'Session stored securely');
  }

  Future<String?> readToken() => _storage.read(key: _authTokenKey);

  Future<String?> readInvestorId() => _storage.read(key: _investorIdKey);

  Future<String?> readInvestorName() => _storage.read(key: _investorNameKey);

  Future<DateTime?> readTokenExpiry() async {
    final raw = await _storage.read(key: _tokenExpiryKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<bool> hasValidSession() async {
    final token = await readToken();
    if (token == null || token.isEmpty) return false;
    final expiry = await readTokenExpiry();
    if (expiry == null) return false;
    return DateTime.now().isBefore(expiry);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _authTokenKey);
    await _storage.delete(key: _investorIdKey);
    await _storage.delete(key: _investorNameKey);
    await _storage.delete(key: _tokenExpiryKey);
    AppLogger.info('SecureStorage', 'Session cleared');
  }

  Future<Uint8List> getOrCreateHiveEncryptionKey() async {
    final existing = await _storage.read(key: _hiveKeyStorageKey);
    if (existing != null && existing.isNotEmpty) {
      return base64Url.decode(existing);
    }
    final generated = Hive.generateSecureKey();
    await _storage.write(
      key: _hiveKeyStorageKey,
      value: base64UrlEncode(generated),
    );
    AppLogger.info('SecureStorage', 'Generated new AES-256 cache key');
    return Uint8List.fromList(generated);
  }
}
