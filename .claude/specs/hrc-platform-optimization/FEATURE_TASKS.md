# HRC平台优化 - 功能点开发任务计划

> **项目**: HRC非遗通平台 - 系统性优化升级
> **版本**: v1.0
> **创建日期**: 2025-10-02
> **文档类型**: 功能点任务清单

---

## 📖 文档说明

本文档以**功能点**为核心组织任务,提供清晰的开发检查清单。每个功能点包含:
- ✅ **验收标准**: 明确的完成条件
- 📦 **交付物**: 需要创建的文件和组件
- 🔗 **依赖关系**: 前置任务和技术依赖
- 📝 **实现要点**: 关键技术细节
- ⛓️ **百度服务集成**: XuperChain/NFT API/BOS/AI评估

**相关文档**:
- 详细需求 → `requirements.md`
- 技术设计 → `design.md`
- 任务分解 → `tasks.md`
- 实施工作流程 → `IMPLEMENTATION_WORKFLOW.md`

---

## 🎯 总体进度概览

### 功能模块完成度

| 模块 | 功能点数量 | 已完成 | 进度 | 状态 |
|------|-----------|--------|------|------|
| 🏗️ **基础设施** | 11 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🎨 **UI/UX现代化** | 8 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| ⛓️ **区块链集成** | 10 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 💰 **钱包管理** | 9 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🎨 **非遗数字化** | 12 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🛍️ **NFT市场** | 8 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🏦 **传承基金** | 6 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🧪 **测试优化** | 4 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |

**总体进度**: ▱▱▱▱▱▱▱▱▱▱ 0% (0/68 功能点)

---

## 🏗️ 模块0: 基础设施层 (11个功能点)

**目标**: 搭建百度XuperChain集成、依赖配置、环境准备
**预计时间**: 4-5天
**依赖**: 无

### 功能点 0.1: 开发环境配置 ⏳

**验收标准**:
- [ ] Flutter SDK ≥3.9.0 已安装并配置
- [ ] Dart SDK ≥3.0.0 已安装
- [ ] Android Studio 或 VS Code 配置完成
- [ ] 现有app/项目可成功运行
- [ ] flutter doctor 检查通过无错误

**交付物**:
- 环境配置验证报告
- flutter doctor 输出截图

**执行命令**:
```bash
flutter doctor -v
cd app && flutter pub get
flutter run
```

**相关任务**: WORKFLOW Step 0.1

---

### 功能点 0.2: 百度云账号配置 ⏳

**验收标准**:
- [ ] 百度云账号已注册
- [ ] 百度AI开放平台 API Key 和 Secret Key 已获取
- [ ] 百度BOS Bucket (hrc-heritage-assets) 已创建
- [ ] 百度NFT API 服务已开通
- [ ] 百度XuperChain节点访问正常
- [ ] 配置文件创建并添加到 .gitignore

**交付物**:
- `app/lib/config/baidu_config.dart` - 百度服务配置类
- `.gitignore` 更新（忽略敏感配置）

**实现内容**:
```dart
class BaiduConfig {
  // 百度AI开放平台认证
  static const String apiKey = 'YOUR_BAIDU_API_KEY';
  static const String secretKey = 'YOUR_BAIDU_SECRET_KEY';

  // 百度XuperChain节点
  static const String xuperNode = 'https://xuper.baidu.com';
  static const String chainName = 'xuper';

  // 百度BOS云存储
  static const String bosBucket = 'hrc-heritage-assets';
  static const String bosEndpoint = 'https://hrc-heritage-assets.bj.bcebos.com';

  // 百度NFT API
  static const String nftBaseUrl = 'https://aip.baidubce.com/rpc/2.0/smartapp/nft';
}
```

**相关任务**: WORKFLOW Step 0.2

---

### 功能点 0.3: 项目依赖更新 ⏳

**验收标准**:
- [ ] pubspec.yaml 包含所有新增依赖
- [ ] flutter pub get 执行成功，无依赖冲突
- [ ] build_runner 代码生成成功
- [ ] 所有依赖版本兼容性验证通过

**交付物**:
- `app/pubspec.yaml` 更新
- `pubspec.lock` 生成

**新增依赖**:
```yaml
dependencies:
  # 路由管理
  go_router: ^10.0.0

  # 本地存储
  hive: ^3.0.0
  hive_flutter: ^1.1.0

  # 网络请求
  dio: ^5.0.0
  retrofit: ^4.0.0
  json_annotation: ^4.8.0

  # 安全存储 (百度XuperChain私钥)
  flutter_secure_storage: ^9.0.0

  # 加密 (百度XuperChain密钥生成)
  crypto: ^3.0.3

  # UI增强
  shimmer: ^3.0.0
  pull_to_refresh: ^2.0.0
  fl_toast: ^3.0.0

dev_dependencies:
  # 代码生成
  freezed: ^2.4.0
  freezed_annotation: ^2.4.0
  json_serializable: ^6.7.0
  build_runner: ^2.4.0
```

