import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:orbit_investment_tracker/core/error/exceptions.dart';
import 'package:orbit_investment_tracker/core/security/secure_storage_service.dart';
import 'package:orbit_investment_tracker/core/utils/app_logger.dart';

class EncryptedCacheService {
  EncryptedCacheService(this._secureStorage);

  final SecureStorageService _secureStorage;
  static const String _boxName = 'orbit_encrypted_financial_cache';

  Box<String>? _box;

  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    try {
      await Hive.initFlutter();
      final key = await _secureStorage.getOrCreateHiveEncryptionKey();
      _box = await Hive.openBox<String>(
        _boxName,
        encryptionCipher: HiveAesCipher(key),
      );
      AppLogger.info('EncryptedCache', 'Encrypted cache box opened');
    } catch (_) {
      AppLogger.warn(
        'EncryptedCache',
        'Failed to open encrypted cache; continuing without persistent box',
      );
      throw const CacheException('Could not initialize encrypted cache');
    }
  }

  Future<void> writeJson(String key, Map<String, dynamic> json) async {
    try {
      if (_box == null || !_box!.isOpen) return;
      final payload = jsonEncode({
        'cachedAt': DateTime.now().toIso8601String(),
        'data': json,
      });
      await _box!.put(key, payload);
    } catch (_) {
      throw const CacheException('Failed to write encrypted cache entry');
    }
  }

  Future<Map<String, dynamic>?> readJson(String key) async {
    try {
      if (_box == null || !_box!.isOpen) return null;
      final raw = _box!.get(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> &&
          decoded['data'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(
          decoded['data'] as Map<String, dynamic>,
        );
      }
      return null;
    } catch (_) {
      throw const CacheException('Failed to read encrypted cache entry');
    }
  }

  Future<DateTime?> readCachedTimestamp(String key) async {
    try {
      if (_box == null || !_box!.isOpen) return null;
      final raw = _box!.get(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && decoded['cachedAt'] is String) {
        return DateTime.tryParse(decoded['cachedAt'] as String);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    try {
      if (_box != null && _box!.isOpen) {
        await _box!.clear();
      }
    } catch (_) {
      throw const CacheException('Failed to clear encrypted cache');
    }
  }
}
