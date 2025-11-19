# HRC平台优化 - 实施工作流程

> **项目**: HRC非遗通平台 - 系统性优化升级
> **生成时间**: 2025-10-02
> **工作流程版本**: v1.0
> **基于文档**: requirements.md, design.md, tasks.md

---

## 📋 工作流程概览

### 项目信息
- **技术栈**: Flutter ≥3.9.0, Dart ≥3.0.0, Node.js 18+, PostgreSQL 14+
- **架构模式**: Clean Architecture + Provider状态管理 + 百度超级链集成
- **开发模式**: 分阶段迭代开发 (Phase-Driven Development)
- **总周期**: 12周 (3个Phase × 4周)
- **区块链**: 百度超级链 (成本节省99.3%, TPS 8000+)

### 核心架构
```
├── 🏗️ Presentation Layer: Screens + Widgets (Material Design 3)
├── 🔄 Business Logic Layer: Providers + Use Cases
├── 📦 Data Layer: Repositories + Remote/Local DataSources
└── ⛓️ Blockchain Layer: 百度超级链 + 百度NFT API + BOS存储
```

### 主要功能模块
1. **UI/UX 现代化改造** - Material Design 3, 深色模式, 响应式布局
2. **非遗资产数字化** - 百度AI评估 + 百度NFT铸造 + BOS存储
3. **稳定币钱包管理** - 百度超级链钱包 + 多币种管理 + 安全存储
4. **NFT交易市场** - 交易市场 + 拍卖系统 + 交易历史
5. **传承基金管理** - 基金池管理 + 项目申请 + 资金分配
6. **区块链集成** - 百度超级链SDK + NFT API + 链上链下同步

---

## 🎯 Phase 0: 项目初始化和环境配置 (Week 0)

### Step 0.1: 开发环境配置
**优先级**: 🔴 Critical
**依赖**: 无

**执行步骤**:
```bash
# 1. 验证Flutter环境
flutter doctor -v
# 确认: Flutter ≥3.9.0, Dart ≥3.0.0

# 2. 检查项目结构
cd D:\project\java\aicoding\hrcapp
ls -la app/  # 确认现有app目录

# 3. 安装Flutter依赖
cd app
flutter pub get
```

**验收标准**:
- [ ] Flutter SDK ≥3.9.0 已安装
- [ ] Dart SDK ≥3.0.0 已安装
- [ ] Android Studio 或 VS Code 配置完成
- [ ] 现有app/项目可成功运行

---

### Step 0.2: 百度超级链账号配置
**优先级**: 🔴 Critical
**依赖**: Step 0.1

**执行步骤**:
```bash
# 1. 创建百度云账号配置文件
# 文件: app/lib/config/baidu_config.dart

class BaiduConfig {
  // 百度AI开放平台认证
  static const String apiKey = 'YOUR_BAIDU_API_KEY';
  static const String secretKey = 'YOUR_BAIDU_SECRET_KEY';

  // 百度超级链节点
  static const String xuperNode = 'https://xuper.baidu.com';
  static const String chainName = 'xuper';

  // 百度BOS云存储
  static const String bosBucket = 'hrc-heritage-assets';
  static const String bosEndpoint = 'https://hrc-heritage-assets.bj.bcebos.com';

  // 百度NFT API
  static const String nftBaseUrl = 'https://aip.baidubce.com/rpc/2.0/smartapp/nft';
}
```

**验收标准**:
- [ ] 百度云账号已注册
- [ ] 百度AI开放平台 API Key 和 Secret Key 已获取
- [ ] 百度BOS Bucket (hrc-heritage-assets) 已创建
- [ ] 百度NFT API 服务已开通
- [ ] 配置文件创建并添加到 .gitignore

---

### Step 0.3: 更新项目依赖
**优先级**: 🔴 Critical
**依赖**: Step 0.2

**文件**: `app/pubspec.yaml`

