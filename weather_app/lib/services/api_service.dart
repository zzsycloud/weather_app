import 'package:http/http.dart' as http;
import 'dart:convert';

/// Open-Meteo API 服务层
/// 文档：https://open-meteo.com/en/docs
/// 完全免费，无需 API Key，支持 CORS
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  final http.Client _client = http.Client();

  // ================================================================
  // 1. 地理编码：城市名 → 经纬度
  // GET https://geocoding-api.open-meteo.com/v1/search
  // ================================================================
  Future<List<Map<String, dynamic>>> searchCity(String keyword) async {
    final uri = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeQueryComponent(keyword)}&count=5&language=zh&format=json',
    );
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return (data['results'] as List<dynamic>? ?? [])
            .cast<Map<String, dynamic>>();
      }
      throw Exception('地理编码请求失败: ${response.statusCode}');
    } catch (e) {
      throw Exception('网络异常: $e');
    }
  }

  // ================================================================
  // 2. 天气数据：经纬度 → 当前 + 24h + 7天
  // GET https://api.open-meteo.com/v1/forecast
  // ================================================================
  Future<Map<String, dynamic>> fetchWeather({
    required double lat,
    required double lng,
  }) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$lat&longitude=$lng'
      '&current=temperature_2m,weather_code,relative_humidity_2m,wind_speed_10m'
      '&hourly=temperature_2m,weather_code'
      '&daily=temperature_2m_max,temperature_2m_min,weather_code'
      '&timezone=auto',
    );
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      throw Exception('天气请求失败: ${response.statusCode}');
    } catch (e) {
      throw Exception('网络异常: $e');
    }
  }

  // ================================================================
  // 3. 空气质量
  // GET https://air-quality-api.open-meteo.com/v1/air-quality
  // ================================================================
  Future<Map<String, dynamic>> fetchAirQuality({
    required double lat,
    required double lng,
  }) async {
    final uri = Uri.parse(
      'https://air-quality-api.open-meteo.com/v1/air-quality'
      '?latitude=$lat&longitude=$lng'
      '&current=european_aqi,pm2_5,pm10,ozone,nitrogen_dioxide',
    );
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      throw Exception('空气质量请求失败: ${response.statusCode}');
    } catch (e) {
      throw Exception('网络异常: $e');
    }
  }

  void close() => _client.close();
}
