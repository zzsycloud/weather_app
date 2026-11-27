import 'package:flutter/material.dart';

/// ================================================================
/// 天气数据模型（完全由 Open-Meteo 接口驱动）
/// ================================================================

class CityWeather {
  final String city;          // 城市名（展示用）
  final String country;       // 国家
  final double lat;           // 纬度
  final double lng;           // 经度
  final int temperature;      // 当前温度（℃）
  final int weatherCode;      // WMO 天气代码
  final String description;   // 中文描述
  final IconData icon;        // Material Icons
  final int high;             // 今日最高温
  final int low;              // 今日最低温
  final int humidity;         // 湿度 %
  final double windSpeed;     // 风速 km/h
  final int aqi;              // AQI 指数
  final String airLevel;      // 空气质量等级
  final String pm25;          // PM2.5
  final String pm10;          // PM10
  final String ozone;         // O3
  final String no2;           // NO2

  const CityWeather({
    required this.city,
    required this.country,
    required this.lat,
    required this.lng,
    required this.temperature,
    required this.weatherCode,
    required this.description,
    required this.icon,
    required this.high,
    required this.low,
    required this.humidity,
    required this.windSpeed,
    required this.aqi,
    required this.airLevel,
    required this.pm25,
    required this.pm10,
    required this.ozone,
    required this.no2,
  });
}

/// 24 小时预报项
class HourlyForecast {
  final String label;
  final int temp;
  final IconData icon;

  const HourlyForecast({
    required this.label,
    required this.temp,
    required this.icon,
  });
}

/// 7 天预报项
class DailyForecast {
  final String day;
  final String date;
  final String desc;
  final IconData icon;
  final int high;
  final int low;

  const DailyForecast({
    required this.day,
    required this.date,
    required this.desc,
    required this.icon,
    required this.high,
    required this.low,
  });
}

/// ================================================================
/// Open-Meteo → 本地模型 解析函数
/// ================================================================

/// 从 Open-Meteo 天气接口响应 + 空气质量响应 构造 CityWeather
CityWeather buildCityWeather({
  required String city,
  required String country,
  required double lat,
  required double lng,
  required Map<String, dynamic> weatherData,
  required Map<String, dynamic> airData,
}) {
  final current = weatherData['current'] as Map<String, dynamic>;
  final daily = weatherData['daily'] as Map<String, dynamic>;

  final temp = (current['temperature_2m'] as num).round();
  final code = (current['weather_code'] as num).toInt();

  final dailyTemps = (daily['temperature_2m_max'] as List<dynamic>).cast<num>();
  final dailyLows = (daily['temperature_2m_min'] as List<dynamic>).cast<num>();

  final aqi = (airData['current'] as Map<String, dynamic>?)?['european_aqi'] ?? 0;
  final pm25 = (airData['current'] as Map<String, dynamic>?)?['pm2_5'] ?? '-';
  final pm10 = (airData['current'] as Map<String, dynamic>?)?['pm10'] ?? '-';
  final ozone = (airData['current'] as Map<String, dynamic>?)?['ozone'] ?? '-';
  final no2 = (airData['current'] as Map<String, dynamic>?)?['nitrogen_dioxide'] ?? '-';

  final desc = weatherCodeToDesc(code);
  final icon = weatherCodeToIcon(code);

  return CityWeather(
    city: city,
    country: country,
    lat: lat,
    lng: lng,
    temperature: temp,
    weatherCode: code,
    description: desc,
    icon: icon,
    high: dailyTemps.isNotEmpty ? dailyTemps.first.round() : temp,
    low: dailyLows.isNotEmpty ? dailyLows.first.round() : temp,
    humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
    windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
    aqi: aqi,
    airLevel: aqiToLevel(aqi),
    pm25: '$pm25',
    pm10: '$pm10',
    ozone: '$ozone',
    no2: '$no2',
  );
}