**新增依赖**:
```yaml
dependencies:
  flutter:
    sdk: flutter

  # 现有依赖 (保持)
  provider: ^6.1.2
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.10
  image_picker: ^1.0.7
  fl_chart: ^0.68.0

  # 新增依赖
  # 路由管理
  go_router: ^10.0.0

  # 本地存储
  hive: ^3.0.0
  hive_flutter: ^1.1.0

  # 网络请求
  dio: ^5.0.0
  retrofit: ^4.0.0
  json_annotation: ^4.8.0

  # 安全存储 (百度超级链私钥)
  flutter_secure_storage: ^9.0.0

  # 加密 (百度超级链密钥生成)
  crypto: ^3.0.3

  # UI增强
  shimmer: ^3.0.0
  pull_to_refresh: ^2.0.0
  fl_toast: ^3.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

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

**验收标准**:
- [ ] pubspec.yaml 更新完成
- [ ] flutter pub get 执行成功
- [ ] 所有依赖无冲突
- [ ] build_runner 代码生成成功

---

## 🎨 Phase 1: 核心基础功能 (Week 1-4)

### Week 1: UI/UX 现代化改造

#### Step 1.1: Material Design 3 主题系统
**优先级**: 🔴 Critical
**依赖**: Phase 0 完成

**文件**: `app/lib/theme/app_theme.dart`

**实现内容**:
```dart
import 'package:flutter/material.dart';

class AppTheme {
  // 主色调 - 文化蓝
  static const Color primary = Color(0xFF1890FF);
  static const Color primaryLight = Color(0xFF40A9FF);
  static const Color primaryDark = Color(0xFF096DD9);

  // 辅助色 - 传承金
  static const Color secondary = Color(0xFFD4AF37);
  static const Color secondaryLight = Color(0xFFFFD700);
  static const Color secondaryDark = Color(0xFFB8860B);

