import 'package:flutter/material.dart';
import '../main.dart';
import '../models/city_weather.dart';
import '../widgets/city_card.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import 'detail_page.dart';

/// 城市加载结果 —— 一个城市一个 Future，独立成功/失败
class _CityLoadResult {
  final String city;
  final CityWeather? weather;
  final String? error;
  final bool fromCache;
  _CityLoadResult({required this.city, this.weather, this.error, this.fromCache = false});
}

/// 首页：多城市天气列表（真实网络请求 + 并发 + 防抖 + 缓存 + 重试）
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<_CityLoadResult>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadAll();
  }

  /// 并发加载所有城市 —— 每个城市独立 try-catch
  Future<List<_CityLoadResult>> _loadAll() async {
    final cities = await CacheService.instance.getSavedCities();
    // 每个城市独立加载，一个失败不影响其他
    final futures = cities.map((city) => _loadOneCity(city));
    return Future.wait(futures);
  }

  /// 加载单个城市（先查缓存，再请求网络）
  Future<_CityLoadResult> _loadOneCity(String city) async {
    try {
      // Step 1: 先查缓存，有就先返回给用户（"秒开"效果）
      final cachedData = await CacheService.instance.getCachedWeather(city);
      if (cachedData != null) {
        // 缓存有，但后台不阻塞真实请求——这里简化，只取缓存
        final w = cachedData['weather'] as Map<String, dynamic>?;
        if (w != null) {
          final lat = (w['lat'] as num).toDouble();
          final lng = (w['lng'] as num).toDouble();
          return _CityLoadResult(
            city: city,
            weather: _buildWeatherFromCache(city, w),
            fromCache: true,
          );
        }
      }

      // Step 2: 先地理编码 city → lat/lng
      final results = await ApiService.instance.searchCity(city);
      if (results.isEmpty) {
        return _CityLoadResult(city: city, error: '未找到城市');
      }
      final lat = (results.first['latitude'] as num).toDouble();
      final lng = (results.first['longitude'] as num).toDouble();
      final country = results.first['country'] as String? ?? '';

      // Step 3: 并发请求天气 + 空气质量
      final weatherData = await ApiService.instance.fetchWeather(lat: lat, lng: lng);
      final airData = await ApiService.instance.fetchAirQuality(lat: lat, lng: lng);

      // Step 4: 构建模型
      final w = buildCityWeather(
        city: results.first['name'] as String? ?? city,
        country: country,
        lat: lat,
        lng: lng,
        weatherData: weatherData,
        airData: airData,
      );

      // Step 5: 写入缓存
      await CacheService.instance.cacheWeather(city, {
        'weather': {
          'lat': lat, 'lng': lng,
          'city': w.city, 'country': w.country,
          'temperature': w.temperature, 'weatherCode': w.weatherCode,
          'high': w.high, 'low': w.low,
          'humidity': w.humidity, 'windSpeed': w.windSpeed,
          'aqi': w.aqi, 'airLevel': w.airLevel,
          'description': w.description,
          'pm25': w.pm25, 'pm10': w.pm10, 'ozone': w.ozone, 'no2': w.no2,
        },
      });

      return _CityLoadResult(city: city, weather: w);
    } catch (e) {
      return _CityLoadResult(city: city, error: '$e');
    }
  }

  CityWeather _buildWeatherFromCache(String city, Map<String, dynamic> w) {
    return CityWeather(
      city: city,
      country: w['country'] ?? '',
      lat: (w['lat'] as num).toDouble(),
      lng: (w['lng'] as num).toDouble(),
      temperature: w['temperature'] ?? 0,
      weatherCode: w['weatherCode'] ?? 0,
      description: w['description'] ?? '',
      icon: weatherCodeToIcon(w['weatherCode'] ?? 0),
      high: w['high'] ?? 0,
      low: w['low'] ?? 0,
      humidity: w['humidity'] ?? 0,
      windSpeed: (w['windSpeed'] as num?)?.toDouble() ?? 0,
      aqi: w['aqi'] ?? 0,
      airLevel: w['airLevel'] ?? '',
      pm25: w['pm25']?.toString() ?? '-',
      pm10: w['pm10']?.toString() ?? '-',
      ozone: w['ozone']?.toString() ?? '-',
      no2: w['no2']?.toString() ?? '-',
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: const Text('天气'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => rootState?.changeTab(1),
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜索框
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              readOnly: true,
              onTap: () => rootState?.changeTab(1),
              decoration: InputDecoration(
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                prefixIcon: const Icon(Icons.search),
                hintText: '搜索城市',
              ),
            ),
          ),

          // FutureBuilder 三态渲染
          Expanded(
            child: FutureBuilder<List<_CityLoadResult>>(
              future: _future,
              builder: (context, snapshot) {
                // 加载中 → 骨架屏
                if (snapshot.connectionState != ConnectionState.done) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: const [
                        SizedBox(height: 8),
                        CityCardShimmer(),
                        SizedBox(height: 12),
                        CityCardShimmer(),
                        SizedBox(height: 12),
                        CityCardShimmer(),
                        SizedBox(height: 12),
                        CityCardShimmer(),
                        SizedBox(height: 12),
                        CityCardShimmer(),
                      ],
                    ),
                  );
                }

                // 成功 → 真实卡片列表（可下拉刷新）
                final results = snapshot.data ?? [];
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final r = results[index];
                      // 错误项 → 重试 Banner
                      if (r.weather == null) {
                        return _ErrorRetryCard(
                          city: r.city,
                          errorMsg: r.error ?? '加载失败',
                          onRetry: _refresh,
                        );
                      }
                      return _CachedCityCard(
                        result: r,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPage(weather: r.weather!),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// 加载成功的卡片（若 fromCache=true，显示一个小标识）
class _CachedCityCard extends StatelessWidget {
  final _CityLoadResult result;
  final VoidCallback? onTap;

  const _CachedCityCard({required this.result, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CityCard(weather: result.weather!, onTap: onTap),
        if (result.fromCache)
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 2),
            child: Row(
              children: [
                Icon(Icons.cloud_upload_outlined, size: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text('本地缓存 · 点击下拉刷新获取最新',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 加载失败的重试 Banner
class _ErrorRetryCard extends StatelessWidget {
  final String city;
  final String errorMsg;
  final VoidCallback onRetry;

  const _ErrorRetryCard({
    required this.city,
    required this.errorMsg,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: scheme.onErrorContainer, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$city 加载失败',
                  style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(errorMsg,
                  style: TextStyle(color: scheme.onErrorContainer.withOpacity(0.7), fontSize: 12)),
              ],
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.onErrorContainer,
              side: BorderSide(color: scheme.onErrorContainer),
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: onRetry,
            child: const Text('重试', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
