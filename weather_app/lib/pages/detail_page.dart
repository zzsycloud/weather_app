import 'package:flutter/material.dart';
import '../models/city_weather.dart';
import '../services/api_service.dart';

/// 天气详情页（点击首页卡片后进入，用真实请求补充 24h/7d）
class DetailPage extends StatefulWidget {
  final CityWeather weather; // 从首页带过来的基础数据
  const DetailPage({super.key, required this.weather});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Map<String, dynamic>> _future;
  List<HourlyForecast> _hourly = [];
  List<DailyForecast> _daily = [];
  CityWeather? _w;

  @override
  void initState() {
    super.initState();
    _w = widget.weather;
    _future = _loadDetail();
  }

  Future<Map<String, dynamic>> _loadDetail() async {
    // 用 lat/lng 重新拉完整数据（含 hourly + daily）
    final wd = await ApiService.instance.fetchWeather(
      lat: widget.weather.lat,
      lng: widget.weather.lng,
    );
    final ad = await ApiService.instance.fetchAirQuality(
      lat: widget.weather.lat,
      lng: widget.weather.lng,
    );
    _hourly = parseHourlyForecast(wd);
    _daily = parseDailyForecast(wd);
    // 刷新完整 CityWeather
    _w = buildCityWeather(
      city: widget.weather.city,
      country: widget.weather.country,
      lat: widget.weather.lat,
      lng: widget.weather.lng,
      weatherData: wd,
      airData: ad,
    );
    setState(() {});
    return wd;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(widget.weather.city),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          final loading = snapshot.connectionState != ConnectionState.done;
          final w = _w ?? widget.weather;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(context, w, loading),
                const SizedBox(height: 16),
                _buildSection(context, '24小时预报'),
                _buildHourly(context, w, loading),
                const SizedBox(height: 16),
                _buildSection(context, '7天预报'),
                _buildDaily(context, w, loading),
                const SizedBox(height: 16),
                _buildSection(context, '空气质量'),
                _buildAqi(context, w),
                const SizedBox(height: 16),
                _buildSection(context, '生活指数'),
                _buildLifeIndex(context, w),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  // ========== Hero ==========
  Widget _buildHero(BuildContext context, CityWeather w, bool loading) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            Text('${w.temperature}°',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w300, height: 1.0)),
            const SizedBox(height: 4),
            Text(w.city, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(w.icon, size: 20, color: scheme.primary),
              const SizedBox(width: 6),
              Text(w.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant)),
            ]),
            const SizedBox(height: 12),
            Text('最高 ${w.high}° · 最低 ${w.low}°',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant)),
            if (loading) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ========== 24h 横滑 ==========
  Widget _buildHourly(BuildContext context, CityWeather w, bool loading) {
    final scheme = Theme.of(context).colorScheme;
    final list = loading ? _dummyHourly() : _hourly;
    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = list[index];
          final isNow = index == 0;
          return Container(
            width: 56,
            decoration: BoxDecoration(
              color: isNow ? scheme.primaryContainer : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(item.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isNow ? scheme.onPrimaryContainer : scheme.onSurfaceVariant)),
                Icon(item.icon, size: 24),
                Text('${item.temp}°',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isNow ? scheme.onPrimaryContainer : scheme.onSurface)),
              ],
            ),
          );
        },
      ),
    );
  }

  List<HourlyForecast> _dummyHourly() {
    return List.generate(8, (i) => HourlyForecast(label: i == 0 ? '现在' : '${15 + i}时', temp: 0, icon: Icons.wb_sunny));
  }

  // ========== 7天 ==========
  Widget _buildDaily(BuildContext context, CityWeather w, bool loading) {
    final scheme = Theme.of(context).colorScheme;
    final list = loading ? _dummyDaily() : _daily;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(children: list.map((d) {
          return SizedBox(height: 44, child: Row(children: [
            SizedBox(width: 64, child: Text('${d.day} ${d.date}',
              style: Theme.of(context).textTheme.bodyMedium)),
            Icon(d.icon, size: 20, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(d.desc,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))),
            Text('${d.high}°', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(width: 4),
            Text('${d.low}°',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ]));
        }).toList()),
      ),
    );
  }

  List<DailyForecast> _dummyDaily() {
    return List.generate(7, (i) => DailyForecast(day: '周${i + 1}', date: '', desc: '—', icon: Icons.wb_sunny, high: 0, low: 0));
  }

  // ========== AQI ==========
  Widget _buildAqi(BuildContext context, CityWeather w) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            SizedBox(width: 72, height: 72, child: Stack(alignment: Alignment.center, children: [
              SizedBox(width: 72, height: 72, child: CircularProgressIndicator(
                value: (w.aqi / 300).clamp(0.05, 1.0),
                strokeWidth: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(_aqiColor(w.aqi)),
              )),
              Text('${w.aqi}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
            ])),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('AQI 指数',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              Text(w.airLevel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500, color: _aqiColor(w.aqi))),
            ])),
          ]),
          const SizedBox(height: 16),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _aqiDetail(context, 'PM2.5', w.pm25),
            _aqiDetail(context, 'PM10', w.pm10),
            _aqiDetail(context, 'O₃', w.ozone),
            _aqiDetail(context, 'NO₂', w.no2),
          ]),
        ]),
      ),
    );
  }

  Widget _aqiDetail(BuildContext context, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Column(children: [
      Text(label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
      const SizedBox(height: 2),
      Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
    ]);
  }

  Color _aqiColor(int aqi) {
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.yellow;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    return Colors.purple;
  }

  // ========== 生活指数 ==========
  Widget _buildLifeIndex(BuildContext context, CityWeather w) {
    final scheme = Theme.of(context).colorScheme;
    final items = [
      IndexItem(icon: Icons.water_drop, label: '湿度', value: '${w.humidity}%'),
      IndexItem(icon: Icons.air, label: '风速', value: '${w.windSpeed.toStringAsFixed(1)} km/h'),
      IndexItem(icon: Icons.thermostat, label: '体感', value: '${w.temperature}°'),
      IndexItem(icon: Icons.location_on, label: '经纬度', value: '${w.lat.toStringAsFixed(1)},${w.lng.toStringAsFixed(1)}'),
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.5,
      children: items.map((item) => Card(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(item.icon, size: 24, color: scheme.primary),
            const SizedBox(height: 4),
            Text(item.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            Text(item.value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
          ]),
        ),
      )).toList(),
    );
  }

  Widget _buildSection(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant)),
    );
  }
}

class IndexItem {
  final IconData icon;
  final String label;
  final String value;
  const IndexItem({required this.icon, required this.label, required this.value});
}