**执行命令**:
```bash
cd app
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

**相关任务**: WORKFLOW Step 0.3

---

### 功能点 0.4: Hive本地数据库初始化 ⏳

**验收标准**:
- [ ] Hive初始化成功
- [ ] 创建UserBox/WalletBox/TransactionBox
- [ ] TypeAdapter注册完成
- [ ] 数据持久化测试通过

**交付物**:
- `app/lib/data/local/hive_service.dart` - Hive封装服务
- `app/lib/data/models/hive_models.dart` - Hive数据模型
- Adapter类自动生成

**技术要点**:
```dart
class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    // 注册Adapters
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(WalletAdapter());
    Hive.registerAdapter(TransactionAdapter());

    // 打开Boxes
    await Hive.openBox<User>('users');
    await Hive.openBox<Wallet>('wallets');
    await Hive.openBox<Transaction>('transactions');
  }
}
```

---

### 功能点 0.5: Go Router路由配置 ⏳

**验收标准**:
- [ ] Go Router 配置完成
- [ ] 所有页面路由定义清晰
- [ ] 路由参数传递正确
- [ ] 深层链接支持
- [ ] 路由守卫(登录检查)实现

**交付物**:
- `app/lib/routes/app_router.dart` - 路由配置
- `app/lib/routes/route_names.dart` - 路由常量

**实现内容**:
```dart
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const MainScreen(),
    ),
    GoRoute(
      path: '/asset/:id',
      builder: (context, state) => AssetDetailScreen(
        assetId: state.params['id']!,
      ),
    ),
    GoRoute(
      path: '/digitization',
      builder: (context, state) => const DigitizationScreen(),
    ),
    GoRoute(
      path: '/nft/market',
      builder: (context, state) => const NftMarketScreen(),
    ),
    GoRoute(
      path: '/wallet',
      builder: (context, state) => const WalletScreen(),
    ),
  ],
  redirect: (context, state) {
    // 登录检查逻辑
    final isLoggedIn = AuthService().isLoggedIn;
    if (!isLoggedIn && state.location != '/login') {
      return '/login';
    }
    return null;
  },
);
```

---

### 功能点 0.6: Retrofit API封装 ⏳

**验收标准**:
- [ ] Retrofit接口定义完成
- [ ] Dio拦截器配置(日志/错误处理)
- [ ] API响应模型自动生成
- [ ] 网络错误统一处理
- [ ] Token刷新机制实现

**交付物**:
- `app/lib/data/remote/api_service.dart` - Retrofit接口
- `app/lib/data/remote/dio_client.dart` - Dio配置
- `app/lib/data/remote/interceptors/` - 拦截器

**技术要点**:
```dart
@RestApi(baseUrl: "https://api.hrc-heritage.com")
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  @GET("/assets")
  Future<List<AssetModel>> getAssets();

  @GET("/assets/{id}")
  Future<AssetModel> getAssetById(@Path("id") String id);

  @POST("/nft/mint")
  Future<NftResponse> mintNft(@Body() NftMintRequest request);
}
```

---

### 功能点 0.7: 错误处理机制 ⏳

**验收标准**:
- [ ] 全局错误处理器配置
- [ ] 网络错误分类(NetworkException/ServerException/DataException)
- [ ] 错误信息本地化
- [ ] 错误日志记录
- [ ] 用户友好的错误提示

**交付物**:
- `app/lib/core/errors/exceptions.dart` - 异常定义
- `app/lib/core/errors/failure.dart` - 失败模型
- `app/lib/core/errors/error_handler.dart` - 错误处理器

**实现内容**:
```dart
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

class XuperChainFailure extends Failure {
  const XuperChainFailure(String message) : super(message);
}
```

---

### 功能点 0.8: 日志系统配置 ⏳

**验收标准**:
- [ ] 日志级别配置(Debug/Info/Warning/Error)
- [ ] 生产环境日志控制
- [ ] 网络请求日志记录
- [ ] XuperChain交易日志
- [ ] 崩溃日志收集

**交付物**:
- `app/lib/core/utils/logger.dart` - 日志工具类
- 日志配置文件

---

### 功能点 0.9: 常量和配置管理 ⏳

**验收标准**:
- [ ] 环境配置(开发/测试/生产)
- [ ] API端点常量
- [ ] UI常量(颜色/尺寸/字体)
- [ ] XuperChain配置常量
- [ ] 业务常量(手续费比例等)

**交付物**:
- `app/lib/core/constants/` - 常量目录
  - `api_constants.dart` - API常量
  - `ui_constants.dart` - UI常量
  - `blockchain_constants.dart` - 区块链常量
  - `business_constants.dart` - 业务常量

---

### 功能点 0.10: 工具类库 ⏳

**验收标准**:
- [ ] 日期格式化工具
- [ ] 数字格式化工具(货币/百分比)
- [ ] 图片压缩工具
- [ ] 加密解密工具
- [ ] 验证工具(表单验证)

**交付物**:
- `app/lib/core/utils/` - 工具类目录
  - `date_utils.dart`
  - `number_utils.dart`
  - `image_utils.dart`
  - `crypto_utils.dart`
  - `validators.dart`

---

### 功能点 0.11: 单元测试基础设施 ⏳

**验收标准**:
- [ ] Test目录结构创建
- [ ] Mock数据生成器
- [ ] 测试辅助工具类
- [ ] CI/CD测试配置
- [ ] 覆盖率报告配置

**交付物**:
- `app/test/` - 测试目录
- `app/test/fixtures/` - Mock数据
- `app/test/helpers/` - 测试辅助

**相关任务**: WORKFLOW Week 11-12

---

## 🎨 模块1: UI/UX现代化 (8个功能点)

**目标**: Material Design 3主题系统、深色模式、响应式布局
**预计时间**: 3-4天
**依赖**: 模块0完成

### 功能点 1.1: Material Design 3主题系统 ⏳

**验收标准**:
- [ ] AppTheme.lightTheme 完整配置
- [ ] AppTheme.darkTheme 完整配置
- [ ] 使用 Material Design 3 (useMaterial3: true)
- [ ] 主色调为文化蓝(#1890FF)
- [ ] 辅助色为传承金(#D4AF37)
- [ ] 完整TextTheme配置
- [ ] 组件主题统一(Card/AppBar/Button/NavigationBar)

**交付物**:
- `app/lib/theme/app_theme.dart` - 主题配置
- `app/lib/theme/app_colors.dart` - 颜色定义

**实现内容**:
```dart
class AppTheme {
  static const Color primary = Color(0xFF1890FF);      // 文化蓝
  static const Color primaryLight = Color(0xFF40A9FF);
  static const Color primaryDark = Color(0xFF096DD9);

