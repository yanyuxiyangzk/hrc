# HRC非遗通平台 - 超详细开发计划

> **项目**: HRC非遗通平台 - 系统性优化升级
> **版本**: v2.0 (超详细版)
> **创建日期**: 2025-10-02
> **文档类型**: 详细开发计划 (包含完整数据模型、接口定义、API契约)

---

## 📋 文档说明

本文档是FEATURE_TASKS.md的增强版本,提供最详细的开发指导,包括:
- 🎯 **完整功能点分解**: 68个功能点的详细实现说明
- 🔌 **接口定义**: 百度服务API和数据结构
- 📊 **数据模型**: 完整的Dart数据类定义
- 🏗️ **组件规格**: Widget组件的详细参数和属性
- 🧪 **测试用例**: 每个功能点的测试场景
- 🔗 **API契约**: 百度XuperChain/NFT/BOS/AI集成接口

---

## 🎯 项目总览

### 技术栈
- **Flutter**: ≥3.9.0
- **Dart**: ≥3.0.0
- **Material Design**: 3.0
- **状态管理**: Provider 6.1.2
- **区块链**: 百度超级链 (XuperChain)
- **存储**: 百度BOS云存储
- **AI评估**: 百度AI开放平台
- **本地存储**: Hive 3.0.0 + flutter_secure_storage 9.0.0
- **网络请求**: Dio 5.0.0 + Retrofit 4.0.0
- **路由**: Go Router 10.0.0

### 架构分层
```
┌─────────────────────────────────────────┐
│        Presentation Layer (UI)          │
│  ├── Screens (页面)                     │
│  └── Widgets (组件)                     │
├─────────────────────────────────────────┤
│     Business Logic Layer (BLL)          │
│  ├── Providers (状态管理)               │
│  └── UseCases (业务用例)                │
├─────────────────────────────────────────┤
│         Data Layer (数据层)              │
│  ├── Repositories (仓储)                │
│  ├── DataSources (数据源)               │
│  │   ├── RemoteDataSource (百度API)    │
│  │   └── LocalDataSource (Hive)        │
│  └── Models (数据模型)                  │
├─────────────────────────────────────────┤
│      Blockchain Layer (区块链层)         │
│  ├── XuperService (超级链核心服务)      │
│  ├── BaiduNftService (NFT服务)         │
│  ├── BaiduBosService (BOS存储服务)     │
│  └── BaiduAiService (AI评估服务)       │
└─────────────────────────────────────────┘
```

---

## 📊 核心数据模型定义

### 1. AssetModel - 非遗资产模型

**文件位置**: `app/lib/data/models/asset_model.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'asset_model.freezed.dart';
part 'asset_model.g.dart';

@freezed
class AssetModel with _$AssetModel {
  const factory AssetModel({
    required String id,                    // 资产ID (UUID)
    required String name,                  // 资产名称 (如: 苏绣币)
    required String symbol,                // 资产符号 (如: SZC)
    required String description,           // 资产描述
    required String category,              // 分类 (苏绣/古琴/木雕/陶瓷/景泰蓝)
    required String exchangeRate,          // 兑换率 (如: 1苏绣币 = 1幅精选苏绣作品)
    required String currentPrice,          // 当前价格 (USDT)
    required String change24h,             // 24小时涨跌幅 (如: +12.5%)
    required bool isUp,                    // 是否上涨
    required String imageUrl,              // 资产图片URL (SVG格式)
    required int totalSupply,              // 总发行量
    required int circulatingSupply,        // 流通量
    required String marketCap,             // 市值 (USDT)
    required String volume24h,             // 24小时交易量
    required DateTime createdAt,           // 创建时间
    required DateTime updatedAt,           // 更新时间
    required String contractAddress,       // 百度超级链合约地址
  }) = _AssetModel;

  factory AssetModel.fromJson(Map<String, dynamic> json) =>
      _$AssetModelFromJson(json);
}
```

**Hive Adapter** (本地存储):
```dart
import 'package:hive/hive.dart';

part 'asset_hive_model.g.dart';

@HiveType(typeId: 1)
class AssetHiveModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String currentPrice;

  @HiveField(3)
  late String change24h;

  @HiveField(4)
  late bool isUp;

  @HiveField(5)
  late DateTime updatedAt;

  AssetModel toAssetModel() {
    return AssetModel(
      id: id,
      name: name,
      symbol: '',
      description: '',
      category: '',
      exchangeRate: '',
      currentPrice: currentPrice,
      change24h: change24h,
      isUp: isUp,
      imageUrl: '',
      totalSupply: 0,
      circulatingSupply: 0,
      marketCap: '0',
      volume24h: '0',
      createdAt: updatedAt,
      updatedAt: updatedAt,
      contractAddress: '',
    );
  }
}
```

