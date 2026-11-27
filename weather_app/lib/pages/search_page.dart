import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

/// 城市搜索页（真实地理编码 + 防抖 300ms + 添加城市持久化）
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounceTimer;
  List<Map<String, dynamic>> _results = [];
  bool _loading = false;
  String _error = '';

  // 历史搜索（从缓存服务读已保存城市）
  List<String> _savedCities = [];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final list = await CacheService.instance.getSavedCities();
    setState(() { _savedCities = list; });
  }

  /// 防抖 300ms：用户停止输入 300ms 后才真正发起请求
  void _onInputChanged(String input) {
    _debounceTimer?.cancel();
    _error = '';
    _results = [];

    if (input.trim().isEmpty) {
      setState(() {});
      return;
    }

    setState(() => _loading = true);

    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _doSearch(input.trim());
    });
  }

  Future<void> _doSearch(String keyword) async {
    try {
      final data = await ApiService.instance.searchCity(keyword);
      if (!mounted) return;
      setState(() {
        _results = data;
        _loading = false;
        _error = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  /// 添加城市到列表（持久化）
  Future<void> _addCity(Map<String, dynamic> item) async {
    final cityName = item['name'] as String;
    await CacheService.instance.addCity(cityName);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已添加 $cityName')),
      );
      _loadSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: const Text('添加城市'),
      ),
      body: Column(children: [
        // 搜索输入框
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            controller: _controller,
            onChanged: _onInputChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: scheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(icon: const Icon(Icons.clear), onPressed: () {
                      _controller.clear();
                      setState(() { _results = []; _loading = false; _error = ''; });
                    })
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              hintText: '输入城市名或拼音（防抖 300ms）',
            ),
          ),
        ),

        // 内容区
        Expanded(child: ListView(children: [
          // 历史城市
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text('已添加的城市',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(spacing: 8, runSpacing: 8, children: _savedCities.map((c) {
              return FilterChip(
                label: Text(c),
                selected: false,
                onSelected: (_) {},
              );
            }).toList()),
          ),

          // 分割
          const SizedBox(height: 16),

          // 搜索结果
          if (_loading)
            const Center(child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ))
          else if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text('搜索失败: $_error',
                style: TextStyle(color: scheme.error))),
            )
          else if (_results.isEmpty && _controller.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Icon(Icons.cloud_off, size: 48, color: scheme.onSurfaceVariant.withOpacity(0.5)),
                const SizedBox(height: 8),
                Text('未找到匹配城市',
                  style: Theme.of(context).textTheme.titleMedium),
              ]),
            )
          else
            ..._results.map((item) {
              final cityName = item['name'] as String;
              final admin1 = item['admin1'] as String? ?? '';
              final country = item['country'] as String? ?? '';
              final displaySub = [admin1, country].where((s) => s.isNotEmpty).join(' · ');
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  child: Text(cityName.isNotEmpty ? cityName[0] : '?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
                ),
                title: Text(cityName),
                subtitle: Text(displaySub,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                trailing: IconButton(
                  icon: Icon(Icons.add, color: scheme.primary),
                  onPressed: () => _addCity(item),
                ),
                onTap: () => _addCity(item),
              );
            }),

          const SizedBox(height: 16),
        ])),
      ]),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }
}