  // 功能色
  static const Color success = Color(0xFF52C41A);
  static const Color warning = Color(0xFFFAAD14);
  static const Color error = Color(0xFFF5222D);
  static const Color info = Color(0xFF1890FF);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      primary: primary,
      secondary: secondary,
      error: error,
    ),

    // AppBar主题
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF262626),
      titleTextStyle: TextStyle(
        color: Color(0xFF262626),
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),

    // Card主题
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),

    // NavigationBar主题
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      indicatorColor: primary.withOpacity(0.1),
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: primary,
          );
        }
        return const TextStyle(
          fontSize: 12,
          color: Color(0xFF8C8C8C),
        );
      }),
    ),

    // ElevatedButton主题 (渐变色)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
      primary: primaryLight,
      secondary: secondaryLight,
      error: error,
    ),

    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Color(0xFF1F1F1F),
      foregroundColor: Colors.white,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),

    cardTheme: CardTheme(
      elevation: 2,
      color: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
  );
}
```

**验收标准**:
- [ ] AppTheme.lightTheme 完整配置
- [ ] AppTheme.darkTheme 完整配置
- [ ] 使用 Material Design 3
- [ ] 主色调符合品牌色 (#1890FF)
- [ ] 渐变色按钮效果实现

---

#### Step 1.2: 主题切换Provider
**优先级**: 🔴 Critical
**依赖**: Step 1.1

**文件**: `app/lib/providers/theme_provider.dart`

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

**验收标准**:
- [ ] ThemeProvider 继承 ChangeNotifier
- [ ] 支持 system/light/dark 三种模式
- [ ] 主题持久化到 SharedPreferences
- [ ] 应用启动自动加载主题

---

### Week 2: 百度超级链钱包基础

#### Step 2.1: 百度超级链SDK封装
**优先级**: 🔴 Critical
**依赖**: Step 0.3

**文件**: `app/lib/services/blockchain/xuper_service.dart`

**实现内容**:
```dart
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../config/baidu_config.dart';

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

  // 生成百度超级链钱包地址
  Future<Map<String, String>> generateWallet() async {
    // 生成私钥 (256位)
    final random = Random.secure();
    final privateKeyBytes = List<int>.generate(32, (_) => random.nextInt(256));
    final privateKey = base64Encode(privateKeyBytes);

    // 生成公钥和地址 (简化版本，实际应使用百度超级链SDK)
    final publicKeyHash = sha256.convert(privateKeyBytes).toString();
    final address = 'XC$publicKeyHash'.substring(0, 42); // 百度超级链地址格式

    // 加密存储私钥
    await _secureStorage.write(
      key: 'xuper_private_key',
      value: privateKey,
    );

    return {
      'address': address,
      'privateKey': privateKey,
    };
  }

  // 查询百度超级链余额
  Future<Map<String, double>> getBalance(String address) async {
    try {
      // 调用百度超级链API查询余额
      final response = await _dio.post(
        '${BaiduConfig.xuperNode}/v1/get_balance',
        data: {
          'bcname': BaiduConfig.chainName,
          'address': address,
        },
      );

      // 解析余额数据
      final balances = <String, double>{};
      final bcs = response.data['bcs'] as List;
      for (var bc in bcs) {
        balances[bc['bcname']] = double.parse(bc['balance']);
      }

      return balances;
    } catch (e) {
      print('查询余额失败: $e');
      return {};
    }
  }

  // 发送交易到百度超级链
  Future<String> sendTransaction({
    required String fromAddress,
    required String toAddress,
    required double amount,
    required String coinType,
  }) async {
    try {
      // 获取私钥
      final privateKey = await _secureStorage.read(key: 'xuper_private_key');
      if (privateKey == null) {
        throw Exception('私钥不存在');
      }

      // 构造交易 (简化版本)
      final txData = {
        'bcname': BaiduConfig.chainName,
        'from': fromAddress,
        'to': toAddress,
        'amount': (amount * 1e8).toInt(), // 转换为最小单位
        'coin_type': coinType,
      };

      // 签名交易
      final signature = _signTransaction(txData, privateKey);

      // 广播交易到百度超级链
      final response = await _dio.post(
        '${BaiduConfig.xuperNode}/v1/post_tx',
        data: {
          ...txData,
          'signature': signature,
        },
      );

      return response.data['txid'] as String;
    } catch (e) {
      print('发送交易失败: $e');
      throw Exception('交易失败: $e');
    }
  }

  // 签名交易 (简化实现)
  String _signTransaction(Map<String, dynamic> txData, String privateKey) {
    final txJson = jsonEncode(txData);
    final txBytes = utf8.encode(txJson);
    final privateKeyBytes = base64Decode(privateKey);

    // 实际应使用 ECDSA 签名
    final hash = sha256.convert([...txBytes, ...privateKeyBytes]);
    return base64Encode(hash.bytes);
  }
}
```

**验收标准**:
- [ ] XuperService 单例模式实现
- [ ] 百度Access Token 获取成功
- [ ] 钱包地址生成成功 (XC开头)
- [ ] 私钥 AES-256 加密存储到 flutter_secure_storage
- [ ] 余额查询API调用成功
- [ ] 交易签名和广播功能实现

---

#### Step 2.2: 百度NFT API封装
**优先级**: 🔴 Critical
**依赖**: Step 2.1

**文件**: `app/lib/services/blockchain/baidu_nft_service.dart`

**实现内容**:
```dart
import 'package:dio/dio.dart';
import '../config/baidu_config.dart';
import 'xuper_service.dart';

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
    try {
      // 获取百度Access Token
      final accessToken = await _xuperService.getBaiduAccessToken();

      // 调用百度NFT铸造API
      final response = await _dio.post(
        '${BaiduConfig.nftBaseUrl}/issue',
        queryParameters: {
          'access_token': accessToken,
        },
        data: {
          'category': 'heritage', // 非遗类别
          'chain_type': 'xuper',  // 百度超级链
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
    } catch (e) {
      print('NFT铸造失败: $e');
      throw Exception('NFT铸造失败: $e');
    }
  }

  // NFT转移
  Future<String> transferNft({
    required String nftId,
    required String fromAddress,
    required String toAddress,
  }) async {
    try {
      final accessToken = await _xuperService.getBaiduAccessToken();

      final response = await _dio.post(
        '${BaiduConfig.nftBaseUrl}/transfer',
        queryParameters: {
          'access_token': accessToken,
        },
        data: {
          'xuper_nft_id': nftId,
          'from_address': fromAddress,
          'to_address': toAddress,
        },
      );

      if (response.data['error_code'] != null) {
        throw Exception('NFT转移失败: ${response.data['error_msg']}');
      }

      return response.data['tx_hash'];
    } catch (e) {
      print('NFT转移失败: $e');
      throw Exception('NFT转移失败: $e');
    }
  }

  // 查询NFT详情
  Future<Map<String, dynamic>> getNftDetail(String nftId) async {
    try {
      final accessToken = await _xuperService.getBaiduAccessToken();

      final response = await _dio.get(
        '${BaiduConfig.nftBaseUrl}/detail',
        queryParameters: {
          'access_token': accessToken,
          'xuper_nft_id': nftId,
        },
      );

      if (response.data['error_code'] != null) {
        throw Exception('查询NFT失败: ${response.data['error_msg']}');
      }

      return response.data['nft_info'];
    } catch (e) {
      print('查询NFT失败: $e');
      throw Exception('查询NFT失败: $e');
    }
  }

  // 查询用户NFT列表
  Future<List<Map<String, dynamic>>> getUserNfts(String address) async {
    try {
      final accessToken = await _xuperService.getBaiduAccessToken();

      final response = await _dio.get(
        '${BaiduConfig.nftBaseUrl}/list',
        queryParameters: {
          'access_token': accessToken,
          'owner_address': address,
          'category': 'heritage',
        },
      );

      if (response.data['error_code'] != null) {
        throw Exception('查询NFT列表失败: ${response.data['error_msg']}');
      }

      return List<Map<String, dynamic>>.from(response.data['nft_list']);
    } catch (e) {
      print('查询NFT列表失败: $e');
      return [];
    }
  }
}
```

**验收标准**:
- [ ] BaiduNftService 单例模式实现
- [ ] NFT铸造API调用成功
- [ ] NFT转移API调用成功
- [ ] NFT详情查询API调用成功
- [ ] 用户NFT列表查询API调用成功
- [ ] 错误处理完善

---

### Week 3: 非遗资产数字化功能

#### Step 3.1: 资产上传表单
**优先级**: 🔴 Critical
**依赖**: Step 2.2

**文件**: `app/lib/screens/asset/asset_upload_screen.dart`

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/asset_provider.dart';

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
  Map<String, String> _craftParams = {};
  String _historicalBackground = '';

  final List<String> _categories = ['苏绣', '古琴', '景泰蓝', '木雕', '陶瓷'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('非遗作品数字化'),
      ),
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
            const SizedBox(height: 16),

            // 作品分类
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: '作品分类',
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // 作品描述
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: '作品描述',
                hintText: '请详细描述作品的文化背景、制作工艺等',
              ),
              maxLines: 5,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入作品描述';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 图片上传
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '作品图片',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '最多可上传9张图片',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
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

  Widget _buildImageGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _images.length + (_images.length < 9 ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _images.length) {
          return _buildAddImageButton();
        }
        return _buildImageItem(_images[index], index);
      },
    );
  }

  Widget _buildAddImageButton() {
    return InkWell(
      onTap: _pickImages,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey),
      ),
    );
  }

  Widget _buildImageItem(XFile image, int index) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            image.path,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: InkWell(
            onTap: () {
              setState(() {
                _images.removeAt(index);
              });
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();

    setState(() {
      if (_images.length + images.length <= 9) {
        _images.addAll(images);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('最多只能上传9张图片')),
        );
      }
    });
  }

  Future<void> _submitAsset() async {
    if (_formKey.currentState!.validate()) {
      if (_images.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请至少上传一张作品图片')),
        );
        return;
      }

      // 导航到AI评估页面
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

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
```

