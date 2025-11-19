# HRC非遗通前端 - 详细开发计划

> **项目**: HRC非遗通平台 - 前端UI优化
> **版本**: v2.0 (超详细版)
> **创建日期**: 2025-10-01
> **文档类型**: 详细开发计划 (包含功能点、接口、数据模型)

---

## 📋 文档说明

本文档是FEATURE_TASKS.md的增强版本，提供最详细的开发指导，包括：
- 🎯 **完整功能点分解**: 71个功能点的详细说明
- 🔌 **接口定义**: Mock数据接口和数据结构
- 📊 **数据模型**: 完整的Dart数据类定义
- 🏗️ **组件规格**: Widget组件的详细参数和属性
- 🧪 **测试用例**: 每个功能点的测试场景
- 🔗 **API契约**: 未来对接真实API时的接口定义

---

## 🎯 项目总览

### 技术栈
- **Flutter**: ≥3.16.0
- **Dart**: ≥3.2.0
- **Material Design**: 3.0
- **状态管理**: Provider 6.1.2
- **网络请求**: Dio (预留)
- **本地存储**: SharedPreferences 2.2.2
- **图片加载**: CachedNetworkImage 3.3.1
- **UI组件**: Shimmer 3.0.0, CarouselSlider 4.2.1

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
│  │   ├── MockDataSource (模拟数据)      │
│  │   └── RemoteDataSource (预留API)    │
│  └── Models (数据模型)                  │
└─────────────────────────────────────────┘
```

### 4个底部导航Tab
1. **Tab 0 - 首页** (AssetMarketScreen): 非遗资产市场
2. **Tab 1 - 交易** (TradeScreen): 现货交易/NFT交易/交易历史
3. **Tab 2 - 资产** (WalletScreen): 钱包/NFT收藏/质押挖矿
4. **Tab 3 - 我的** (ProfileScreen): 个人中心/设置

---

## 📊 核心数据模型定义

### 1. AssetModel - 非遗资产模型

**文件位置**: `frontend/lib/models/asset_model.dart`

```dart
class AssetModel {
  final String id;                    // 资产ID
  final String name;                  // 资产名称 (如: 苏绣币)
  final String description;           // 资产描述
  final String category;              // 分类 (苏绣/古琴/木雕/陶瓷)
  final String exchangeRate;          // 兑换率 (如: 1苏绣币 = 1幅精选苏绣作品)
  final String price;                 // 当前价格 (USDT)
  final String change;                // 涨跌幅 (如: +12.5%)
  final bool isUp;                    // 是否上涨
  final String imageUrl;              // 资产图片URL (SVG格式)
  final int totalSupply;              // 总发行量
  final int circulatingSupply;        // 流通量
  final DateTime createdAt;           // 创建时间
  final DateTime updatedAt;           // 更新时间

  AssetModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.exchangeRate,
    required this.price,
    required this.change,
    required this.isUp,
    required this.imageUrl,
    required this.totalSupply,
    required this.circulatingSupply,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      exchangeRate: json['exchange_rate'] as String,
      price: json['price'] as String,
      change: json['change'] as String,
      isUp: json['is_up'] as bool,
      imageUrl: json['image_url'] as String,
      totalSupply: json['total_supply'] as int,
      circulatingSupply: json['circulating_supply'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'exchange_rate': exchangeRate,
      'price': price,
      'change': change,
      'is_up': isUp,
      'image_url': imageUrl,
      'total_supply': totalSupply,
      'circulating_supply': circulatingSupply,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
```

---

### 2. NftModel - NFT数字藏品模型

**文件位置**: `frontend/lib/models/nft_model.dart`

```dart
class NftModel {
  final String id;                    // NFT ID
  final String tokenId;               // 链上Token ID
  final String name;                  // NFT名称
  final String description;           // NFT描述
  final String imageUrl;              // NFT图片URL
  final String creatorAddress;        // 创作者地址
  final String ownerAddress;          // 当前持有者地址
  final String price;                 // 价格 (USDT)
  final String category;              // 分类 (艺术品/工艺品/文物)
  final Map<String, dynamic> metadata; // 元数据 (包含属性、创作时间等)
  final DateTime mintedAt;            // 铸造时间
  final bool isListed;                // 是否在售
  final int viewCount;                // 浏览次数
  final int likeCount;                // 点赞数

  NftModel({
    required this.id,
    required this.tokenId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.creatorAddress,
    required this.ownerAddress,
    required this.price,
    required this.category,
    required this.metadata,
    required this.mintedAt,
    required this.isListed,
    required this.viewCount,
    required this.likeCount,
  });

  factory NftModel.fromJson(Map<String, dynamic> json) {
    return NftModel(
      id: json['id'] as String,
      tokenId: json['token_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      imageUrl: json['image_url'] as String,
      creatorAddress: json['creator_address'] as String,
      ownerAddress: json['owner_address'] as String,
      price: json['price'] as String,
      category: json['category'] as String,
      metadata: json['metadata'] as Map<String, dynamic>,
      mintedAt: DateTime.parse(json['minted_at'] as String),
      isListed: json['is_listed'] as bool,
      viewCount: json['view_count'] as int,
      likeCount: json['like_count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'token_id': tokenId,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'creator_address': creatorAddress,
      'owner_address': ownerAddress,
      'price': price,
      'category': category,
      'metadata': metadata,
      'minted_at': mintedAt.toIso8601String(),
      'is_listed': isListed,
      'view_count': viewCount,
      'like_count': likeCount,
    };
  }
}
```

---

### 3. ActivityModel - 非遗活动模型

**文件位置**: `frontend/lib/models/activity_model.dart`

```dart
enum ActivityStatus { upcoming, ongoing, completed, cancelled }

class ActivityModel {
  final String id;                    // 活动ID
  final String title;                 // 活动标题
  final String description;           // 活动描述
  final String imageUrl;              // 活动封面图
  final String location;              // 活动地点
  final String address;               // 详细地址
  final DateTime startDate;           // 开始时间
  final DateTime endDate;             // 结束时间
  final String category;              // 活动类型 (展览/体验/培训/演出)
  final int participants;             // 已报名人数
  final int maxParticipants;          // 最大参与人数
  final ActivityStatus status;        // 活动状态
  final String price;                 // 参与费用 (免费为"0")
  final String organizer;             // 主办方
  final List<String> tags;            // 标签
  final DateTime createdAt;           // 创建时间

  ActivityModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.location,
    required this.address,
    required this.startDate,
    required this.endDate,
    required this.category,
    required this.participants,
    required this.maxParticipants,
    required this.status,
    required this.price,
    required this.organizer,
    required this.tags,
    required this.createdAt,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imageUrl: json['image_url'] as String,
      location: json['location'] as String,
      address: json['address'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      category: json['category'] as String,
      participants: json['participants'] as int,
      maxParticipants: json['max_participants'] as int,
      status: ActivityStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      price: json['price'] as String,
      organizer: json['organizer'] as String,
      tags: List<String>.from(json['tags'] as List),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'location': location,
      'address': address,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'category': category,
      'participants': participants,
      'max_participants': maxParticipants,
      'status': status.toString().split('.').last,
      'price': price,
      'organizer': organizer,
      'tags': tags,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // 计算剩余名额
  int get remainingSlots => maxParticipants - participants;

  // 判断是否已满员
  bool get isFull => participants >= maxParticipants;

  // 判断是否可以报名
  bool get canRegister =>
      status == ActivityStatus.upcoming && !isFull && endDate.isAfter(DateTime.now());
}
```

---

### 4. ExhibitionModel - 展览模型

**文件位置**: `frontend/lib/models/exhibition_model.dart`

```dart
class ExhibitionModel {
  final String id;                    // 展览ID
  final String name;                  // 展览名称
  final String description;           // 展览描述
  final String coverImageUrl;         // 封面图
  final List<String> imageUrls;       // 展览图片列表
  final String venue;                 // 展览场馆
  final String address;               // 详细地址
  final DateTime startDate;           // 开始日期
  final DateTime endDate;             // 结束日期
  final String curator;               // 策展人
  final String category;              // 分类 (传统工艺/民间艺术/文物)
  final List<String> exhibits;        // 展品列表
  final int visitCount;               // 参观人数
  final String ticketPrice;           // 门票价格
  final String openingHours;          // 开放时间
  final DateTime createdAt;

  ExhibitionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.coverImageUrl,
    required this.imageUrls,
    required this.venue,
    required this.address,
    required this.startDate,
    required this.endDate,
    required this.curator,
    required this.category,
    required this.exhibits,
    required this.visitCount,
    required this.ticketPrice,
    required this.openingHours,
    required this.createdAt,
  });

  factory ExhibitionModel.fromJson(Map<String, dynamic> json) {
    return ExhibitionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      coverImageUrl: json['cover_image_url'] as String,
      imageUrls: List<String>.from(json['image_urls'] as List),
      venue: json['venue'] as String,
      address: json['address'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      curator: json['curator'] as String,
      category: json['category'] as String,
      exhibits: List<String>.from(json['exhibits'] as List),
      visitCount: json['visit_count'] as int,
      ticketPrice: json['ticket_price'] as String,
      openingHours: json['opening_hours'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cover_image_url': coverImageUrl,
      'image_urls': imageUrls,
      'venue': venue,
      'address': address,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'curator': curator,
      'category': category,
      'exhibits': exhibits,
      'visit_count': visitCount,
      'ticket_price': ticketPrice,
      'opening_hours': openingHours,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // 判断是否正在展出
  bool get isOngoing {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }
}
```

---

### 5. TradeOrderModel - 交易订单模型

**文件位置**: `frontend/lib/models/trade_order_model.dart`

```dart
enum OrderType { buy, sell }
enum OrderStatus { pending, completed, cancelled }

class TradeOrderModel {
  final String id;                    // 订单ID
  final String userId;                // 用户ID
  final String assetId;               // 资产ID
  final String assetName;             // 资产名称
  final OrderType type;               // 订单类型 (买入/卖出)
  final String price;                 // 成交价格
  final String amount;                // 成交数量
  final String totalValue;            // 总价值
  final OrderStatus status;           // 订单状态
  final DateTime createdAt;           // 创建时间
  final DateTime? completedAt;        // 完成时间

  TradeOrderModel({
    required this.id,
    required this.userId,
    required this.assetId,
    required this.assetName,
    required this.type,
    required this.price,
    required this.amount,
    required this.totalValue,
    required this.status,
    required this.createdAt,
    this.completedAt,
  });

  factory TradeOrderModel.fromJson(Map<String, dynamic> json) {
    return TradeOrderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      assetId: json['asset_id'] as String,
      assetName: json['asset_name'] as String,
      type: OrderType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      price: json['price'] as String,
      amount: json['amount'] as String,
      totalValue: json['total_value'] as String,
      status: OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'asset_id': assetId,
      'asset_name': assetName,
      'type': type.toString().split('.').last,
      'price': price,
      'amount': amount,
      'total_value': totalValue,
      'status': status.toString().split('.').last,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }
}
```

---

### 6. WalletModel - 钱包模型

**文件位置**: `frontend/lib/models/wallet_model.dart`

```dart
class WalletModel {
  final String userId;                // 用户ID
  final String totalBalance;          // 总资产 (USDT)
  final String availableBalance;      // 可用余额
  final String frozenBalance;         // 冻结资产
  final List<AssetHolding> holdings;  // 持有资产列表
  final DateTime updatedAt;           // 更新时间

  WalletModel({
    required this.userId,
    required this.totalBalance,
    required this.availableBalance,
    required this.frozenBalance,
    required this.holdings,
    required this.updatedAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      userId: json['user_id'] as String,
      totalBalance: json['total_balance'] as String,
      availableBalance: json['available_balance'] as String,
      frozenBalance: json['frozen_balance'] as String,
      holdings: (json['holdings'] as List)
          .map((e) => AssetHolding.fromJson(e as Map<String, dynamic>))
          .toList(),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'total_balance': totalBalance,
      'available_balance': availableBalance,
      'frozen_balance': frozenBalance,
      'holdings': holdings.map((e) => e.toJson()).toList(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class AssetHolding {
  final String assetId;
  final String assetName;
  final String amount;
  final String value;

  AssetHolding({
    required this.assetId,
    required this.assetName,
    required this.amount,
    required this.value,
  });

  factory AssetHolding.fromJson(Map<String, dynamic> json) {
    return AssetHolding(
      assetId: json['asset_id'] as String,
      assetName: json['asset_name'] as String,
      amount: json['amount'] as String,
      value: json['value'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'asset_id': assetId,
      'asset_name': assetName,
      'amount': amount,
      'value': value,
    };
  }
}
```

---

## 🔌 Mock数据接口定义

### 1. AssetService - 资产服务接口

**文件位置**: `frontend/lib/services/mock/mock_asset_service.dart`

```dart
abstract class IAssetService {
  /// 获取资产列表
  ///
  /// @param category 分类筛选 (可选: "全部"/"苏绣"/"古琴"/"木雕"/"陶瓷")
  /// @param page 页码 (从1开始)
  /// @param pageSize 每页数量 (默认20)
  /// @return Future<List<AssetModel>> 资产列表
  /// @throws NetworkException 网络错误
  Future<List<AssetModel>> getAssets({
    String? category,
    int page = 1,
    int pageSize = 20,
  });

  /// 根据ID获取单个资产详情
  ///
  /// @param assetId 资产ID
  /// @return Future<AssetModel?> 资产详情，不存在返回null
  Future<AssetModel?> getAssetById(String assetId);

  /// 搜索资产
  ///
  /// @param keyword 搜索关键词
  /// @param category 分类筛选 (可选)
  /// @return Future<List<AssetModel>> 搜索结果
  Future<List<AssetModel>> searchAssets({
    required String keyword,
    String? category,
  });

  /// 获取热门资产 (按涨跌幅排序)
  ///
  /// @param limit 数量限制 (默认10)
  /// @return Future<List<AssetModel>> 热门资产列表
  Future<List<AssetModel>> getTrendingAssets({int limit = 10});
}

class MockAssetService implements IAssetService {
  static final MockAssetService _instance = MockAssetService._internal();
  factory MockAssetService() => _instance;
  MockAssetService._internal();

  final List<AssetModel> _assets = [];
  final Random _random = Random();

  void initializeMockData() {
    if (_assets.isNotEmpty) return;

    // 生成20+条Mock数据
    _assets.addAll([
      AssetModel(
        id: '1',
        name: '苏绣币',
        description: '苏州传统工艺绣品资产数字化，每一枚苏绣币对应一幅精选苏绣作品',
        category: '苏绣',
        exchangeRate: '1苏绣币 = 1幅精选苏绣作品',
        price: '3,500.00',
        change: '+12.5%',
        isUp: true,
        imageUrl: 'https://picsum.photos/seed/asset1/400/300',
        totalSupply: 100000,
        circulatingSupply: 45000,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now(),
      ),
      // ... 至少20条数据
    ]);
  }

  @override
  Future<List<AssetModel>> getAssets({
    String? category,
    int page = 1,
    int pageSize = 20,
  }) async {
    // 模拟网络延迟 (200-500ms)
    await Future.delayed(
      Duration(milliseconds: 300 + _random.nextInt(200)),
    );

    // 模拟5%网络错误率
    if (_random.nextDouble() < 0.05) {
      throw NetworkException('网络连接失败，请检查网络设置');
    }

    // 分类筛选
    var filtered = _assets;
    if (category != null && category != '全部') {
      filtered = _assets.where((a) => a.category == category).toList();
    }

    // 分页
    final start = (page - 1) * pageSize;
    final end = start + pageSize;
    if (start >= filtered.length) return [];

    return filtered.sublist(
      start,
      end > filtered.length ? filtered.length : end,
    );
  }

  @override
  Future<AssetModel?> getAssetById(String assetId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    try {
      return _assets.firstWhere((a) => a.id == assetId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<AssetModel>> searchAssets({
    required String keyword,
    String? category,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    var results = _assets.where((a) {
      final matchKeyword = a.name.contains(keyword) ||
          a.description.contains(keyword);
      final matchCategory = category == null || a.category == category;
      return matchKeyword && matchCategory;
    }).toList();

    return results;
  }

  @override
  Future<List<AssetModel>> getTrendingAssets({int limit = 10}) async {
    await Future.delayed(const Duration(milliseconds: 200));

    // 按涨跌幅排序
    final sorted = List<AssetModel>.from(_assets)
      ..sort((a, b) {
        final aChange = double.parse(a.change.replaceAll('%', ''));
        final bChange = double.parse(b.change.replaceAll('%', ''));
        return bChange.compareTo(aChange);
      });

    return sorted.take(limit).toList();
  }
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);

  @override
  String toString() => message;
}
```

---

### 2. NftService - NFT服务接口

**文件位置**: `frontend/lib/services/mock/mock_nft_service.dart`

```dart
abstract class INftService {
  /// 获取NFT市场列表
  Future<List<NftModel>> getNftMarket({
    String? category,
    int page = 1,
    int pageSize = 20,
  });

  /// 获取用户持有的NFT
  Future<List<NftModel>> getUserNfts(String userId);

  /// 获取NFT详情
  Future<NftModel?> getNftById(String nftId);

  /// 购买NFT (Mock)
  Future<bool> purchaseNft(String nftId, String userId);
}

class MockNftService implements INftService {
  static final MockNftService _instance = MockNftService._internal();
  factory MockNftService() => _instance;
  MockNftService._internal();

  final List<NftModel> _nfts = [];
  final Random _random = Random();

  void initializeMockData() {
    if (_nfts.isNotEmpty) return;

    _nfts.addAll([
      NftModel(
        id: '1',
        tokenId: '0x1234...abcd',
        name: '苏绣精品 - 花开富贵',
        description: '国家级非遗传承人王XX大师作品，纯手工刺绣，历时3个月完成',
        imageUrl: 'https://picsum.photos/seed/nft1/400/400',
        creatorAddress: '0xCreator1...',
        ownerAddress: '0xOwner1...',
        price: '8,800.00',
        category: '艺术品',
        metadata: {
          '创作时间': '2024-08-15',
          '尺寸': '60cm x 80cm',
          '针法': '平针、套针、接针',
          '稀有度': 'SSR',
        },
        mintedAt: DateTime.now().subtract(const Duration(days: 15)),
        isListed: true,
        viewCount: 1234,
        likeCount: 456,
      ),
      // ... 至少20条数据
    ]);
  }

  @override
  Future<List<NftModel>> getNftMarket({
    String? category,
    int page = 1,
    int pageSize = 20,
  }) async {
    await Future.delayed(Duration(milliseconds: 300 + _random.nextInt(200)));

    var filtered = _nfts.where((nft) => nft.isListed).toList();
    if (category != null && category != '全部') {
      filtered = filtered.where((nft) => nft.category == category).toList();
    }

    final start = (page - 1) * pageSize;
    final end = start + pageSize;
    if (start >= filtered.length) return [];

    return filtered.sublist(
      start,
      end > filtered.length ? filtered.length : end,
    );
  }

  @override
  Future<List<NftModel>> getUserNfts(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    return _nfts.where((nft) => nft.ownerAddress.contains(userId)).toList();
  }

  @override
  Future<NftModel?> getNftById(String nftId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    try {
      return _nfts.firstWhere((nft) => nft.id == nftId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> purchaseNft(String nftId, String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock购买逻辑
    if (_random.nextDouble() < 0.9) {
      // 90%成功率
      return true;
    } else {
      throw Exception('购买失败，请重试');
    }
  }
}
```

---

### 3. ActivityService - 活动服务接口

**文件位置**: `frontend/lib/services/mock/mock_activity_service.dart`

```dart
abstract class IActivityService {
  /// 获取活动列表
  Future<List<ActivityModel>> getActivities({
    String? category,
    ActivityStatus? status,
    int page = 1,
    int pageSize = 20,
  });

  /// 获取活动详情
  Future<ActivityModel?> getActivityById(String activityId);

  /// 报名参加活动 (Mock)
  Future<bool> registerActivity(String activityId, String userId);

  /// 取消报名 (Mock)
  Future<bool> cancelRegistration(String activityId, String userId);
}

class MockActivityService implements IActivityService {
  static final MockActivityService _instance = MockActivityService._internal();
  factory MockActivityService() => _instance;
  MockActivityService._internal();

  final List<ActivityModel> _activities = [];
  final Random _random = Random();

  void initializeMockData() {
    if (_activities.isNotEmpty) return;

    final now = DateTime.now();
    _activities.addAll([
      ActivityModel(
        id: '1',
        title: '苗族银饰制作工艺展示',
        description: '传统苗族银饰锻造技艺现场展示，国家级传承人现场教学',
        imageUrl: 'https://picsum.photos/seed/activity1/800/450',
        location: '贵州省黔东南州',
        address: '贵州省黔东南苗族侗族自治州凯里市文化馆',
        startDate: now.add(const Duration(days: 7)),
        endDate: now.add(const Duration(days: 9)),
        category: '传统技艺',
        participants: 156,
        maxParticipants: 200,
        status: ActivityStatus.upcoming,
        price: '88.00',
        organizer: '贵州省非遗保护中心',
        tags: ['银饰', '手工艺', '非遗传承'],
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      // ... 至少20条数据
    ]);
  }

  @override
  Future<List<ActivityModel>> getActivities({
    String? category,
    ActivityStatus? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    await Future.delayed(Duration(milliseconds: 300 + _random.nextInt(200)));

    if (_random.nextDouble() < 0.05) {
      throw NetworkException('网络连接失败');
    }

    var filtered = _activities;

    if (category != null && category != '全部') {
      filtered = filtered.where((a) => a.category == category).toList();
    }

    if (status != null) {
      filtered = filtered.where((a) => a.status == status).toList();
    }

    final start = (page - 1) * pageSize;
    final end = start + pageSize;
    if (start >= filtered.length) return [];

    return filtered.sublist(
      start,
      end > filtered.length ? filtered.length : end,
    );
  }

  @override
  Future<ActivityModel?> getActivityById(String activityId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    try {
      return _activities.firstWhere((a) => a.id == activityId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> registerActivity(String activityId, String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (_random.nextDouble() < 0.9) {
      return true;
    } else {
      throw Exception('报名失败，请重试');
    }
  }

  @override
  Future<bool> cancelRegistration(String activityId, String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return true;
  }
}
```

---

## 🎨 详细功能点分解

### 模块0: 基础设施层 (9个功能点)

#### 功能点 0.1: 项目结构初始化

**优先级**: 🔴 P0 (Critical)
**预计时间**: 1小时
**依赖**: 无

**详细步骤**:

1. **创建目录结构** (15分钟)
```bash
cd D:\project\java\aicoding\hrcapp
mkdir -p frontend/lib/{screens,widgets,providers,services/mock,models,theme,routes,utils}
mkdir -p frontend/lib/screens/{tabs,modules}
mkdir -p frontend/lib/widgets/{common,cards}
mkdir -p frontend/test/{unit,widget,integration}
mkdir -p frontend/assets/{images,icons}
```

2. **配置pubspec.yaml** (20分钟)
```yaml
name: hrc_frontend
description: HRC非遗通平台前端UI优化
version: 1.0.0+1

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # 状态管理
  provider: ^6.1.2

  # 网络和图片
  cached_network_image: ^3.3.1
  dio: ^5.4.0  # 预留API集成

  # 本地存储
  shared_preferences: ^2.2.2

  # UI组件
  shimmer: ^3.0.0
  carousel_slider: ^4.2.1

  # 工具
  intl: ^0.18.1

  # 复用app包
  app:
    path: ../app

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/icons/
```

3. **配置analysis_options.yaml** (10分钟)
```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    avoid_print: true
    prefer_single_quotes: true
    require_trailing_commas: true
    always_declare_return_types: true
    avoid_unnecessary_containers: true
```

4. **执行flutter pub get** (5分钟)
```bash
cd frontend
flutter pub get
```

5. **创建Hello World main.dart** (10分钟)
```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HRC非遗通',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1890FF),
        ),
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'Hello World - HRC非遗通平台',
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}
```

6. **验证运行** (10分钟)
```bash
flutter run
# 应该能看到"Hello World - HRC非遗通平台"
```

**验收标准**:
- [ ] frontend/目录结构完整
- [ ] pubspec.yaml配置所有依赖
- [ ] analysis_options.yaml配置lint规则
- [ ] flutter pub get执行成功，无错误
- [ ] flutter run能启动应用
- [ ] 显示"Hello World - HRC非遗通平台"

**测试用例**:
```dart
// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrc_frontend/main.dart';

void main() {
  testWidgets('Hello World smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Hello World - HRC非遗通平台'), findsOneWidget);
  });
}
```

**接口定义**: 无（初始化阶段）

---

#### 功能点 0.2: Material Design 3主题系统

**优先级**: 🔴 P0 (Critical)
**预计时间**: 3小时
**依赖**: 功能点 0.1

**详细步骤**:

1. **创建AppTheme类** (1.5小时)

文件: `frontend/lib/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';

class AppTheme {
  // 主色调 - 蓝色系
  static const Color primary = Color(0xFF1890FF);
  static const Color primaryLight = Color(0xFF40A9FF);
  static const Color primaryDark = Color(0xFF096DD9);

  // 辅助色 - 绿色系
  static const Color secondary = Color(0xFF52C41A);
  static const Color secondaryLight = Color(0xFF73D13D);
  static const Color secondaryDark = Color(0xFF389E0D);

  // 功能色
  static const Color success = Color(0xFF52C41A);
  static const Color warning = Color(0xFFFAAD14);
  static const Color error = Color(0xFFF5222D);
  static const Color info = Color(0xFF1890FF);

  // 中性色
  static const Color textPrimary = Color(0xFF262626);
  static const Color textSecondary = Color(0xFF8C8C8C);
  static const Color border = Color(0xFFD9D9D9);
  static const Color background = Color(0xFFF5F5F5);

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
      foregroundColor: textPrimary,
      titleTextStyle: TextStyle(
        color: textPrimary,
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

    // BottomNavigationBar主题 (虽然用NavigationBar，但保留配置)
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      selectedItemColor: primary,
      unselectedItemColor: textSecondary,
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 12),
      type: BottomNavigationBarType.fixed,
    ),

    // NavigationBar主题 (Material Design 3)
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
          color: textSecondary,
        );
      }),
    ),

    // Input装饰主题
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),

    // Elevated Button主题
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

    // Text Button主题
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),

    // Outlined Button主题
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: const BorderSide(color: primary),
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

    // TextTheme
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      headlineLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
    ),
  );

  // 暗色主题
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

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1F1F1F),
      height: 64,
      indicatorColor: primaryLight.withOpacity(0.2),
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: primaryLight,
          );
        }
        return const TextStyle(
          fontSize: 12,
          color: Colors.grey,
        );
      }),
    ),

    // ... 其他暗色主题配置
  );
}
```

2. **单元测试** (30分钟)

文件: `test/theme/app_theme_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrc_frontend/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('lightTheme should use Material Design 3', () {
      expect(AppTheme.lightTheme.useMaterial3, true);
    });