  static const Color secondary = Color(0xFFD4AF37);    // 传承金
  static const Color secondaryLight = Color(0xFFFFD700);
  static const Color secondaryDark = Color(0xFFB8860B);

  static const Color success = Color(0xFF52C41A);
  static const Color warning = Color(0xFFFAAD14);
  static const Color error = Color(0xFFF5222D);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      primary: primary,
      secondary: secondary,
    ),

    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
  );
}
```

**相关任务**: WORKFLOW Step 1.1

---

### 功能点 1.2: 主题切换Provider ⏳

**验收标准**:
- [ ] ThemeProvider 继承 ChangeNotifier
- [ ] 支持 system/light/dark 三种模式
- [ ] 主题持久化到 SharedPreferences
- [ ] 应用启动自动加载主题
- [ ] 主题切换实时生效

**交付物**:
- `app/lib/providers/theme_provider.dart` - 主题状态管理

**实现内容**:
```dart
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  late SharedPreferences _prefs;

  ThemeMode get themeMode => _themeMode;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await loadTheme();
  }

  Future<void> loadTheme() async {
    final saved = _prefs.getString('theme_mode');
    if (saved != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (e) => e.toString() == saved,
        orElse: () => ThemeMode.system,
      );
      notifyListeners();
    }
  }

  Future<void> changeTheme(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString('theme_mode', mode.toString());
    notifyListeners();
  }
}
```

**相关任务**: WORKFLOW Step 1.2

---

### 功能点 1.3: 响应式布局系统 ⏳

**验收标准**:
- [ ] 屏幕尺寸检测(手机/平板)
- [ ] 响应式GridView列数调整
- [ ] 响应式字体大小
- [ ] 横屏适配
- [ ] 安全区域适配

**交付物**:
- `app/lib/core/responsive/responsive_builder.dart` - 响应式构建器
- `app/lib/core/responsive/screen_size.dart` - 屏幕尺寸工具

---

### 功能点 1.4: 深色模式优化 ⏳

**验收标准**:
- [ ] 深色主题颜色对比度 ≥ 4.5:1
- [ ] 图片在深色模式下显示正常
- [ ] 所有页面深色模式适配
- [ ] 系统主题跟随功能
- [ ] 平滑过渡动画

**交付物**:
- 深色主题测试报告
- 颜色对比度验证报告

---

### 功能点 1.5: 骨架屏加载 ⏳

**验收标准**:
- [ ] Shimmer效果实现
- [ ] 列表页骨架屏
- [ ] 详情页骨架屏
- [ ] 自定义骨架屏形状
- [ ] 加载动画流畅

**交付物**:
- `app/lib/widgets/common/shimmer_loading.dart` - Shimmer组件
- 各页面骨架屏Widget

**技术要点**:
```dart
class ShimmerLoading extends StatelessWidget {
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: child,
    );
  }
}
```

---

### 功能点 1.6: 空状态组件 ⏳

**验收标准**:
- [ ] 统一的空状态设计
- [ ] 不同场景的空状态提示
- [ ] 空状态操作引导
- [ ] 友好的图标和文案
- [ ] 适配深色模式

**交付物**:
- `app/lib/widgets/common/empty_state.dart` - 空状态组件

---

### 功能点 1.7: 下拉刷新和加载更多 ⏳

**验收标准**:
- [ ] RefreshIndicator样式统一
- [ ] 下拉刷新功能正常
- [ ] 上拉加载更多
- [ ] 加载状态提示
- [ ] 防止重复加载

**交付物**:
- `app/lib/widgets/common/refresh_list_view.dart` - 刷新列表组件

---

### 功能点 1.8: 通用Dialog和BottomSheet ⏳

**验收标准**:
- [ ] 统一Dialog样式
- [ ] BottomSheet组件封装
- [ ] 自定义Dialog动画
- [ ] 深色模式适配
- [ ] 键盘避让处理

**交付物**:
- `app/lib/widgets/dialogs/` - Dialog组件目录
- `app/lib/widgets/bottom_sheets/` - BottomSheet目录

---

## ⛓️ 模块2: 百度XuperChain区块链集成 (10个功能点)

**目标**: XuperChain SDK封装、钱包管理、交易签名
**预计时间**: 5-6天
**依赖**: 模块0完成

### 功能点 2.1: XuperService核心服务 ⏳

**验收标准**:
- [ ] XuperService 单例模式实现
- [ ] 百度Access Token 获取成功
- [ ] 钱包地址生成成功 (XC开头)
- [ ] 私钥 AES-256 加密存储到 flutter_secure_storage
- [ ] 余额查询API调用成功
- [ ] 交易签名和广播功能实现

**交付物**:
- `app/lib/services/blockchain/xuper_service.dart` - XuperChain服务
- `test/services/blockchain/xuper_service_test.dart` - 单元测试

**实现内容**:
```dart
class XuperService {
  static final XuperService _instance = XuperService._internal();
  factory XuperService() => _instance;
  XuperService._internal();

