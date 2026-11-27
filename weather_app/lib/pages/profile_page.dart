import 'package:flutter/material.dart';
import '../services/cache_service.dart';

/// 个人中心页（清除缓存 + 城市列表持久化 + 真实缓存大小）
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  List<String> _cities = [];
  double _cacheSize = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final list = await CacheService.instance.getSavedCities();
    final size = await CacheService.instance.getCacheSizeMB();
    setState(() {
      _cities = list;
      _cacheSize = size;
    });
  }

  Future<void> _clearCache() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认清除'),
        content: const Text('将清除所有天气缓存数据，已保存的城市列表不会丢失。确定吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('清除',
              style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await CacheService.instance.clearAll();
      // 保留城市列表（因为 clearAll 会清掉，这里恢复）
      await CacheService.instance.saveCities(_cities);
      if (mounted) {
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('缓存已清除')),
        );
      }
    }
  }

  Future<void> _removeCity(String city) async {
    await CacheService.instance.removeCity(city);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: const Text('个人中心'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 用户卡
          Card(
            elevation: 0,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(padding: const EdgeInsets.all(20), child: Row(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                child: Center(child: Text('Z',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w500, color: scheme.onPrimaryContainer))),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('张同学', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text('已添加 ${_cities.length} 个城市 · 缓存 ${_cacheSize.toStringAsFixed(2)}MB',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ])),
            ])),
          ),
          const SizedBox(height: 16),

          // Section 标题
          Text('已添加的城市',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 8),

          // 城市列表（可删除）
          Card(
            elevation: 0,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              for (int i = 0; i < _cities.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 56, color: scheme.outlineVariant),
                _CityListTile(
                  city: _cities[i],
                  index: i + 1,
                  onDelete: _removeCity,
                ),
              ],
            ]),
          ),

          const SizedBox(height: 16),
          Text('设置',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 8),

          // 设置项
          Card(
            elevation: 0,
            color: scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              _buildSetting(context, icon: Icons.thermostat, title: '温度单位', trailing: '摄氏度 °C'),
              Divider(height: 1, indent: 56, color: scheme.outlineVariant),
              _buildSetting(context, icon: Icons.palette, title: '主题模式', trailing: '跟随系统'),
              Divider(height: 1, indent: 56, color: scheme.outlineVariant),
              _buildSetting(context, icon: Icons.refresh, title: '自动刷新间隔', trailing: '30 分钟'),
              Divider(height: 1, indent: 56, color: scheme.outlineVariant),
              _buildSetting(context, icon: Icons.info, title: '关于', subtitle: '天气 App v1.0.0'),
            ]),
          ),
          const SizedBox(height: 32),

          // 清除缓存
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error),
              minimumSize: const Size(0, 40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: _clearCache,
            child: const Text('清除所有缓存'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSetting(BuildContext context, {
    required IconData icon, required String title, String? subtitle, String? trailing}) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (trailing != null) Text(trailing,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right),
      ]),
    );
  }
}

/// 城市列表项（带删除按钮）
class _CityListTile extends StatelessWidget {
  final String city;
  final int index;
  final Function(String) onDelete;

  const _CityListTile({required this.city, required this.index, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
        child: Center(child: Text('$index',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500, color: scheme.onPrimaryContainer))),
      ),
      title: Text(city),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        color: scheme.error,
        onPressed: () => onDelete(city),
      ),
    );
  }
}