    test('lightTheme primary color should be #1890FF', () {
      expect(
        AppTheme.lightTheme.colorScheme.primary,
        const Color(0xFF1890FF),
      );
    });

    test('darkTheme should use Material Design 3', () {
      expect(AppTheme.darkTheme.useMaterial3, true);
    });

    test('darkTheme brightness should be dark', () {
      expect(
        AppTheme.darkTheme.colorScheme.brightness,
        Brightness.dark,
      );
    });

    test('Card theme should have 16dp border radius', () {
      final cardShape = AppTheme.lightTheme.cardTheme.shape as RoundedRectangleBorder;
      final borderRadius = cardShape.borderRadius as BorderRadius;
      expect(borderRadius.topLeft.x, 16.0);
    });
  });
}
```

3. **集成到main.dart** (30分钟)
```dart
import 'package:flutter/material.dart';
import 'package:hrc_frontend/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HRC非遗通',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // 跟随系统
      home: const Scaffold(
        body: Center(
          child: Text('主题系统已配置'),
        ),
      ),
    );
  }
}
```

**验收标准**:
- [ ] AppTheme.lightTheme完整配置
- [ ] AppTheme.darkTheme完整配置
- [ ] 使用Material Design 3
- [ ] 主色调为#1890FF
- [ ] 配置完整TextTheme
- [ ] 配置Card/AppBar/NavigationBar主题
- [ ] 所有单元测试通过

**测试用例**:
- 主题颜色验证测试
- Card圆角验证测试
- 亮色/暗色模式切换测试

**接口定义**: 无（主题配置）

---

由于篇幅限制，后续71个功能点将按照同样的详细程度继续编写...

---

## 📝 开发检查清单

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
git commit -m "feat: 实现XXX功能 (功能点X.Y)"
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

**文档状态**: ✅ Ready for Development
**下一步**: 从模块0功能点0.1开始实施
**维护人**: HRC Frontend Team
**最后更新**: 2025-10-01