  final Dio _dio = Dio();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // 获取百度Access Token
  Future<String> getBaiduAccessToken() async {
    final response = await _dio.post(
      'https://aip.baidubce.com/oauth/2.0/token',
      queryParameters: {
        'grant_type': 'client_credentials',
        'client_id': BaiduConfig.apiKey,
        'client_secret': BaiduConfig.secretKey,
      },
    );
    return response.data['access_token'];
  }

  // 生成XuperChain钱包
  Future<Map<String, String>> generateWallet() async {
    final random = Random.secure();
    final privateKeyBytes = List<int>.generate(32, (_) => random.nextInt(256));
    final privateKey = base64Encode(privateKeyBytes);

    final publicKeyHash = sha256.convert(privateKeyBytes).toString();
    final address = 'XC$publicKeyHash'.substring(0, 42);

    await _secureStorage.write(
      key: 'xuper_private_key',
      value: privateKey,
    );

    return {
      'address': address,
      'privateKey': privateKey,
    };
  }

  // 查询余额
  Future<Map<String, double>> getBalance(String address) async {
    final response = await _dio.post(
      '${BaiduConfig.xuperNode}/v1/get_balance',
      data: {
        'bcname': BaiduConfig.chainName,
        'address': address,
      },
    );

    final balances = <String, double>{};
    final bcs = response.data['bcs'] as List;
    for (var bc in bcs) {
      balances[bc['bcname']] = double.parse(bc['balance']);
    }
    return balances;
  }

  // 发送交易
  Future<String> sendTransaction({
    required String fromAddress,
    required String toAddress,
    required double amount,
    required String coinType,
  }) async {
    final privateKey = await _secureStorage.read(key: 'xuper_private_key');
    if (privateKey == null) throw Exception('私钥不存在');

    final txData = {
      'bcname': BaiduConfig.chainName,
      'from': fromAddress,
      'to': toAddress,
      'amount': (amount * 1e8).toInt(),
      'coin_type': coinType,
    };

    final signature = _signTransaction(txData, privateKey);

    final response = await _dio.post(
      '${BaiduConfig.xuperNode}/v1/post_tx',
      data: {...txData, 'signature': signature},
    );

    return response.data['txid'] as String;
  }

  String _signTransaction(Map<String, dynamic> txData, String privateKey) {
    final txJson = jsonEncode(txData);
    final txBytes = utf8.encode(txJson);
    final privateKeyBytes = base64Decode(privateKey);
    final hash = sha256.convert([...txBytes, ...privateKeyBytes]);
    return base64Encode(hash.bytes);
  }
}
```

**相关任务**: WORKFLOW Step 2.1

---

### 功能点 2.2: BaiduNftService NFT服务 ⏳

**验收标准**:
- [ ] BaiduNftService 单例模式实现
- [ ] NFT铸造API调用成功
- [ ] NFT转移API调用成功
- [ ] NFT详情查询API调用成功
- [ ] 用户NFT列表查询API调用成功
- [ ] 错误处理完善

**交付物**:
- `app/lib/services/blockchain/baidu_nft_service.dart` - NFT服务
- `test/services/blockchain/baidu_nft_service_test.dart` - 单元测试

**实现内容**:
```dart
class BaiduNftService {
  static final BaiduNftService _instance = BaiduNftService._internal();
  factory BaiduNftService() => _instance;
  BaiduNftService._internal();

  final Dio _dio = Dio();
  final XuperService _xuperService = XuperService();

  // NFT铸造
  Future<Map<String, dynamic>> mintNft({
    required String name,
    required String description,
    required String imageUrl,
    required Map<String, dynamic> metadata,
    required String ownerAddress,
  }) async {
    final accessToken = await _xuperService.getBaiduAccessToken();

    final response = await _dio.post(
      '${BaiduConfig.nftBaseUrl}/issue',
      queryParameters: {'access_token': accessToken},
      data: {
        'category': 'heritage',
        'chain_type': 'xuper',
        'name': name,
        'description': description,
        'image_url': imageUrl,
        'owner_address': ownerAddress,
        'metadata': metadata,
      },
    );

    if (response.data['error_code'] != null) {
      throw Exception('NFT铸造失败: ${response.data['error_msg']}');
    }

    return {
      'xuper_nft_id': response.data['xuper_nft_id'],
      'token_id': response.data['token_id'],
      'chain_address': response.data['chain_address'],
      'tx_hash': response.data['tx_hash'],
    };
  }

  // NFT转移
  Future<String> transferNft({
    required String nftId,
    required String fromAddress,
    required String toAddress,
  }) async {
    final accessToken = await _xuperService.getBaiduAccessToken();

    final response = await _dio.post(
      '${BaiduConfig.nftBaseUrl}/transfer',
      queryParameters: {'access_token': accessToken},
      data: {
        'xuper_nft_id': nftId,
        'from_address': fromAddress,
        'to_address': toAddress,
      },
    );

    return response.data['tx_hash'];
  }

  // 查询NFT详情
  Future<Map<String, dynamic>> getNftDetail(String nftId) async {
    final accessToken = await _xuperService.getBaiduAccessToken();

    final response = await _dio.get(
      '${BaiduConfig.nftBaseUrl}/detail',
      queryParameters: {
        'access_token': accessToken,
        'xuper_nft_id': nftId,
      },
    );

    return response.data['nft_info'];
  }

