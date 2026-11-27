# 天气 App · Material 3 组件参数说明

> 本文档用于 HTML 原型 → Flutter 代码转换对照。所有参数均为 **Flutter SDK 默认值**（`material.dart` + `material_3.dart`），不做任何自定义修改。
>
> SDK 版本：Flutter 3.19+ · Dart 3.3+ · Material 3 默认启用

---

## 一、全局画布约束

| 属性 | 值 | 说明 |
|------|----|------|
| 画布宽度 | `375px`（固定） | iPhone 标准逻辑像素，禁止响应式 |
| 画布高度 | `812px`（固定） | iPhone X 逻辑像素，含安全区 |
| 状态栏占位 | `44px` | iOS safe area top |
| 全局背景色 | `Color(0xFFB6B6B6)` | 手机外壳 |
| App 背景色 | `ColorScheme.surface` (`#FEF7FF`) | Scaffold 默认 |

---

## 二、Material 3 ColorScheme（Light）

原型 CSS 变量与 Flutter `ColorScheme` 属性一一对应：

```dart
ColorScheme colorScheme = ColorScheme(
  primary:              Color(0xFF6750A4),
  onPrimary:            Color(0xFFFFFFFF),
  primaryContainer:     Color(0xFFEADDFF),
  onPrimaryContainer:   Color(0xFF21005D),
  secondary:            Color(0xFF625B71),
  onSecondary:          Color(0xFFFFFFFF),
  secondaryContainer:   Color(0xFFE8DEF8),
  onSecondaryContainer: Color(0xFF1D192B),
  tertiary:             Color(0xFF7D5260),
  onTertiary:           Color(0xFFFFFFFF),
  tertiaryContainer:    Color(0xFFFFD8E4),
  onTertiaryContainer:  Color(0xFF31111D),

  surface:              Color(0xFFFEF7FF),
  surfaceDim:           Color(0xFFDED8E1),
  surfaceBright:        Color(0xFFFEF7FF),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow:  Color(0xFFF7F2FA),
  surfaceContainer:     Color(0xFFF3EDF7),
  surfaceContainerHigh: Color(0xFFECE6F0),
  surfaceContainerHighest: Color(0xFFE6E0E9),

  onSurface:            Color(0xFF1D1B20),
  onSurfaceVariant:     Color(0xFF49454F),
  outline:              Color(0xFF79747E),
  outlineVariant:       Color(0xFFCAC4D0),

  error:                Color(0xFFB3261E),
  onError:              Color(0xFFFFFFFF),
  errorContainer:       Color(0xFFF9DEDC),
  onErrorContainer:      Color(0xFF410E0B),
);
```

---

## 三、Material 3 Type Scale

Flutter `TextTheme` 默认值（原型中文案严格对齐）：

| 命名 | fontSize | height | fontWeight | 用途 |
|------|----------|--------|------------|------|
| `displayLarge` | 57.0 | 64.0 | w400 | 大标题（未用） |
| `headlineMedium` | 28.0 | 36.0 | w400 | Hero 温度 |
| `headlineSmall` | 24.0 | 32.0 | w400 | 大标题 |
| `titleLarge` | 22.0 | 28.0 | **w500** | AppBar title、城市名 |
| `titleMedium` | 16.0 | 24.0 | **w500** | 卡片主标题、ListTile 标题 |
| `titleSmall` | 14.0 | 20.0 | **w500** | 小标题 |
| `bodyLarge` | 16.0 | 24.0 | w400 | 大正文 |
| `bodyMedium` | 14.0 | 20.0 | w400 | **默认正文**（描述、辅助文字） |
| `bodySmall` | 12.0 | 16.0 | w400 | 小正文、副标题 |
| `labelLarge` | 14.0 | 20.0 | **w500** | 按钮文字、Chip 标签 |
| `labelMedium` | 12.0 | 16.0 | **w500** | NavigationBar 选中标签 |
| `labelSmall` | 11.0 | 16.0 | **w500** | 极小标签 |