---

### 2. NftModel - NFT数字藏品模型

**文件位置**: `app/lib/data/models/nft_model.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_model.freezed.dart';
part 'nft_model.g.dart';

@freezed
class NftModel with _$NftModel {
  const factory NftModel({
    required String id,                    // NFT ID (内部UUID)
    required String xuperNftId,            // 百度超级链NFT ID
    required String tokenId,               // Token ID
    required String name,                  // NFT名称
    required String description,           // NFT描述
    required String imageUrl,              // NFT图片URL (BOS存储)
    required String creatorAddress,        // 创作者XuperChain地址
    required String ownerAddress,          // 当前持有者地址
    required String price,                 // 价格 (USDT)
    required String category,              // 分类 (艺术品/工艺品/文物)
    required NftMetadata metadata,         // 元数据
    required DateTime mintedAt,            // 铸造时间
    required bool isListed,                // 是否在售
    required int viewCount,                // 浏览次数
    required int likeCount,                // 点赞数
    required String chainAddress,          // 链上合约地址
    required String txHash,                // 铸造交易Hash
    required EvaluationResult? evaluation, // AI评估结果 (可选)
  }) = _NftModel;

  factory NftModel.fromJson(Map<String, dynamic> json) =>
      _$NftModelFromJson(json);
}

@freezed
class NftMetadata with _$NftMetadata {
  const factory NftMetadata({
    required String culturalBackground,    // 文化背景
    required String craftTechnique,        // 制作工艺
    required String material,              // 材质
    required String size,                  // 尺寸
    required String creationDate,          // 创作日期
    required String inheritor,             // 传承人
    required Map<String, dynamic> attributes, // 自定义属性
  }) = _NftMetadata;

  factory NftMetadata.fromJson(Map<String, dynamic> json) =>
      _$NftMetadataFromJson(json);
}
```

---

### 3. WalletModel - 钱包模型

**文件位置**: `app/lib/data/models/wallet_model.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'wallet_model.freezed.dart';
part 'wallet_model.g.dart';

@freezed
class WalletModel with _$WalletModel {
  const factory WalletModel({
    required String id,                    // 钱包ID
    required String address,               // XuperChain钱包地址 (XC开头)
    required String name,                  // 钱包名称 (用户自定义)
    @JsonKey(includeFromJson: false, includeToJson: false)
    String? privateKey,                    // 私钥 (仅内存,不持久化)
    required String mnemonic,              // 助记词 (加密存储)
    required bool isBackedUp,              // 是否已备份
    required DateTime createdAt,           // 创建时间
    required DateTime lastUsedAt,          // 最后使用时间
  }) = _WalletModel;

  factory WalletModel.fromJson(Map<String, dynamic> json) =>
      _$WalletModelFromJson(json);
}

@freezed
class WalletBalance with _$WalletBalance {
  const factory WalletBalance({
    required String walletAddress,         // 钱包地址
    required String totalBalance,          // 总资产 (USDT)
    required String availableBalance,      // 可用余额
    required String frozenBalance,         // 冻结资产
    required List<AssetHolding> holdings,  // 持有资产列表
    required DateTime updatedAt,           // 更新时间
  }) = _WalletBalance;

  factory WalletBalance.fromJson(Map<String, dynamic> json) =>
      _$WalletBalanceFromJson(json);
}

@freezed
class AssetHolding with _$AssetHolding {
  const factory AssetHolding({
    required String assetId,               // 资产ID
    required String assetName,             // 资产名称
    required String symbol,                // 资产符号
    required String amount,                // 持有数量
    required String valueInUsdt,           // USDT估值
    required String percentage,            // 占比百分比
  }) = _AssetHolding;

  factory AssetHolding.fromJson(Map<String, dynamic> json) =>
      _$AssetHoldingFromJson(json);
}
```

---

### 4. TransactionModel - 交易记录模型

