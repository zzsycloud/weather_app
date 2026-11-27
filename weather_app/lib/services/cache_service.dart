import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// 本地缓存服务
/// 缓存 2 类数据：
///   1. 已添加的城市列表（持久化）
///   2. 天气数据（带过期时间）
class CacheService {
  CacheService._();
  static final CacheService instance = CacheService._();

  static const String _keyCities = 'saved_cities';
  static const String _keyWeatherPrefix = 'weather_cache_';

  /// 天气缓存过期时间：10 分钟
  static const _cacheExpireMs = 10 * 60 * 1000;

  // ================================================================
  // 城市列表持久化
  // ================================================================
  Future<List<String>> getSavedCities() async {
    final prefs = await SharedPreferences.getInstance();
    // 默认 5 个城市（第一次启动没有数据时用）
    return prefs.getStringList(_keyCities) ?? ['北京', '上海', '广州', '深圳', '成都'];
  }

  Future<void> saveCities(List<String> cities) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyCities, cities);
  }

  Future<void> addCity(String city) async {
    final list = await getSavedCities();
    if (!list.contains(city)) {
      list.add(city);
      await saveCities(list);
    }
  }

  Future<void> removeCity(String city) async {
    final list = await getSavedCities();
    list.remove(city);
    await saveCities(list);
  }

  // ================================================================
  // 天气数据缓存（带过期时间）
  // ================================================================
  Future<void> cacheWeather(String city, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final cache = {
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    };
    await prefs.setString('$_keyWeatherPrefix$city', jsonEncode(cache));
  }

  Future<Map<String, dynamic>?> getCachedWeather(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyWeatherPrefix$city');
    if (raw == null) return null;

    try {
      final cache = jsonDecode(raw) as Map<String, dynamic>;
      final timestamp = cache['timestamp'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;

      // 缓存未过期
      if (now - timestamp < _cacheExpireMs) {
        return cache['data'] as Map<String, dynamic>;
      }
      return null; // 过期了
    } catch (_) {
      return null;
    }
  }

  /// 清除所有缓存（用户点击"清除所有缓存"触发）
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// 计算缓存总大小（粗略）
  Future<double> getCacheSizeMB() async {
    final prefs = await SharedPreferences.getInstance();
    int totalBytes = 0;
    for (final key in prefs.getKeys()) {
      final raw = prefs.get(key);
      if (raw is String) totalBytes += raw.length;
    }
    return totalBytes / (1024 * 1024);
  }
}
