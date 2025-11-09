import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../core/errors/exceptions.dart';

abstract class SharedPrefsService {
  Future<void> initialize();
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<bool?> getBool(String key);
  Future<void> setBool(String key, bool value);
  Future<int?> getInt(String key);
  Future<void> setInt(String key, int value);
  Future<void> remove(String key);
  Future<void> clear();
}

@LazySingleton(as: SharedPrefsService)
class SharedPrefsServiceImpl implements SharedPrefsService {
  SharedPreferences? _prefs;

  @override
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      throw CacheException('Gagal menginisialisasi SharedPreferences: $e');
    }
  }

  @override
  Future<String?> getString(String key) async {
    try {
      return _prefs?.getString(key);
    } catch (e) {
      throw CacheException('Gagal mengambil string: $e');
    }
  }

  @override
  Future<void> setString(String key, String value) async {
    try {
      await _prefs?.setString(key, value);
    } catch (e) {
      throw CacheException('Gagal menyimpan string: $e');
    }
  }

  @override
  Future<bool?> getBool(String key) async {
    try {
      return _prefs?.getBool(key);
    } catch (e) {
      throw CacheException('Gagal mengambil bool: $e');
    }
  }

  @override
  Future<void> setBool(String key, bool value) async {
    try {
      await _prefs?.setBool(key, value);
    } catch (e) {
      throw CacheException('Gagal menyimpan bool: $e');
    }
  }

  @override
  Future<int?> getInt(String key) async {
    try {
      return _prefs?.getInt(key);
    } catch (e) {
      throw CacheException('Gagal mengambil int: $e');
    }
  }

  @override
  Future<void> setInt(String key, int value) async {
    try {
      await _prefs?.setInt(key, value);
    } catch (e) {
      throw CacheException('Gagal menyimpan int: $e');
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      await _prefs?.remove(key);
    } catch (e) {
      throw CacheException('Gagal menghapus key: $e');
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _prefs?.clear();
    } catch (e) {
      throw CacheException('Gagal menghapus semua data: $e');
    }
  }
}