---

## 四、组件参数对照（核心）

### 4.1 AppBar

```dart
AppBar(
  toolbarHeight: 64.0,           // Material 3 默认（M2 是 56）
  elevation: 0.0,                // 默认
  scrolledUnderElevation: 1.0,   // 内容滚动时 elevation=1
  backgroundColor: colorScheme.surface,
  foregroundColor: colorScheme.onSurface,
  titleTextStyle: textTheme.titleLarge,
  leadingWidth: 56.0,
  titleSpacing: 0.0,
  iconTheme: IconThemeData(size: 24.0),
)
```

| 属性 | 值 |
|------|----|
| 高度 | `64px` |
| leading IconButton 点击区 | `48×48`，iconSize=24 |
| trailing IconButton 点击区 | `48×48` |
| title 左右边距 | `16px` |

### 4.2 NavigationBar（替代 BottomNavigationBar）

```dart
NavigationBar(
  height: 80.0,                  // Material 3 默认
  backgroundColor: colorScheme.surface,
  indicatorColor: colorScheme.secondaryContainer,
  indicatorShape: StadiumBorder(),
  iconSize: 24.0,
  selectedItemColor: colorScheme.onSecondaryContainer,
  unselectedItemColor: colorScheme.onSurfaceVariant,
  selectedLabelStyle: textTheme.labelLarge,    // 14sp medium
  unselectedLabelStyle: textTheme.labelMedium, // 12sp medium
  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
)
```

| 属性 | 值 |
|------|----|
| 总高 | `80px` |
| 内部 item 高 | `64px` |
| indicator | `secondaryContainer` 背景 + `StadiumBorder` 圆角 |
| item 间距 | `12px` |

### 4.3 Card

```dart
Card(
  elevation: 0.0,                // Material 3 默认（无阴影）
  color: colorScheme.surfaceContainerLow,  // #F7F2FA
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12.0),
  ),
  clipBehavior: Clip.antiAlias,
  margin: EdgeInsets.zero,       // 由外部控制
)
```

**卡片 margin 规范**（原型统一）：

| 位置 | margin |
|------|--------|
| 首页城市卡片 | `EdgeInsets.only(bottom: 12)` |
| 详情页 Section 间 | `EdgeInsets.symmetric(horizontal: 16)` |
| 详情页 Section 内 | `EdgeInsets.only(top: 8)` |

### 4.4 TextField（搜索框）

```dart
TextField(
  decoration: InputDecoration(
    filled: true,
    fillColor: colorScheme.surfaceContainerHighest,  // #E6E0E9
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide(color: colorScheme.primary, width: 2.0),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    prefixIcon: Icon(Icons.search, size: 24),
    prefixIconConstraints: BoxConstraints(minWidth: 48, minHeight: 48),
    suffixIconConstraints: BoxConstraints(minWidth: 48, minHeight: 48),
    hintText: '搜索城市',
    hintStyle: textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    ),
  ),
  style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
  maxLines: 1,
  textInputAction: TextInputAction.search,
)
```

| 属性 | 值 |
|------|----|
| 默认高度 | `56px`（由 contentPadding + 字体撑开） |
| 圆角 | `8px` |
| 聚焦时边框 | `primary` 色 2px |

### 4.5 ListTile

```dart
ListTile(
  height: 56.0,                  // 默认
  contentPadding: EdgeInsets.symmetric(horizontal: 16),
  tileColor: Colors.transparent,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  leadingWidth: 40.0,             // 搜索结果 leading 宽
  minLeadingWidth: 0,
  titleTextStyle: textTheme.titleMedium,
  subtitleTextStyle: textTheme.bodySmall?.copyWith(
    color: colorScheme.onSurfaceVariant,
  ),
  iconColor: colorScheme.onSurfaceVariant,
)
```