/// 解析 24 小时预报
List<HourlyForecast> parseHourlyForecast(Map<String, dynamic> weatherData) {
  final hourly = weatherData['hourly'] as Map<String, dynamic>;
  final times = (hourly['time'] as List<dynamic>).cast<String>();
  final temps = (hourly['temperature_2m'] as List<dynamic>).cast<num>();
  final codes = (hourly['weather_code'] as List<dynamic>).cast<num>();

  final now = DateTime.now();
  // 找到第一个 >= 当前小时的索引
  int startIndex = times.indexWhere((t) {
    final dt = DateTime.tryParse(t);
    if (dt == null) return false;
    return dt.hour >= now.hour;
  });
  if (startIndex < 0) startIndex = 0;

  final result = <HourlyForecast>[];
  for (int i = startIndex; i < (startIndex + 24).clamp(0, times.length); i++) {
    final dt = DateTime.tryParse(times[i]);
    String label;
    if (i == startIndex) {
      label = '现在';
    } else if (dt != null) {
      label = '${dt.hour}时';
    } else {
      label = '';
    }
    result.add(HourlyForecast(
      label: label,
      temp: temps[i].round(),
      icon: weatherCodeToIcon(codes[i].toInt()),
    ));
  }
  return result;
}

/// 解析 7 天预报
List<DailyForecast> parseDailyForecast(Map<String, dynamic> weatherData) {
  final daily = weatherData['daily'] as Map<String, dynamic>;
  final times = (daily['time'] as List<dynamic>).cast<String>();
  final highs = (daily['temperature_2m_max'] as List<dynamic>).cast<num>();
  final lows = (daily['temperature_2m_min'] as List<dynamic>).cast<num>();
  final codes = (daily['weather_code'] as List<dynamic>).cast<num>();

  const weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  final now = DateTime.now();

  return List.generate(times.length, (i) {
    final date = DateTime.tryParse(times[i]) ?? now.add(Duration(days: i));
    String dayLabel;
    if (i == 0) {
      dayLabel = '今天';
    } else if (i == 1) {
      dayLabel = '明天';
    } else {
      dayLabel = weekdays[date.weekday - 1];
    }
    return DailyForecast(
      day: dayLabel,
      date: '${date.month}/${date.day}',
      desc: weatherCodeToDesc(codes[i].toInt()),
      icon: weatherCodeToIcon(codes[i].toInt()),
      high: highs[i].round(),
      low: lows[i].round(),
    );
  });
}

/// ================================================================
/// WMO Weather Code → 中文描述 + Material Icon 映射
/// https://open-meteo.com/en/docs
/// ================================================================
String weatherCodeToDesc(int code) {
  switch (code) {
    case 0: return '晴';
    case 1: return '大部晴朗';
    case 2: return '多云';
    case 3: return '阴';
    case 45: case 48: return '有雾';
    case 51: return '小毛毛雨';
    case 53: return '毛毛雨';
    case 55: return '大毛毛雨';
    case 56: return '冻毛毛雨';
    case 57: return '强冻毛毛雨';
    case 61: return '小雨';
    case 63: return '中雨';
    case 65: return '大雨';
    case 66: return '冻雨';
    case 67: return '强冻雨';
    case 71: return '小雪';
    case 73: return '中雪';
    case 75: return '大雪';
    case 77: return '雪粒';
    case 80: return '阵雨';
    case 81: return '中阵雨';
    case 82: return '大阵雨';
    case 85: return '阵雪';
    case 86: return '大阵雪';
    case 95: return '雷暴';
    case 96: return '雷暴伴冰雹';
    case 99: return '强雷暴伴冰雹';
    default: return '未知';
  }
}

IconData weatherCodeToIcon(int code) {
  switch (code) {
    case 0: return Icons.wb_sunny;
    case 1: return Icons.wb_cloudy;
    case 2: return Icons.cloud_queue;
    case 3: return Icons.cloud;
    case 45: case 48: return Icons.cloud;
    case 51: case 53: case 55: case 56: case 57: return Icons.grain;
    case 61: case 63: case 65: case 66: case 67: return Icons.water_drop;
    case 71: case 73: case 75: case 77: return Icons.ac_unit;
    case 80: case 81: case 82: return Icons.shower;
    case 85: case 86: return Icons.ac_unit;
    case 95: case 96: case 99: return Icons.flash_on;
    default: return Icons.help_outline;
  }
}

String aqiToLevel(int aqi) {
  if (aqi <= 50) return '优';
  if (aqi <= 100) return '良';
  if (aqi <= 150) return '轻度污染';
  if (aqi <= 200) return '中度污染';
  if (aqi <= 300) return '重度污染';
  return '严重污染';
}