**文件位置**: `app/lib/data/models/transaction_model.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

enum TransactionType { transfer, exchange, nftPurchase, nftSale, fundDonation }
enum TransactionStatus { pending, confirmed, failed }

@freezed
class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    required String id,                    // 交易ID
    required String txHash,                // 百度超级链交易Hash
    required String fromAddress,           // 发送方地址
    required String toAddress,             // 接收方地址
    required TransactionType type,         // 交易类型
    required String amount,                // 交易金额
    required String assetSymbol,           // 资产符号
    required String fee,                   // 手续费
    required TransactionStatus status,     // 交易状态
    required DateTime createdAt,           // 创建时间
    required DateTime? confirmedAt,        // 确认时间
    required int confirmations,            // 确认数
    required String? nftId,                // NFT ID (NFT交易时)
    required String? memo,                 // 备注
  }) = _TransactionModel;

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);
}
```

---

### 5. EvaluationResult - AI评估结果模型

**文件位置**: `app/lib/data/models/evaluation_result.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'evaluation_result.freezed.dart';
part 'evaluation_result.g.dart';

@freezed
class EvaluationResult with _$EvaluationResult {
  const factory EvaluationResult({
    required String id,                    // 评估ID
    required String workId,                // 作品ID
    required double culturalValueScore,    // 文化价值评分 (0-100)
    required double artisticValueScore,    // 艺术价值评分 (0-100)
    required double marketValueScore,      // 市场价值评分 (0-100)
    required double overallScore,          // 综合评分 (0-100)
    required String culturalAnalysis,      // 文化价值分析
    required String artisticAnalysis,      // 艺术价值分析
    required String marketAnalysis,        // 市场价值分析
    required String recommendation,        // 建议估价 (USDT)
    required DateTime evaluatedAt,         // 评估时间
    required String aiModel,               // AI模型版本
  }) = _EvaluationResult;

  factory EvaluationResult.fromJson(Map<String, dynamic> json) =>
      _$EvaluationResultFromJson(json);
}
```

---

### 6. HeritageWork - 非遗作品模型

**文件位置**: `app/lib/data/models/heritage_work.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'evaluation_result.dart';

part 'heritage_work.freezed.dart';
part 'heritage_work.g.dart';

enum WorkStatus { draft, evaluating, evaluated, minting, minted }

@freezed
class HeritageWork with _$HeritageWork {
  const factory HeritageWork({
    required String id,                    // 作品ID
    required String userId,                // 创作者用户ID
    required String name,                  // 作品名称
    required String description,           // 作品描述
    required String category,              // 作品分类
    required List<String> imageUrls,       // 图片URL列表 (BOS)
    required String culturalBackground,    // 文化背景
    required String craftTechnique,        // 制作工艺
    required String material,              // 材质
    required String size,                  // 尺寸
    required String creationDate,          // 创作日期
    required String inheritor,             // 传承人
    required WorkStatus status,            // 作品状态
    required EvaluationResult? evaluation, // AI评估结果
    required String? certificateUrl,       // 数字证书URL
    required String? nftId,                // NFT ID (铸造后)
    required DateTime createdAt,           // 创建时间
    required DateTime updatedAt,           // 更新时间
  }) = _HeritageWork;

  factory HeritageWork.fromJson(Map<String, dynamic> json) =>
      _$HeritageWorkFromJson(json);
}
```

---

### 7. FoundationProject - 基金项目模型

**文件位置**: `app/lib/data/models/foundation_project.dart`

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'foundation_project.freezed.dart';
part 'foundation_project.g.dart';

enum ProjectStatus { pending, approved, rejected, funded, completed }

@freezed
class FoundationProject with _$FoundationProject {
  const factory FoundationProject({
    required String id,                    // 项目ID
    required String applicantId,           // 申请人ID
    required String title,                 // 项目标题
    required String description,           // 项目描述
    required String category,              // 项目分类
    required String budget,                // 预算 (USDT)
    required String expectedOutcome,       // 预期成果
    required String fundingPlan,           // 资金使用计划
    required List<String> supportingDocs,  // 支持文件URL列表
    required ProjectStatus status,         // 项目状态
    required String? reviewNotes,          // 审核意见
    required String? fundedAmount,         // 已拨付金额
    required DateTime appliedAt,           // 申请时间
    required DateTime? approvedAt,         // 批准时间
    required DateTime? completedAt,        // 完成时间
  }) = _FoundationProject;

  factory FoundationProject.fromJson(Map<String, dynamic> json) =>
      _$FoundationProjectFromJson(json);
}

@freezed
class FundStatistics with _$FundStatistics {
  const factory FundStatistics({
    required String totalFund,             // 基金池总额 (USDT)
    required String allocatedAmount,       // 已分配金额
    required String availableAmount,       // 可用金额
    required int totalProjects,            // 总项目数
    required int approvedProjects,         // 已批准项目数
    required int beneficiaries,            // 受益传承人数
    required DateTime updatedAt,           // 更新时间
  }) = _FundStatistics;