### 4.6 FilterChip（历史搜索）

```dart
FilterChip(
  elevation: 0,
  selectedElevation: 0,
  backgroundColor: colorScheme.surfaceContainerHighest,
  selectedBackgroundColor: colorScheme.secondaryContainer,
  side: BorderSide(color: colorScheme.outline),
  selectedSide: BorderSide.none,
  labelStyle: textTheme.labelLarge.copyWith(
    color: colorScheme.onSurfaceVariant,
  ),
  selectedLabelStyle: textTheme.labelLarge.copyWith(
    color: colorScheme.onSecondaryContainer,
  ),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8.0),
  ),
  padding: EdgeInsets.symmetric(horizontal: 16),
  labelPadding: EdgeInsets.zero,
)
```

| 属性 | 值 |
|------|----|
| 高度 | `32px` |
| 内边距 | 水平 `16px`，垂直自动撑 |

### 4.7 FilledButton / OutlinedButton

```dart
// FilledButton
FilledButton(
  style: FilledButton.styleFrom(
    backgroundColor: colorScheme.primary,
    foregroundColor: colorScheme.onPrimary,
    minimumSize: Size(0, 40),
    padding: EdgeInsets.symmetric(horizontal: 24),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20.0),
    ),
    textStyle: textTheme.labelLarge,
  ),
)

// OutlinedButton
OutlinedButton(
  style: OutlinedButton.styleFrom(
    foregroundColor: colorScheme.primary,
    side: BorderSide(color: colorScheme.outline),
    minimumSize: Size(0, 40),
    padding: EdgeInsets.symmetric(horizontal: 24),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20.0),
    ),
    textStyle: textTheme.labelLarge,
  ),
)
```

### 4.8 CircularProgressIndicator（加载）

```dart
CircularProgressIndicator(
  strokeWidth: 4.0,
  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
  backgroundColor: Colors.transparent,
)
```

### 4.9 LinearProgressIndicator（下拉刷新）

```dart
LinearProgressIndicator(
  minHeight: 4.0,
  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
  backgroundColor: colorScheme.surfaceContainerHighest,
)
```

---

## 五、页面布局结构（对应 Flutter Scaffold）

### 首页

```
Scaffold(
  body: SafeArea(
    child: Column(children: [
      AppBar(scrolledUnderElevation: 1),
      Padding(padding: EdgeInsets.all(8), child: TextField(搜索)),
      LinearProgressIndicator(minHeight: 4),   // 下拉刷新指示
      Expanded(child: ListView.builder(
        itemCount: 5,   // 3 真实卡片 + 2 骨架屏 + 1 错误 Banner
        itemBuilder: ...
      )),
    ]),
  ),
  bottomNavigationBar: NavigationBar(),
)
```

### 详情页

```
Scaffold(
  body: SafeArea(
    child: Column(children: [
      AppBar(title: '北京', leading: BackButton()),
      Expanded(child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: HeroWeatherCard()),
        SliverToBoxAdapter(child: SectionTitle('24小时预报')),
        SliverToBoxAdapter(child: SizedBox(
          height: 88,
          child: ListView.separated(scrollDirection: Axis.horizontal),
        )),
        SliverToBoxAdapter(child: SectionTitle('7天预报')),
        SliverToBoxAdapter(child: DailyForecastCard()),
        SliverToBoxAdapter(child: SectionTitle('空气质量')),
        SliverToBoxAdapter(child: AqiCard()),
        SliverToBoxAdapter(child: SectionTitle('生活指数')),
        SliverToBoxAdapter(child: GridView.count(crossAxisCount: 2)),
        SliverToBoxAdapter(child: SizedBox(height: 32)),
      ])),
    ]),
  ),
)
```

### 搜索页