**验收标准**:
- [ ] 作品信息表单完整 (名称/分类/描述)
- [ ] 图片上传功能正常 (最多9张)
- [ ] 表单验证正确
- [ ] 导航到评估页面

---

## 📊 Phase 2: 交易和市场功能 (Week 5-8)

### Week 5: NFT交易市场

#### Step 5.1: NFT市场列表页
**优先级**: 🔴 Critical
**依赖**: Week 3 完成

**文件**: `app/lib/screens/market/nft_market_screen.dart`

**功能要求**:
- 瀑布流或网格布局展示NFT
- 图片懒加载
- 下拉刷新
- 搜索和筛选功能
- 点击跳转详情页

**验收标准**:
- [ ] NFT列表展示正常
- [ ] 图片懒加载实现
- [ ] 下拉刷新功能正常
- [ ] 搜索筛选正常
- [ ] 性能流畅 (60fps)

---

#### Step 5.2: NFT详情页
**优先级**: 🔴 Critical
**依赖**: Step 5.1

**文件**: `app/lib/screens/market/nft_detail_screen.dart`

**功能要求**:
- 高清图片展示
- 文化价值评估报告
- 所有权历史
- 当前价格和卖家信息
- 购买按钮

**验收标准**:
- [ ] NFT详情完整展示
- [ ] 评估报告可查看
- [ ] 所有权历史显示
- [ ] 购买功能正常