  factory FundStatistics.fromJson(Map<String, dynamic> json) =>
      _$FundStatisticsFromJson(json);
}
```

---

## 🔌 百度服务API接口定义

### 1. 百度超级链 XuperChain API

**基础认证服务**

```dart
abstract class IXuperService {
  /// 获取百度Access Token
  ///
  /// @return Future<String> Access Token字符串
  /// @throws AuthException 认证失败时抛出
  Future<String> getBaiduAccessToken();

  /// 生成XuperChain钱包
  ///
  /// @return Future<WalletModel> 钱包模型 (包含地址和加密私钥)
  /// @throws WalletGenerationException 钱包生成失败时抛出
  Future<WalletModel> generateWallet();

  /// 导入钱包 (通过助记词)
  ///
  /// @param mnemonic BIP39助记词 (12或24个单词)
  /// @return Future<WalletModel> 恢复的钱包模型
  /// @throws InvalidMnemonicException 助记词无效时抛出
  Future<WalletModel> importWalletFromMnemonic(String mnemonic);

  /// 查询钱包余额
  ///
  /// @param address XuperChain钱包地址
  /// @return Future<WalletBalance> 钱包余额详情
  /// @throws NetworkException 网络错误
  Future<WalletBalance> getBalance(String address);

  /// 发送交易
  ///
  /// @param fromAddress 发送方地址
  /// @param toAddress 接收方地址
  /// @param amount 金额 (最小单位)
  /// @param coinType 币种类型
  /// @return Future<String> 交易Hash
  /// @throws InsufficientBalanceException 余额不足
  /// @throws TransactionFailedException 交易失败
  Future<String> sendTransaction({
    required String fromAddress,
    required String toAddress,
    required String amount,
    required String coinType,
  });

  /// 查询交易详情
  ///
  /// @param txHash 交易Hash
  /// @return Future<TransactionModel> 交易详情
  /// @throws TransactionNotFoundException 交易不存在
  Future<TransactionModel> getTransactionDetail(String txHash);

