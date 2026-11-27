import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/search_page.dart';
import 'pages/profile_page.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '天气',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6750A4),
      ),
      home: RootScaffold(key: _rootKey),
    );
  }
}

/// 全局 key —— 让任意页面都能拿到 RootScaffold 的 state 切 tab
final GlobalKey<RootScaffoldState> _rootKey = GlobalKey<RootScaffoldState>();

/// 根 Scaffold：用 IndexedStack 管理底部导航 3 页
class RootScaffold extends StatefulWidget {
  const RootScaffold({super.key});

  @override
  RootScaffoldState createState() => RootScaffoldState();
}

class RootScaffoldState extends State<RootScaffold> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    SearchPage(),
    ProfilePage(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: '首页',
    ),
    NavigationDestination(
      icon: Icon(Icons.search),
      selectedIcon: Icon(Icons.search),
      label: '搜索',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: '我的',
    ),
  ];

  /// 供子页面调用 —— 切换底部 tab
  void changeTab(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: changeTab,
        destinations: _destinations,
      ),
    );
  }
}

/// 便捷函数：从任意地方拿到 RootScaffoldState
RootScaffoldState? get rootState => _rootKey.currentState;