```
Scaffold(
  body: SafeArea(
    child: Column(children: [
      AppBar(scrolledUnderElevation: 1),
      Padding(padding: EdgeInsets.all(8), child: TextField(搜索)),
      Expanded(child: ListView(children: [
        SectionTitle('历史搜索'),
        Wrap(children: [FilterChip, ...]),
        SectionTitle('搜索结果'),
        ListTile × 3 + Shimmer占位,
      ])),
    ]),
  ),
  bottomNavigationBar: NavigationBar(),
)
```

### 个人中心

```
Scaffold(
  body: SafeArea(
    child: Column(children: [
      AppBar(scrolledUnderElevation: 1),
      Expanded(child: ListView(children: [
        ProfileCard(),
        SectionTitle('城市管理'),
        Card(child: ListTile),
        SectionTitle('设置'),
        Card(child: Column(ListTile × 5)),
        OutlinedButton(清除缓存),
      ])),
    ]),
  ),
  bottomNavigationBar: NavigationBar(),
)
```

---

## 六、间距规范（4dp 网格）

Flutter 默认 Material 3 使用 **4dp 网格系统**：

| 场景 | 间距 |
|------|------|
| 页面水平 padding | `16px` |
| AppBar title 水平 padding | `16px` |
| 卡片之间垂直间距 | `12px` |
| Section title 与卡片间距 | `8px`（下） |
| ListTile 内部水平 padding | `16px` |
| icon 与文字间距 | `16px`（leading）|
| TextField contentPadding | 水平 `16px` + 垂直 `12px` |
| Chip 组内 gap | `8px` |
| NavigationBar item gap | `12px` |
| NavigationBar 总 padding | `8px`（上）`12px`（左右） |

---

## 七、异步交互状态 → Flutter Widget 对应

| HTML 原型状态 | Flutter 实现 |
|--------------|-------------|
| Shimmer 骨架屏 | `shimmer` 包 / `Container` + `LinearGradient` + `AnimationController` |
| 下拉刷新 LinearProgressIndicator | `RefreshIndicator` 包裹 `ListView` |
| 错误 Banner + 重试 | `SizedBox` + `Row([Icon, Text, TextButton])` |
| Loading CircularProgressIndicator | `Center(child: CircularProgressIndicator())` |
| 搜索防抖 300ms | `Timer(Duration(milliseconds: 300))` 或 `debounce` 函数 |
| 并发请求多个城市 | `Future.wait([fetchCity1(), fetchCity2(), ...])` |
| 本地缓存 | `shared_preferences` 或 `hive` |
| 空态 | `Center(child: Column([Icon, Text]))` |

---

## 八、原型与 Flutter 组件名对照

| HTML class | Flutter Widget |
|------------|----------------|
| `.md-app-bar` | `AppBar` |
| `.md-nav-bar` / `.md-nav-item` | `NavigationBar` + `NavigationDestination` |
| `.md-card` | `Card` |
| `.md-text-field` | `TextField` + `InputDecoration` |
| `.md-list-tile` | `ListTile` |
| `.md-filter-chip` | `FilterChip` / `ActionChip` |
| `.md-filled-button` | `FilledButton` |
| `.md-outlined-button` | `OutlinedButton` |
| `.md-shimmer` | `shimmer` 包 / 自定义 `Container` |
| `.md-refresh-indicator` | `LinearProgressIndicator` |
| `.md-circular-progress` | `CircularProgressIndicator` |
| `.error-banner` | 自定义 `Container` + `Row` |
| `.city-card` | `Card` + `Row` |
| `.hero-weather` | 自定义 `Container` + `Column` |
| `.hourly-item` | `Container` + `Column` |
| `.daily-row` | `Row` |
| `.aqi-card` | `Card` + `Row` / `Column` |
| `.index-item` | `Container` + `Column` |
| `.profile-card` | `Card` + `Row` |
| `.settings-group` | `Card` + `Column(ListTile)` |

---

*文档版本：v1.0 · 2026-11-26 · 对应 HTML 原型 weather_app.html*