  // 查询用户NFT列表
  Future<List<Map<String, dynamic>>> getUserNfts(String address) async {
    final accessToken = await _xuperService.getBaiduAccessToken();

    final response = await _dio.get(
      '${BaiduConfig.nftBaseUrl}/list',
      queryParameters: {
        'access_token': accessToken,
        'owner_address': address,
        'category': 'heritage',
      },
    );

    return List<Map<String, dynamic>>.from(response.data['nft_list']);
  }
}
```

**相关任务**: WORKFLOW Step 2.2

---

### 功能点 2.3: BaiduBosService BOS存储服务 ⏳

**验收标准**:
- [ ] 文件上传到BOS成功
- [ ] 生成公开访问URL
- [ ] 支持图片压缩上传
- [ ] 批量上传支持
- [ ] 上传进度回调

**交付物**:
- `app/lib/services/storage/baidu_bos_service.dart` - BOS服务

**技术要点**:
- 使用百度BOS SDK或直接HTTP上传
- 图片压缩后上传（最大1MB）
- 生成CDN加速URL

---

### 功能点 2.4-2.10: 其他区块链功能 ⏳

- [ ] **2.4**: 交易记录本地缓存（Hive存储）
- [ ] **2.5**: 交易状态查询和确认
- [ ] **2.6**: Gas费用估算
- [ ] **2.7**: 多币种支持（USDT/HRC Token）
- [ ] **2.8**: 交易重发机制（失败重试）
- [ ] **2.9**: 区块链浏览器集成（查看交易详情）
- [ ] **2.10**: 离线签名支持

**交付物**:
- 各功能对应的Service类
- 完整单元测试

---

## 💰 模块3: 稳定币钱包管理 (9个功能点)

**目标**: 钱包创建、导入、备份、转账、收款
**预计时间**: 4-5天
**依赖**: 模块2完成

### 功能点 3.1: 钱包创建和导入 ⏳

**验收标准**:
- [ ] 创建新钱包(生成助记词)
- [ ] 导入钱包(助记词/私钥)
- [ ] 钱包名称自定义
- [ ] 多钱包管理
- [ ] 私钥安全存储

**交付物**:
- `app/lib/features/wallet/presentation/screens/create_wallet_screen.dart`
- `app/lib/features/wallet/presentation/screens/import_wallet_screen.dart`
- `app/lib/features/wallet/domain/usecases/create_wallet_usecase.dart`

**技术要点**:
- BIP39助记词生成
- BIP32/BIP44密钥派生
- 私钥加密存储

---

### 功能点 3.2: 钱包备份和恢复 ⏳

**验收标准**:
- [ ] 助记词备份提示
- [ ] 助记词抄写验证
- [ ] 助记词恢复功能
- [ ] 备份警告提示
- [ ] iCloud/Google Drive备份（可选）

**交付物**:
- `app/lib/features/wallet/presentation/screens/backup_wallet_screen.dart`
- `app/lib/features/wallet/presentation/screens/restore_wallet_screen.dart`

---

### 功能点 3.3: 资产总览 ⏳

**验收标准**:
- [ ] 总资产显示（USDT等值）
- [ ] 各币种余额展示
- [ ] 24小时涨跌幅
- [ ] 实时汇率更新
- [ ] 资产分布饼图

**交付物**:
- `app/lib/features/wallet/presentation/screens/wallet_overview_screen.dart`
- `app/lib/features/wallet/presentation/widgets/asset_summary_card.dart`

**UI设计**:
```
┌─────────────────────────────────┐
│   总资产                         │
│   ¥ 12,345.67                   │
│   ≈ 1,234.56 USDT              │
│                                 │
│   今日收益 +123.45 (+2.5%) ↑    │
├─────────────────────────────────┤
│   📊 资产分布                    │
│   ● USDT  60%  ¥7,407.40       │
│   ● 苏绣币 30%  ¥3,703.70       │
│   ● 古琴币 10%  ¥1,234.57       │
└─────────────────────────────────┘
```

---

### 功能点 3.4: 转账功能 ⏳

**验收标准**:
- [ ] 扫码转账（QR Code）
- [ ] 地址簿管理
- [ ] 转账金额验证
- [ ] Gas费用显示
- [ ] 转账确认Dialog
- [ ] 支付密码验证
- [ ] 转账结果通知

**交付物**:
- `app/lib/features/wallet/presentation/screens/transfer_screen.dart`
- `app/lib/features/wallet/presentation/widgets/qr_scanner.dart`
- `app/lib/features/wallet/domain/usecases/send_transaction_usecase.dart`

**流程**:
```
输入收款地址 → 输入金额 → 预览手续费 → 输入支付密码 → 签名交易 → 广播交易 → 等待确认 → 完成
```

---

### 功能点 3.5: 收款功能 ⏳

**验收标准**:
- [ ] 收款地址QR Code生成
- [ ] 收款金额设置
- [ ] 地址复制功能
- [ ] 收款记录保存
- [ ] 分享收款二维码

**交付物**:
- `app/lib/features/wallet/presentation/screens/receive_screen.dart`
- `app/lib/features/wallet/presentation/widgets/qr_code_generator.dart`

---

### 功能点 3.6: 交易历史 ⏳

**验收标准**:
- [ ] 交易记录列表（分页加载）
- [ ] 交易类型筛选（转入/转出/兑换/NFT）
- [ ] 交易状态显示（待确认/成功/失败）
- [ ] 交易详情查看
- [ ] 区块链浏览器跳转
- [ ] 导出交易记录

**交付物**:
- `app/lib/features/wallet/presentation/screens/transaction_history_screen.dart`
- `app/lib/features/wallet/presentation/screens/transaction_detail_screen.dart`

---

### 功能点 3.7-3.9: 其他钱包功能 ⏳

- [ ] **3.7**: 地址簿管理（添加/编辑/删除常用地址）
- [ ] **3.8**: 多币种兑换（苏绣币 ↔ USDT）
- [ ] **3.9**: 钱包安全设置（修改密码/指纹/Face ID）

**交付物**:
- 各功能对应的Screen和Widget
- 业务逻辑UseCase

---

## 🎨 模块4: 非遗资产数字化 (12个功能点)

**目标**: 作品上传、AI评估、数字证书、NFT铸造
**预计时间**: 5-6天
**依赖**: 模块2、模块3完成

### 功能点 4.1: 资产上传表单 ⏳

**验收标准**:
- [ ] 作品信息表单完整 (名称/分类/描述)
- [ ] 图片上传功能正常 (最多9张)
- [ ] 图片压缩和预览
- [ ] 表单验证正确
- [ ] 草稿保存功能
- [ ] 导航到评估页面

**交付物**:
- `app/lib/features/digitization/presentation/screens/asset_upload_screen.dart`
- `app/lib/features/digitization/presentation/widgets/image_picker_grid.dart`

**实现内容**:
```dart
class AssetUploadScreen extends StatefulWidget {
  const AssetUploadScreen({super.key});

