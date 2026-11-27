# 天气 App · Flutter 网络请求与异步交互练习

移动开发课程原型练习项目：先输出 Material 3 高保真 HTML 原型，再落地为可运行的 Flutter 工程，重点练习**网络请求**与**异步交互**。

数据来源于 [Open-Meteo](https://open-meteo.com/)，免费、无需 API Key、支持跨域，适合课堂练习。项目不包含登录与自建后端。

---

## 目录结构

```
.
├── weather_app.html              # 高保真 HTML 原型（单文件，4 个页面 + 跳转）
├── Material3_组件参数说明.md      # Flutter 组件默认参数对照文档
└── weather_app/                  # Flutter 工程
    ├── lib/
    │   ├── main.dart             # MaterialApp + ThemeData(M3) + RootScaffold(IndexedStack + NavigationBar)
    │   ├── models/
    │   │   └── city_weather.dart # 数据模型 + Open-Meteo 响应解析 + WMO 天气码映射
    │   ├── services/
    │   │   ├── api_service.dart  # 3 个接口封装（地理编码 / 天气 / 空气质量）
    │   │   └── cache_service.dart# shared_preferences 本地缓存 + 过期策略
    │   ├── pages/
    │   │   ├── home_page.dart    # 首页：多城市并发加载
    │   │   ├── detail_page.dart  # 详情：24 小时 + 7 天 + 空气质量
    │   │   ├── search_page.dart  # 搜索：防抖 300ms + 添加城市
    │   │   └── profile_page.dart # 个人中心：城市管理 + 缓存清理
    │   └── widgets/
    │       └── city_card.dart    # 城市卡片 + 骨架屏占位组件
    └── pubspec.yaml
```

---

## 运行方式

```bash
cd weather_app
flutter pub get

# 浏览器预览（依赖 CORS，Open-Meteo 已支持）
flutter run -d chrome

# Android / iOS 真机或模拟器
flutter run
```

> 首次启动会自动加载北京、上海、广州、深圳、成都 5 个城市。若网络不可用，会走错误态并读取本地缓存。

---

## 页面与交互

| 页面 | 内容 | 交互 |
|------|------|------|
| 首页 | 城市天气卡片列表 | 下拉刷新、点击卡片进详情、点击搜索框切到搜索页 |
| 详情页 | 当前天气、24 小时横滑、7 天预报、空气质量、生活指数 | 返回上一页 |
| 搜索页 | 城市搜索 + 已添加城市标签 | 输入防抖搜索、加号添加城市 |
| 个人中心 | 用户信息、城市列表、设置项 | 删除城市、清除缓存 |

底部导航用 `NavigationBar` + `IndexedStack`，切换页面时保留各页状态与滚动位置。

---

## 异步能力实现对照

| 能力 | 实现位置 | 做法 |
|------|---------|------|
| 多城市并发请求 | `home_page.dart` | `Future.wait` 并发，单个城市 `try-catch` 互不影响 |
| 加载骨架屏 | `widgets/city_card.dart` | `FutureBuilder` 未完成时渲染占位卡片 |
| 错误重试 | `home_page.dart` | 失败项单独渲染重试横幅，点击重新拉取 |
| 下拉刷新 | `home_page.dart` | `RefreshIndicator` 包裹 `ListView` |
| 搜索防抖 300ms | `search_page.dart` | `Timer` 在 300ms 内被取消，停止输入后才发请求 |
| 本地缓存 | `cache_service.dart` | `shared_preferences` 存城市列表与天气数据，10 分钟过期 |
| 请求超时 | `api_service.dart` | 每个请求 `.timeout(Duration(seconds: 8))` |

数据流：`ApiService` 发请求 → `models` 解析为 `CityWeather` → 页面 `FutureBuilder` 渲染 → `CacheService` 落盘。

---

## 使用到的接口

| 接口 | 地址 | 用途 |
|------|------|------|
| 地理编码 | `https://geocoding-api.open-meteo.com/v1/search` | 城市名 → 经纬度 |
| 天气预报 | `https://api.open-meteo.com/v1/forecast` | 当前天气、24 小时、7 天 |
| 空气质量 | `https://air-quality-api.open-meteo.com/v1/air-quality` | AQI、PM2.5、PM10、O₃、NO₂ |

接口完整文档见 <https://open-meteo.com/en/docs>。

---

## 依赖

| 包 | 用途 |
|----|------|
| `http` | 发起 HTTP 请求 |
| `shared_preferences` | 本地持久化（城市列表、天气缓存） |
| `cupertino_icons` | 图标字体（Flutter 模板自带） |

未引入任何状态管理或第三方 UI 库，全部使用 Flutter 内置组件。

---

## License

仅用于课程学习与练习。