---

### Week 6: 交易功能实现

#### Step 6.1: 购买流程
**优先级**: 🔴 Critical
**依赖**: Step 5.2

**功能要求**:
- 确认购买Dialog
- 余额检查
- 调用智能合约锁定资产
- 扣除稳定币
- 转移NFT所有权
- 记录手续费 (20%注入基金)

**验收标准**:
- [ ] 购买确认Dialog显示
- [ ] 余额验证正确
- [ ] 交易成功执行
- [ ] NFT所有权转移
- [ ] 手续费正确分配

---

## 🏦 Phase 3: 高级功能 (Week 9-12)

### Week 9-10: 传承基金管理

#### Step 9.1: 基金池展示
**优先级**: 🟡 Important
**依赖**: Week 6 完成

**文件**: `app/lib/screens/fund/fund_overview_screen.dart`

**功能要求**:
- 基金池总额展示
- 已分配金额统计
- 收益来源分析图表 (fl_chart)
- 资助项目列表

**验收标准**:
- [ ] 基金数据展示正确
- [ ] 图表可视化清晰
- [ ] 项目列表加载正常

---

#### Step 9.2: 项目申请
**优先级**: 🟡 Important
**依赖**: Step 9.1

**文件**: `app/lib/screens/fund/project_application_screen.dart`

**功能要求**:
- 项目信息表单
- 预算计划
- 预期成果描述
- 提交申请

**验收标准**:
- [ ] 申请表单完整
- [ ] 表单验证正确
- [ ] 提交成功

---

### Week 11-12: 测试和优化

#### Step 11.1: 性能优化
**优先级**: 🔴 Critical
**依赖**: 所有功能完成

**优化项目**:
- 应用包大小 < 50MB
- 内存占用峰值 < 200MB
- 冷启动时间 < 3秒
- 页面切换 60fps
- 列表滚动流畅

**验收标准**:
- [ ] 所有性能指标达标
- [ ] Flutter DevTools性能分析通过
- [ ] 无内存泄漏

---

#### Step 11.2: 集成测试
**优先级**: 🔴 Critical
**依赖**: Step 11.1

**测试覆盖**:
- 完整用户流程测试
- 百度超级链交易测试
- NFT铸造和转移测试
- 钱包功能测试
- 基金管理测试

**验收标准**:
- [ ] 核心业务逻辑测试覆盖率 ≥80%
- [ ] 所有集成测试通过
- [ ] 百度API调用测试通过

---

## 📋 开发检查清单

### 每日开发流程
```bash
# 1. 启动开发
flutter run

# 2. 运行测试
flutter test

# 3. 代码检查
flutter analyze

# 4. 代码格式化
flutter format lib/

# 5. Git提交
git add .
git commit -m "feat: 实现XXX功能 (Week X)"
git push
```

### 功能点完成检查
- [ ] 代码实现完成
- [ ] 单元测试通过
- [ ] Widget测试通过
- [ ] flutter analyze无警告
- [ ] 代码已格式化
- [ ] Git已提交
- [ ] 文档已更新

---

## 🎯 里程碑验收

### Milestone 1: Phase 1完成 (Week 4)
**验收标准**:
- ✅ Material Design 3主题系统完整
- ✅ 百度超级链钱包功能正常
- ✅ 百度NFT API集成成功
- ✅ 非遗资产数字化基础功能完成

---

### Milestone 2: Phase 2完成 (Week 8)
**验收标准**:
- ✅ NFT交易市场功能完整
- ✅ 搜索和筛选功能正常
- ✅ 购买流程完整可用
- ✅ 交易历史记录正常

---

### Milestone 3: Phase 3完成 (Week 12)
**验收标准**:
- ✅ 传承基金管理功能完整
- ✅ 所有性能指标达标
- ✅ 集成测试通过
- ✅ 文档完整

---

**文档状态**: ✅ Ready for Implementation
**下一步**: 从Phase 0开始执行，配置开发环境
**维护人**: HRC Platform Team
**最后更新**: 2025-10-02