  @override
  State<AssetUploadScreen> createState() => _AssetUploadScreenState();
}

class _AssetUploadScreenState extends State<AssetUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = '苏绣';
  List<XFile> _images = [];

  final List<String> _categories = ['苏绣', '古琴', '景泰蓝', '木雕', '陶瓷'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('非遗作品数字化')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 作品名称
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '作品名称',
                hintText: '请输入作品名称',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入作品名称';
                }
                return null;
              },
            ),

            // 作品分类
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: '作品分类'),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCategory = value!);
              },
            ),

            // 作品描述
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: '作品描述',
                hintText: '请详细描述作品的文化背景、制作工艺等',
              ),
              maxLines: 5,
            ),

            // 图片上传
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('作品图片', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('最多可上传9张图片', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 16),
                    _buildImageGrid(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 提交按钮
            ElevatedButton(
              onPressed: _submitAsset,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('下一步：AI文化价值评估'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitAsset() async {
    if (_formKey.currentState!.validate()) {
      if (_images.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请至少上传一张作品图片')),
        );
        return;
      }

      Navigator.pushNamed(
        context,
        '/asset/evaluation',
        arguments: {
          'name': _nameController.text,
          'category': _selectedCategory,
          'description': _descriptionController.text,
          'images': _images,
        },
      );
    }
  }
}
```

**相关任务**: WORKFLOW Step 3.1

---

### 功能点 4.2: AI文化价值评估 ⏳

**验收标准**:
- [ ] 调用百度AI评估API
- [ ] 显示评估进度（Loading动画）
- [ ] 文化价值评分展示
- [ ] 艺术价值评分展示
- [ ] 市场价值估算
- [ ] 评估报告生成
- [ ] 导航到证书页面

**交付物**:
- `app/lib/features/digitization/presentation/screens/ai_evaluation_screen.dart`
- `app/lib/features/digitization/domain/usecases/evaluate_asset_usecase.dart`
- `app/lib/services/ai/baidu_ai_service.dart`

**API调用**:
```dart
class BaiduAiService {
  Future<EvaluationResult> evaluateHeritage({
    required String name,
    required String description,
    required String category,
    required List<String> imageUrls,
  }) async {
    final accessToken = await getBaiduAccessToken();

    final response = await _dio.post(
      'https://aip.baidubce.com/rpc/2.0/ai_heritage/evaluate',
      queryParameters: {'access_token': accessToken},
      data: {
        'name': name,
        'description': description,
        'category': category,
        'images': imageUrls,
      },
    );

    return EvaluationResult.fromJson(response.data);
  }
}
```

---

### 功能点 4.3: 数字证书生成 ⏳

**验收标准**:
- [ ] 数字证书模板设计
- [ ] 作品信息展示
- [ ] AI评估结果显示
- [ ] 证书预览功能
- [ ] 证书PDF导出
- [ ] 导航到上链页面

**交付物**:
- `app/lib/features/digitization/presentation/screens/certificate_screen.dart`
- `app/lib/features/digitization/presentation/widgets/certificate_template.dart`

---

### 功能点 4.4: NFT铸造流程 ⏳

**验收标准**:
- [ ] 上传图片到BOS
- [ ] 生成NFT元数据
- [ ] 调用NFT铸造API
- [ ] 显示铸造进度
- [ ] 铸造成功提示
- [ ] 显示TokenID和交易Hash
- [ ] 导航到NFT详情页

**交付物**:
- `app/lib/features/digitization/presentation/screens/minting_screen.dart`
- `app/lib/features/digitization/domain/usecases/mint_nft_usecase.dart`

**流程**:
```
1. 上传图片到BOS → 获取图片URL
2. 构建NFT元数据 → JSON格式
3. 调用百度NFT API → 铸造NFT
4. 等待交易确认 → 获取TokenID
5. 保存NFT信息到本地
6. 跳转到NFT详情页
```

---

### 功能点 4.5-4.12: 其他数字化功能 ⏳

- [ ] **4.5**: 作品分类管理（预设分类+自定义分类）
- [ ] **4.6**: 历史文化背景填写（富文本编辑器）
- [ ] **4.7**: 工艺参数记录（材质/尺寸/技法等）
- [ ] **4.8**: 传承人信息关联
- [ ] **4.9**: 版权声明和授权设置
- [ ] **4.10**: 上链费用展示和支付
- [ ] **4.11**: 上链进度追踪
- [ ] **4.12**: 上链完成页面（展示证书和NFT信息）

**交付物**:
- 各功能对应的Screen、Widget和UseCase

---

## 🛍️ 模块5: NFT交易市场 (8个功能点)

**目标**: NFT列表、详情、购买、出售、拍卖
**预计时间**: 4-5天
**依赖**: 模块2、模块4完成

### 功能点 5.1: NFT市场列表页 ⏳

**验收标准**:
- [ ] 瀑布流或网格布局展示NFT
- [ ] 图片懒加载
- [ ] 下拉刷新
- [ ] 搜索和筛选功能（分类/价格区间/排序）
- [ ] 点击跳转详情页
- [ ] 性能流畅 (60fps)

**交付物**:
- `app/lib/features/nft_market/presentation/screens/nft_market_screen.dart`
- `app/lib/features/nft_market/presentation/widgets/nft_grid_item.dart`

**UI布局**:
```
┌──────────┬──────────┐
│ NFT1     │ NFT2     │
│ 图片     │ 图片     │
│ 名称     │ 名称     │
│ 价格     │ 价格     │
└──────────┴──────────┘
┌──────────┬──────────┐
│ NFT3     │ NFT4     │
│ 图片     │ 图片     │
│ 名称     │ 名称     │
│ 价格     │ 价格     │
└──────────┴──────────┘
```

---

### 功能点 5.2: NFT详情页 ⏳

**验收标准**:
- [ ] 高清图片展示（支持缩放）
- [ ] NFT基本信息（名称/描述/TokenID）
- [ ] 文化价值评估报告查看
- [ ] 所有权历史展示
- [ ] 当前价格和卖家信息
- [ ] 购买/出价按钮
- [ ] 分享功能

**交付物**:
- `app/lib/features/nft_market/presentation/screens/nft_detail_screen.dart`
- `app/lib/features/nft_market/presentation/widgets/nft_info_card.dart`
- `app/lib/features/nft_market/presentation/widgets/ownership_history.dart`

---

### 功能点 5.3: NFT购买流程 ⏳

**验收标准**:
- [ ] 确认购买Dialog
- [ ] 余额检查
- [ ] 手续费计算（20%注入基金）
- [ ] 调用智能合约锁定资产
- [ ] 扣除稳定币
- [ ] 转移NFT所有权（调用百度NFT API）
- [ ] 记录交易到本地
- [ ] 购买成功提示

**交付物**:
- `app/lib/features/nft_market/domain/usecases/purchase_nft_usecase.dart`
- `app/lib/features/nft_market/presentation/screens/purchase_confirm_screen.dart`

**流程**:
```
1. 用户点击购买 → 显示确认Dialog
2. 检查余额 → 余额不足提示充值
3. 锁定NFT资产 → 防止重复购买
4. 扣除稳定币 → 计算手续费（20%）
5. 转移NFT所有权 → 调用百度NFT API
6. 解锁资产 → 更新NFT状态
7. 记录交易 → 保存到本地和区块链
8. 通知买卖双方 → 推送消息
```

---

### 功能点 5.4: NFT出售功能 ⏳

**验收标准**:
- [ ] 我的NFT列表
- [ ] 选择出售NFT
- [ ] 设置出售价格
- [ ] 上架确认
- [ ] 下架功能
- [ ] 出售记录查看

**交付物**:
- `app/lib/features/nft_market/presentation/screens/sell_nft_screen.dart`
- `app/lib/features/nft_market/domain/usecases/list_nft_for_sale_usecase.dart`

---

### 功能点 5.5-5.8: 其他市场功能 ⏳

- [ ] **5.5**: NFT拍卖系统（起拍价/加价幅度/拍卖时长）
- [ ] **5.6**: 出价记录和实时更新
- [ ] **5.7**: NFT收藏功能（加入心愿单）
- [ ] **5.8**: 交易历史和统计（成交量/交易额趋势）

**交付物**:
- 各功能对应的Screen、Widget和UseCase

---

## 🏦 模块6: HRC传承基金管理 (6个功能点)

**目标**: 基金池展示、资助项目、申请管理
**预计时间**: 3-4天
**依赖**: 模块2、模块3完成

### 功能点 6.1: 基金池概览 ⏳

**验收标准**:
- [ ] 基金池总额展示（渐变背景卡片）
- [ ] 已分配金额统计
- [ ] 收益来源分析图表 (fl_chart)
- [ ] 资助项目列表（分页）
- [ ] 基金增长趋势图

**交付物**:
- `app/lib/features/foundation/presentation/screens/fund_overview_screen.dart`
- `app/lib/features/foundation/presentation/widgets/fund_summary_card.dart`
- `app/lib/features/foundation/presentation/widgets/revenue_chart.dart`

**UI设计**:
```
┌─────────────────────────────────┐
│   HRC传承基金池                  │
│   ¥ 1,234,567.89               │
│   (来自NFT交易手续费20%)         │
│                                 │
│   已资助项目: 25个               │
│   受益传承人: 156人              │
├─────────────────────────────────┤
│   📊 收益来源分析                │
│   [饼图: NFT交易60% / 捐赠40%]  │
├─────────────────────────────────┤
│   📋 最新资助项目                │
│   ● 苏绣技艺传承培训  ¥50,000   │
│   ● 古琴修复工程      ¥30,000   │
└─────────────────────────────────┘
```

---

### 功能点 6.2: 资助项目申请 ⏳

**验收标准**:
- [ ] 项目信息表单（项目名称/描述/预算）
- [ ] 预期成果描述
- [ ] 资金使用计划
- [ ] 支持文件上传（项目方案PDF）
- [ ] 提交申请
- [ ] 申请状态查看

**交付物**:
- `app/lib/features/foundation/presentation/screens/project_application_screen.dart`
- `app/lib/features/foundation/domain/usecases/submit_application_usecase.dart`

---

### 功能点 6.3-6.6: 其他基金功能 ⏳

- [ ] **6.3**: 项目审核流程（待审核/已批准/已拒绝）
- [ ] **6.4**: 资金分配和拨付记录
- [ ] **6.5**: 项目进度跟踪和报告
- [ ] **6.6**: 慈善捐赠功能（用户主动捐赠到基金池）

**交付物**:
- 各功能对应的Screen和UseCase

---

## 🧪 模块7: 测试和优化 (4个功能点)

**目标**: 单元测试、集成测试、性能优化、文档完善
**预计时间**: 4-5天
**依赖**: 所有功能模块完成

### 功能点 7.1: 单元测试覆盖 ⏳

**验收标准**:
- [ ] 核心业务逻辑测试覆盖率 ≥80%
- [ ] 所有UseCase单元测试
- [ ] 所有Service单元测试
- [ ] Provider状态管理测试
- [ ] 测试报告生成

**交付物**:
- `test/features/**/domain/usecases/*_test.dart`
- `test/services/*_test.dart`
- `test/providers/*_test.dart`
- 测试覆盖率报告

**执行命令**:
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

---

### 功能点 7.2: 集成测试 ⏳

**验收标准**:
- [ ] 完整用户流程测试（注册→创建钱包→购买NFT）
- [ ] 百度XuperChain交易测试
- [ ] NFT铸造和转移测试
- [ ] 钱包功能测试
- [ ] 基金管理测试
- [ ] 所有集成测试通过

**交付物**:
- `test_driver/app_test.dart` - 主集成测试
- `test_driver/blockchain_test.dart` - 区块链集成测试
- `test_driver/nft_test.dart` - NFT功能测试

---

### 功能点 7.3: 性能优化 ⏳

**验收标准**:
- [ ] 应用包大小 < 50MB
- [ ] 内存占用峰值 < 200MB
- [ ] 冷启动时间 < 3秒
- [ ] 页面切换 60fps
- [ ] 列表滚动流畅（60fps）
- [ ] 图片加载优化（懒加载+缓存）
- [ ] Flutter DevTools性能分析通过
- [ ] 无内存泄漏

**优化项目**:
- 使用const构造函数
- Provider Selector优化
- 图片内存缓存限制
- 列表分页加载
- 延迟加载非关键组件

**执行命令**:
```bash
flutter run --profile
flutter build apk --analyze-size
```

---

### 功能点 7.4: 文档完善 ⏳

**验收标准**:
- [ ] README.md包含项目简介和快速开始
- [ ] API文档完整（百度XuperChain/NFT/BOS集成说明）
- [ ] 架构设计文档
- [ ] 部署文档
- [ ] 用户使用手册

**交付物**:
- `README.md` - 项目说明
- `docs/API_INTEGRATION.md` - 百度API集成文档
- `docs/ARCHITECTURE.md` - 架构设计
- `docs/DEPLOYMENT.md` - 部署指南
- `docs/USER_MANUAL.md` - 用户手册

---

## 📋 快速开发检查清单

### 每日开发流程
```bash
# 1. 启动开发
flutter run

# 2. 开发功能点 (参考本文档)

# 3. 运行测试
flutter test

# 4. 代码检查
flutter analyze

# 5. 代码格式化
flutter format lib/

# 6. Git提交
git add .
git commit -m "feat: 实现XXX功能 (功能点X.Y)"
git push
```

### 验收检查
每个功能点完成后,确保:
- ✅ 验收标准全部满足
- ✅ 单元测试通过
- ✅ Widget测试通过（如适用）
- ✅ flutter analyze无警告
- ✅ 代码已格式化
- ✅ Git已提交
- ✅ 文档已更新

---

## 📊 质量指标

| 指标 | 目标 | 当前 | 状态 |
|------|------|------|------|
| **单元测试覆盖率** | ≥80% | 0% | ⏳ |
| **Widget测试覆盖率** | ≥60% | 0% | ⏳ |
| **集成测试数量** | ≥10个 | 0 | ⏳ |
| **Lint警告数量** | 0 | 0 | ✅ |
| **应用包大小** | <50MB | - | ⏳ |
| **冷启动时间** | <3s | - | ⏳ |
| **内存占用** | <200MB | - | ⏳ |

---

## 🔗 相关文档链接

- **需求文档**: [requirements.md](./requirements.md) - 完整功能需求和验收标准
- **技术设计**: [design.md](./design.md) - 架构设计和技术方案
- **任务分解**: [tasks.md](./tasks.md) - 详细任务分解
- **实施工作流程**: [IMPLEMENTATION_WORKFLOW.md](./IMPLEMENTATION_WORKFLOW.md) - 12周实施计划

---

**最后更新**: 2025-10-02
**维护人**: HRC Platform Team