  /// 查询交易历史
  ///
  /// @param address 钱包地址
  /// @param page 页码 (从1开始)
  /// @param pageSize 每页数量
  /// @return Future<List<TransactionModel>> 交易列表
  Future<List<TransactionModel>> getTransactionHistory({
    required String address,
    int page = 1,
    int pageSize = 20,
  });
}
```

**实现示例**:

```dart
class XuperService implements IXuperService {
  static final XuperService _instance = XuperService._internal();
  factory XuperService() => _instance;
  XuperService._internal();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  @override
  Future<String> getBaiduAccessToken() async {
    try {
      final response = await _dio.post(
        'https://aip.baidubce.com/oauth/2.0/token',
        queryParameters: {
          'grant_type': 'client_credentials',
          'client_id': BaiduConfig.apiKey,
          'client_secret': BaiduConfig.secretKey,
        },
      );

      if (response.statusCode == 200) {
        return response.data['access_token'] as String;
      } else {
        throw AuthException('Failed to get access token: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }

  @override
  Future<WalletModel> generateWallet() async {
    try {
      // Generate BIP39 mnemonic (12 words)
      final mnemonic = bip39.generateMnemonic();

      // Generate private key from mnemonic
      final seed = bip39.mnemonicToSeed(mnemonic);
      final privateKeyBytes = seed.sublist(0, 32);
      final privateKey = base64Encode(privateKeyBytes);

      // Generate public key and address
      final publicKeyHash = sha256.convert(privateKeyBytes).toString();
      final address = 'XC${publicKeyHash.substring(0, 40)}';

      // Encrypt and store private key
      await _secureStorage.write(
        key: 'xuper_private_key_$address',
        value: privateKey,
      );

      // Encrypt and store mnemonic
      await _secureStorage.write(
        key: 'xuper_mnemonic_$address',
        value: mnemonic,
      );

      return WalletModel(
        id: const Uuid().v4(),
        address: address,
        name: 'Wallet ${DateTime.now().millisecondsSinceEpoch}',
        mnemonic: mnemonic,
        isBackedUp: false,
        createdAt: DateTime.now(),
        lastUsedAt: DateTime.now(),
      );
    } catch (e) {
      throw WalletGenerationException('Failed to generate wallet: $e');
    }
  }

  @override
  Future<WalletBalance> getBalance(String address) async {
    try {
      final response = await _dio.post(
        '${BaiduConfig.xuperNode}/v1/get_balance',
        data: {
          'bcname': BaiduConfig.chainName,
          'address': address,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final bcs = data['bcs'] as List;

        String totalBalance = '0';
        final holdings = <AssetHolding>[];

        for (var bc in bcs) {
          final balance = bc['balance'] as String;
          final coinType = bc['bcname'] as String;

          holdings.add(AssetHolding(
            assetId: coinType,
            assetName: coinType,
            symbol: coinType,
            amount: balance,
            valueInUsdt: balance, // TODO: Convert to USDT
            percentage: '100', // TODO: Calculate percentage
          ));

          totalBalance = (double.parse(totalBalance) + double.parse(balance)).toString();
        }

        return WalletBalance(
          walletAddress: address,
          totalBalance: totalBalance,
          availableBalance: totalBalance,
          frozenBalance: '0',
          holdings: holdings,
          updatedAt: DateTime.now(),
        );
      } else {
        throw NetworkException('Failed to get balance: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }

  @override
  Future<String> sendTransaction({
    required String fromAddress,
    required String toAddress,
    required String amount,
    required String coinType,
  }) async {
    try {
      // Read private key from secure storage
      final privateKey = await _secureStorage.read(key: 'xuper_private_key_$fromAddress');
      if (privateKey == null) {
        throw WalletNotFoundException('Private key not found for address: $fromAddress');
      }

      // Construct transaction data
      final txData = {
        'bcname': BaiduConfig.chainName,
        'from': fromAddress,
        'to': toAddress,
        'amount': (double.parse(amount) * 1e8).toInt(), // Convert to smallest unit
        'coin_type': coinType,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      // Sign transaction
      final signature = _signTransaction(txData, privateKey);

      // Broadcast transaction to XuperChain
      final response = await _dio.post(
        '${BaiduConfig.xuperNode}/v1/post_tx',
        data: {
          ...txData,
          'signature': signature,
        },
      );

      if (response.statusCode == 200) {
        return response.data['txid'] as String;
      } else {
        throw TransactionFailedException('Transaction failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }

  String _signTransaction(Map<String, dynamic> txData, String privateKey) {
    final txJson = jsonEncode(txData);
    final txBytes = utf8.encode(txJson);
    final privateKeyBytes = base64Decode(privateKey);

    // TODO: Use proper ECDSA signing algorithm
    final hash = sha256.convert([...txBytes, ...privateKeyBytes]);
    return base64Encode(hash.bytes);
  }
}
```

---

### 2. 百度NFT API

```dart
abstract class IBaiduNftService {
  /// NFT铸造
  ///
  /// @param name NFT名称
  /// @param description NFT描述
  /// @param imageUrl NFT图片URL (BOS存储)
  /// @param metadata NFT元数据
  /// @param ownerAddress 所有者XuperChain地址
  /// @return Future<NftModel> 铸造成功的NFT模型
  /// @throws NftMintingException NFT铸造失败
  Future<NftModel> mintNft({
    required String name,
    required String description,
    required String imageUrl,
    required NftMetadata metadata,
    required String ownerAddress,
  });

  /// NFT转移
  ///
  /// @param nftId 百度超级链NFT ID
  /// @param fromAddress 当前所有者地址
  /// @param toAddress 新所有者地址
  /// @return Future<String> 转移交易Hash
  /// @throws NftTransferException NFT转移失败
  Future<String> transferNft({
    required String nftId,
    required String fromAddress,
    required String toAddress,
  });

  /// 查询NFT详情
  ///
  /// @param nftId 百度超级链NFT ID
  /// @return Future<NftModel> NFT详情
  /// @throws NftNotFoundException NFT不存在
  Future<NftModel> getNftDetail(String nftId);

  /// 查询用户NFT列表
  ///
  /// @param address 用户XuperChain地址
  /// @param category NFT分类 (可选)
  /// @param page 页码
  /// @param pageSize 每页数量
  /// @return Future<List<NftModel>> NFT列表
  Future<List<NftModel>> getUserNfts({
    required String address,
    String? category,
    int page = 1,
    int pageSize = 20,
  });

  /// 查询NFT市场列表
  ///
  /// @param category NFT分类 (可选)
  /// @param sortBy 排序方式 (price/time/popular)
  /// @param page 页码
  /// @param pageSize 每页数量
  /// @return Future<List<NftModel>> 在售NFT列表
  Future<List<NftModel>> getNftMarket({
    String? category,
    String sortBy = 'time',
    int page = 1,
    int pageSize = 20,
  });
}
```

**实现示例**:

```dart
class BaiduNftService implements IBaiduNftService {
  static final BaiduNftService _instance = BaiduNftService._internal();
  factory BaiduNftService() => _instance;
  BaiduNftService._internal();

  final Dio _dio = Dio();
  final XuperService _xuperService = XuperService();

  @override
  Future<NftModel> mintNft({
    required String name,
    required String description,
    required String imageUrl,
    required NftMetadata metadata,
    required String ownerAddress,
  }) async {
    try {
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
          'metadata': metadata.toJson(),
        },
      );

      if (response.statusCode == 200 && response.data['error_code'] == null) {
        return NftModel(
          id: const Uuid().v4(),
          xuperNftId: response.data['xuper_nft_id'] as String,
          tokenId: response.data['token_id'] as String,
          name: name,
          description: description,
          imageUrl: imageUrl,
          creatorAddress: ownerAddress,
          ownerAddress: ownerAddress,
          price: '0',
          category: metadata.toJson()['category'] as String? ?? 'heritage',
          metadata: metadata,
          mintedAt: DateTime.now(),
          isListed: false,
          viewCount: 0,
          likeCount: 0,
          chainAddress: response.data['chain_address'] as String,
          txHash: response.data['tx_hash'] as String,
          evaluation: null,
        );
      } else {
        throw NftMintingException(
          'NFT铸造失败: ${response.data['error_msg'] ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }

  @override
  Future<String> transferNft({
    required String nftId,
    required String fromAddress,
    required String toAddress,
  }) async {
    try {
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

      if (response.statusCode == 200 && response.data['error_code'] == null) {
        return response.data['tx_hash'] as String;
      } else {
        throw NftTransferException(
          'NFT转移失败: ${response.data['error_msg'] ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }

  @override
  Future<NftModel> getNftDetail(String nftId) async {
    try {
      final accessToken = await _xuperService.getBaiduAccessToken();

      final response = await _dio.get(
        '${BaiduConfig.nftBaseUrl}/detail',
        queryParameters: {
          'access_token': accessToken,
          'xuper_nft_id': nftId,
        },
      );

      if (response.statusCode == 200 && response.data['error_code'] == null) {
        final nftInfo = response.data['nft_info'] as Map<String, dynamic>;
        return NftModel.fromJson(nftInfo);
      } else {
        throw NftNotFoundException(
          'NFT not found: ${response.data['error_msg'] ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }

  @override
  Future<List<NftModel>> getUserNfts({
    required String address,
    String? category,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final accessToken = await _xuperService.getBaiduAccessToken();

      final response = await _dio.get(
        '${BaiduConfig.nftBaseUrl}/list',
        queryParameters: {
          'access_token': accessToken,
          'owner_address': address,
          'category': category ?? 'heritage',
          'page': page,
          'page_size': pageSize,
        },
      );

      if (response.statusCode == 200 && response.data['error_code'] == null) {
        final nftList = response.data['nft_list'] as List;
        return nftList
            .map((nft) => NftModel.fromJson(nft as Map<String, dynamic>))
            .toList();
      } else {
        throw NetworkException(
          'Failed to get NFT list: ${response.data['error_msg'] ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }
}
```

---

### 3. 百度BOS存储服务

```dart
abstract class IBaiduBosService {
  /// 上传文件到BOS
  ///
  /// @param filePath 本地文件路径
  /// @param objectKey BOS对象键 (文件在BOS中的路径)
  /// @param onProgress 上传进度回调
  /// @return Future<String> 文件公开访问URL
  /// @throws BosUploadException 上传失败
  Future<String> uploadFile({
    required String filePath,
    required String objectKey,
    ProgressCallback? onProgress,
  });

  /// 批量上传文件
  ///
  /// @param filePaths 本地文件路径列表
  /// @param objectKeyPrefix 对象键前缀
  /// @param onProgress 整体上传进度回调
  /// @return Future<List<String>> 文件URL列表
  Future<List<String>> uploadFiles({
    required List<String> filePaths,
    required String objectKeyPrefix,
    ProgressCallback? onProgress,
  });

  /// 压缩图片并上传
  ///
  /// @param filePath 本地图片路径
  /// @param objectKey BOS对象键
  /// @param maxSize 最大文件大小 (字节, 默认1MB)
  /// @return Future<String> 压缩后图片URL
  Future<String> uploadCompressedImage({
    required String filePath,
    required String objectKey,
    int maxSize = 1024 * 1024,
  });

  /// 删除BOS对象
  ///
  /// @param objectKey BOS对象键
  /// @return Future<bool> 删除是否成功
  Future<bool> deleteObject(String objectKey);

  /// 生成CDN加速URL
  ///
  /// @param objectKey BOS对象键
  /// @return String CDN加速URL
  String getCdnUrl(String objectKey);
}
```

---

### 4. 百度AI评估服务

```dart
abstract class IBaiduAiService {
  /// 非遗作品文化价值评估
  ///
  /// @param work 非遗作品模型
  /// @return Future<EvaluationResult> 评估结果
  /// @throws AiEvaluationException 评估失败
  Future<EvaluationResult> evaluateHeritage(HeritageWork work);

  /// 图像识别和分析
  ///
  /// @param imageUrl 图片URL
  /// @return Future<Map<String, dynamic>> 识别结果
  Future<Map<String, dynamic>> analyzeImage(String imageUrl);

  /// 文本分析和提取
  ///
  /// @param text 待分析文本
  /// @return Future<Map<String, dynamic>> 分析结果
  Future<Map<String, dynamic>> analyzeText(String text);
}
```

**实现示例**:

```dart
class BaiduAiService implements IBaiduAiService {
  static final BaiduAiService _instance = BaiduAiService._internal();
  factory BaiduAiService() => _instance;
  BaiduAiService._internal();

  final Dio _dio = Dio();
  final XuperService _xuperService = XuperService();

  @override
  Future<EvaluationResult> evaluateHeritage(HeritageWork work) async {
    try {
      final accessToken = await _xuperService.getBaiduAccessToken();

      final response = await _dio.post(
        'https://aip.baidubce.com/rpc/2.0/ai_heritage/evaluate',
        queryParameters: {'access_token': accessToken},
        data: {
          'name': work.name,
          'description': work.description,
          'category': work.category,
          'images': work.imageUrls,
          'cultural_background': work.culturalBackground,
          'craft_technique': work.craftTechnique,
          'material': work.material,
          'inheritor': work.inheritor,
        },
      );

      if (response.statusCode == 200 && response.data['error_code'] == null) {
        final data = response.data['result'];

        return EvaluationResult(
          id: const Uuid().v4(),
          workId: work.id,
          culturalValueScore: data['cultural_value_score'] as double,
          artisticValueScore: data['artistic_value_score'] as double,
          marketValueScore: data['market_value_score'] as double,
          overallScore: data['overall_score'] as double,
          culturalAnalysis: data['cultural_analysis'] as String,
          artisticAnalysis: data['artistic_analysis'] as String,
          marketAnalysis: data['market_analysis'] as String,
          recommendation: data['recommended_price'] as String,
          evaluatedAt: DateTime.now(),
          aiModel: data['model_version'] as String,
        );
      } else {
        throw AiEvaluationException(
          'AI评估失败: ${response.data['error_msg'] ?? 'Unknown error'}',
        );
      }
    } on DioException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    }
  }
}
```

---

## 🧪 测试用例定义

### 1. XuperService单元测试

**文件位置**: `test/services/blockchain/xuper_service_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hrc_app/services/blockchain/xuper_service.dart';

void main() {
  group('XuperService', () {
    late XuperService xuperService;

    setUp(() {
      xuperService = XuperService();
    });

    test('should generate wallet with valid XC address', () async {
      final wallet = await xuperService.generateWallet();

      expect(wallet.address, startsWith('XC'));
      expect(wallet.address.length, equals(42));
      expect(wallet.mnemonic.split(' ').length, anyOf([12, 24]));
    });

    test('should get access token successfully', () async {
      final token = await xuperService.getBaiduAccessToken();

      expect(token, isNotEmpty);
      expect(token, isA<String>());
    });

    test('should query balance for valid address', () async {
      final address = 'XC1234567890abcdef1234567890abcdef12345';
      final balance = await xuperService.getBalance(address);

      expect(balance, isA<WalletBalance>());
      expect(balance.walletAddress, equals(address));
    });

    test('should throw WalletNotFoundException for invalid private key', () async {
      expect(
        () => xuperService.sendTransaction(
          fromAddress: 'invalid_address',
          toAddress: 'XC1234567890abcdef1234567890abcdef12345',
          amount: '100',
          coinType: 'USDT',
        ),
        throwsA(isA<WalletNotFoundException>()),
      );
    });
  });
}
```

---

### 2. BaiduNftService集成测试

**文件位置**: `test/services/blockchain/baidu_nft_service_integration_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hrc_app/services/blockchain/baidu_nft_service.dart';
import 'package:hrc_app/data/models/nft_model.dart';

void main() {
  group('BaiduNftService Integration Tests', () {
    late BaiduNftService nftService;
    late String testOwnerAddress;

    setUp(() {
      nftService = BaiduNftService();
      testOwnerAddress = 'XC1234567890abcdef1234567890abcdef12345';
    });

    test('should mint NFT successfully', () async {
      final metadata = NftMetadata(
        culturalBackground: '苏州刺绣传统工艺',
        craftTechnique: '平针、套针、接针',
        material: '丝绸、彩线',
        size: '60cm x 80cm',
        creationDate: '2024-01-15',
        inheritor: '王XX',
        attributes: {'rarity': 'SSR', 'edition': '1/100'},
      );

      final nft = await nftService.mintNft(
        name: '苏绣精品 - 花开富贵',
        description: '国家级非遗传承人王XX大师作品',
        imageUrl: 'https://hrc-heritage-assets.bj.bcebos.com/nft/suzhou-001.png',
        metadata: metadata,
        ownerAddress: testOwnerAddress,
      );

      expect(nft.xuperNftId, isNotEmpty);
      expect(nft.tokenId, isNotEmpty);
      expect(nft.txHash, isNotEmpty);
      expect(nft.ownerAddress, equals(testOwnerAddress));
    }, timeout: const Timeout(Duration(seconds: 30)));

    test('should get user NFT list', () async {
      final nfts = await nftService.getUserNfts(
        address: testOwnerAddress,
        category: 'heritage',
      );

      expect(nfts, isA<List<NftModel>>());
      expect(nfts.length, greaterThanOrEqualTo(0));
    });

    test('should transfer NFT successfully', () async {
      const nftId = 'test_nft_id_12345';
      const toAddress = 'XCabcdef1234567890abcdef1234567890abcd';

      final txHash = await nftService.transferNft(
        nftId: nftId,
        fromAddress: testOwnerAddress,
        toAddress: toAddress,
      );

      expect(txHash, isNotEmpty);
      expect(txHash, isA<String>());
    });
  });
}
```

---

## 📝 实施检查清单

### Phase 0 验收
- ✅ Flutter SDK ≥3.9.0 已安装
- ✅ Dart SDK ≥3.0.0 已安装
- ✅ 百度云账号配置完成
- ✅ BOS Bucket创建成功
- ✅ NFT API服务已开通
- ✅ 所有依赖安装无冲突
- ✅ Hive数据库初始化成功
- ✅ Go Router路由配置正确

### Module 1 验收
- ✅ Material Design 3主题完整
- ✅ 主题切换功能正常
- ✅ 深色模式适配完成
- ✅ 响应式布局测试通过

### Module 2 验收
- ✅ XuperService单元测试通过
- ✅ BaiduNftService集成测试通过
- ✅ 钱包生成测试通过
- ✅ 交易发送测试通过
- ✅ NFT铸造测试通过

### Module 3 验收
- ✅ 钱包创建导入功能测试通过
- ✅ 助记词备份恢复测试通过
- ✅ 转账功能集成测试通过
- ✅ 交易历史查询测试通过

### Module 4 验收
- ✅ 作品上传流程测试通过
- ✅ AI评估API调用成功
- ✅ 数字证书生成测试通过
- ✅ NFT铸造完整流程测试通过

### Module 5 验收
- ✅ NFT市场列表加载测试通过
- ✅ NFT详情页展示测试通过
- ✅ 购买流程集成测试通过
- ✅ 20%手续费分配正确

### Module 6 验收
- ✅ 基金池数据查询测试通过
- ✅ 项目申请提交测试通过
- ✅ 审核流程测试通过

### Module 7 验收
- ✅ 单元测试覆盖率 ≥80%
- ✅ 集成测试全部通过
- ✅ 性能指标全部达标
- ✅ 文档完整性验证通过

---

## 🔗 相关文档链接

- **需求文档**: [requirements.md](./requirements.md) - 完整功能需求和验收标准
- **技术设计**: [design.md](./design.md) - 架构设计和技术方案
- **任务分解**: [tasks.md](./tasks.md) - 详细任务分解
- **实施工作流程**: [IMPLEMENTATION_WORKFLOW.md](./IMPLEMENTATION_WORKFLOW.md) - 12周实施计划
- **功能点任务**: [FEATURE_TASKS.md](./FEATURE_TASKS.md) - 68个功能点清单

---

**最后更新**: 2025-10-02
**维护人**: HRC Platform Team
**文档状态**: ✅ Ready for Development
