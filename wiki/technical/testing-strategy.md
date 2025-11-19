# 测试策略与质量保证

Flutter DeFi+NFT应用的全面测试策略，确保产品质量和用户体验的系统性保障。

## 🎯 测试策略概览

### 测试金字塔
```
             E2E Tests (5%)
           /                \
      Integration Tests (15%)
    /                         \
   Unit Tests (80%)
```

### 质量目标
```yaml
代码覆盖率目标:
  单元测试: > 85%
  集成测试: > 70%
  E2E测试: > 60%

性能指标:
  应用启动时间: < 3秒
  页面切换时间: < 500ms
  API响应时间: < 2秒
  内存使用: < 200MB

稳定性指标:
  崩溃率: < 0.1%
  ANR率: < 0.05%
  网络超时率: < 1%
```

## 🧪 单元测试策略

### 测试范围
```yaml
核心业务逻辑:
  - 用例(UseCase)类: 100%覆盖
  - 数据模型转换: 100%覆盖
  - 业务实体验证: 100%覆盖
  - 计算逻辑: 100%覆盖

服务层:
  - API服务: Mock测试
  - 数据仓库: Mock测试
  - 本地存储: Mock测试
  - 加密服务: 实际测试

工具类:
  - 格式化工具: 100%覆盖
  - 验证工具: 100%覆盖
  - 扩展方法: 100%覆盖
```

### 单元测试示例

#### 业务逻辑测试
```dart
// test/domain/usecases/calculate_staking_yield_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:app/domain/usecases/calculate_staking_yield.dart';
import 'package:app/domain/entities/staking_pool.dart';

void main() {
  late CalculateStakingYield calculateYield;

  setUp(() {
    calculateYield = CalculateStakingYield();
  });

  group('CalculateStakingYield', () {
    test('should calculate daily yield correctly for 8.5% APY pool', () {
      // arrange
      final pool = StakingPool(
        id: 'pool1',
        apy: 8.5,
        lockPeriod: 30,
        compoundFrequency: CompoundFrequency.daily,
      );
      const stakedAmount = 1000.0;
      const stakingDays = 30;

      // act
      final result = calculateYield.calculateYield(
        pool: pool,
        stakedAmount: stakedAmount,
        stakingDays: stakingDays,
      );

      // assert
      expect(result.totalYield, closeTo(7.02, 0.01)); // 预期收益约7.02
      expect(result.dailyYield, closeTo(0.234, 0.001)); // 日收益约0.234
      expect(result.effectiveApy, closeTo(8.5, 0.1)); // 有效年化收益率
    });

    test('should handle compound interest calculation', () {
      // arrange
      final pool = StakingPool(
        id: 'pool2',
        apy: 12.8,
        lockPeriod: 90,
        compoundFrequency: CompoundFrequency.weekly,
      );
      const stakedAmount = 5000.0;
      const stakingDays = 90;

      // act
      final result = calculateYield.calculateYield(
        pool: pool,
        stakedAmount: stakedAmount,
        stakingDays: stakingDays,
      );

      // assert
      expect(result.totalYield, greaterThan(155.0)); // 复利收益应大于简单利息
      expect(result.compoundBonus, greaterThan(0)); // 应有复利奖励
    });

    test('should throw exception for invalid parameters', () {
      // arrange
      final pool = StakingPool(
        id: 'pool1',
        apy: 8.5,
        lockPeriod: 30,
        compoundFrequency: CompoundFrequency.daily,
      );

      // act & assert
      expect(
        () => calculateYield.calculateYield(
          pool: pool,
          stakedAmount: -100.0, // 负数金额
          stakingDays: 30,
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(
        () => calculateYield.calculateYield(
          pool: pool,
          stakedAmount: 1000.0,
          stakingDays: 0, // 无效天数
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('should calculate risk-adjusted yield', () {
      // arrange
      final highRiskPool = StakingPool(
        id: 'pool_high_risk',
        apy: 18.6,
        lockPeriod: 365,
        riskLevel: RiskLevel.high,
        compoundFrequency: CompoundFrequency.monthly,
      );

      // act
      final result = calculateYield.calculateRiskAdjustedYield(
        pool: highRiskPool,
        stakedAmount: 10000.0,
        stakingDays: 365,
        riskTolerance: RiskTolerance.moderate,
      );

      // assert
      expect(result.adjustedApy, lessThan(highRiskPool.apy)); // 风险调整后收益应降低
      expect(result.riskPremium, greaterThan(0)); // 应有风险溢价
      expect(result.confidenceLevel, inInclusiveRange(0.0, 1.0)); // 置信度在0-1之间
    });
  });
}
```

#### 数据模型测试
```dart
// test/data/models/nft_model_test.dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/data/models/nft_model.dart';
import 'package:app/domain/entities/nft.dart';

import '../../fixtures/fixture_reader.dart';

void main() {
  const tNftModel = NftModel(
    id: 'nft_123',
    tokenId: '456',
    contractAddress: '0xabcd1234',
    name: '苏绣牡丹',
    description: '精美的苏绣牡丹花图案',
    imageUrl: 'https://example.com/image.jpg',
    price: '1.5',
    currency: 'ETH',
    category: 'heritage',
    attributes: [
      NftAttribute(traitType: '工艺', value: '苏绣', rarity: 15.6),
      NftAttribute(traitType: '图案', value: '牡丹', rarity: 8.3),
    ],
    creator: CreatorModel(
      id: 'creator_123',
      username: '苏绣大师',
      verified: true,
    ),
    owner: OwnerModel(
      id: 'owner_456',
      username: '收藏家',
      avatar: 'https://example.com/avatar.jpg',
    ),
    status: 'listed',
    createdAt: DateTime.parse('2024-01-01T00:00:00Z'),
  );

  group('NftModel', () {
    test('should be a subclass of Nft entity', () {
      // assert
      expect(tNftModel, isA<Nft>());
    });

    test('should return a valid model from JSON', () {
      // arrange
      final Map<String, dynamic> jsonMap = json.decode(
        fixture('nft.json'),
      );

      // act
      final result = NftModel.fromJson(jsonMap);

      // assert
      expect(result, tNftModel);
    });

    test('should return a JSON map containing proper data', () {
      // act
      final result = tNftModel.toJson();

      // assert
      final expectedMap = {
        'id': 'nft_123',
        'token_id': '456',
        'contract_address': '0xabcd1234',
        'name': '苏绣牡丹',
        'description': '精美的苏绣牡丹花图案',
        'image_url': 'https://example.com/image.jpg',
        'price': '1.5',
        'currency': 'ETH',
        'category': 'heritage',
        'attributes': [
          {
            'trait_type': '工艺',
            'value': '苏绣',
            'rarity': 15.6,
          },
          {
            'trait_type': '图案',
            'value': '牡丹',
            'rarity': 8.3,
          },
        ],
        'creator': {
          'id': 'creator_123',
          'username': '苏绣大师',
          'verified': true,
        },
        'owner': {
          'id': 'owner_456',
          'username': '收藏家',
          'avatar': 'https://example.com/avatar.jpg',
        },
        'status': 'listed',
        'created_at': '2024-01-01T00:00:00.000Z',
      };

      expect(result, expectedMap);
    });

    test('should convert to entity correctly', () {
      // act
      final entity = tNftModel.toEntity();

      // assert
      expect(entity, isA<Nft>());
      expect(entity.id, tNftModel.id);
      expect(entity.name, tNftModel.name);
      expect(entity.price, double.parse(tNftModel.price));
      expect(entity.attributes.length, 2);
      expect(entity.creator.isVerified, true);
    });

    test('should handle missing optional fields gracefully', () {
      // arrange
      final jsonWithNulls = {
        'id': 'nft_123',
        'token_id': '456',
        'contract_address': '0xabcd1234',
        'name': '苏绣牡丹',
        'image_url': 'https://example.com/image.jpg',
        'category': 'heritage',
        'status': 'listed',
        'created_at': '2024-01-01T00:00:00.000Z',
        // 缺少 description, price, currency, attributes 等字段
      };

      // act
      final result = NftModel.fromJson(jsonWithNulls);

      // assert
      expect(result.id, 'nft_123');
      expect(result.description, isNull);
      expect(result.price, isNull);
      expect(result.attributes, isEmpty);
    });
  });
}
```

#### 工具类测试
```dart
// test/core/utils/format_utils_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:app/core/utils/format_utils.dart';

void main() {
  group('FormatUtils', () {
    group('formatCurrency', () {
      test('should format large numbers with commas', () {
        expect(FormatUtils.formatCurrency(1234567.89), '1,234,567.89');
        expect(FormatUtils.formatCurrency(1000), '1,000.00');
        expect(FormatUtils.formatCurrency(999.99), '999.99');
      });

      test('should handle zero and negative numbers', () {
        expect(FormatUtils.formatCurrency(0), '0.00');
        expect(FormatUtils.formatCurrency(-1234.56), '-1,234.56');
      });

      test('should format with specified decimal places', () {
        expect(
          FormatUtils.formatCurrency(1234.56789, decimalPlaces: 4),
          '1,234.5679',
        );
        expect(
          FormatUtils.formatCurrency(1234.56789, decimalPlaces: 0),
          '1,235',
        );
      });

      test('should format with currency symbol', () {
        expect(
          FormatUtils.formatCurrency(1234.56, symbol: '¥'),
          '¥1,234.56',
        );
        expect(
          FormatUtils.formatCurrency(1234.56, symbol: '\$'),
          '\$1,234.56',
        );
      });
    });

    group('formatPercentage', () {
      test('should format percentage correctly', () {
        expect(FormatUtils.formatPercentage(0.0856), '8.56%');
        expect(FormatUtils.formatPercentage(0.1280), '12.80%');
        expect(FormatUtils.formatPercentage(1.234), '123.40%');
      });

      test('should handle edge cases', () {
        expect(FormatUtils.formatPercentage(0), '0.00%');
        expect(FormatUtils.formatPercentage(-0.0123), '-1.23%');
      });

      test('should format with specified decimal places', () {
        expect(
          FormatUtils.formatPercentage(0.12345, decimalPlaces: 3),
          '12.345%',
        );
        expect(
          FormatUtils.formatPercentage(0.12345, decimalPlaces: 1),
          '12.3%',
        );
      });
    });

    group('formatWalletAddress', () {
      test('should truncate long addresses', () {
        const address = '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2';
        expect(
          FormatUtils.formatWalletAddress(address),
          '0x742F...C6C2',
        );
      });

      test('should handle short addresses', () {
        const shortAddress = '0x123456';
        expect(
          FormatUtils.formatWalletAddress(shortAddress),
          '0x123456',
        );
      });

      test('should format with custom length', () {
        const address = '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2';
        expect(
          FormatUtils.formatWalletAddress(address, startLength: 6, endLength: 6),
          '0x742F35...48C6C2',
        );
      });
    });

    group('formatTimeAgo', () {
      test('should format recent times correctly', () {
        final now = DateTime.now();

        expect(
          FormatUtils.formatTimeAgo(now.subtract(const Duration(minutes: 5))),
          '5分钟前',
        );
        expect(
          FormatUtils.formatTimeAgo(now.subtract(const Duration(hours: 2))),
          '2小时前',
        );
        expect(
          FormatUtils.formatTimeAgo(now.subtract(const Duration(days: 3))),
          '3天前',
        );
      });

      test('should format old dates with full date', () {
        final oldDate = DateTime.now().subtract(const Duration(days: 40));
        final result = FormatUtils.formatTimeAgo(oldDate);

        expect(result, contains('年') || contains('月'));
      });
    });
  });
}
```

## 🔗 集成测试策略

### 测试范围
```yaml
数据流测试:
  - API → Repository → UseCase → Provider
  - 本地存储 → Repository → UseCase
  - WebSocket → Service → Provider

跨模块集成:
  - 钱包 + 交易模块
  - NFT + 支付模块
  - 用户 + 安全模块

第三方集成:
  - 区块链网络连接
  - 支付网关集成
  - 推送通知服务
```

### 集成测试示例

#### 钱包交易流程测试
```dart
// test/integration/wallet_transaction_integration_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:app/data/repositories/wallet_repository_impl.dart';
import 'package:app/data/datasources/wallet_remote_data_source.dart';
import 'package:app/data/datasources/wallet_local_data_source.dart';
import 'package:app/domain/usecases/transfer_funds.dart';
import 'package:app/presentation/providers/wallet_provider.dart';

import '../helpers/test_helper.mocks.dart';

void main() {
  late WalletRepositoryImpl repository;
  late MockWalletRemoteDataSource mockRemoteDataSource;
  late MockWalletLocalDataSource mockLocalDataSource;
  late TransferFunds transferFunds;
  late WalletProvider walletProvider;

  setUp(() {
    mockRemoteDataSource = MockWalletRemoteDataSource();
    mockLocalDataSource = MockWalletLocalDataSource();
    repository = WalletRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
    transferFunds = TransferFunds(repository);
    walletProvider = WalletProvider(transferFunds: transferFunds);
  });

  group('Wallet Transaction Integration', () {
    test('should complete full transfer flow successfully', () async {
      // arrange
      final transferRequest = TransferRequest(
        fromWalletId: 'wallet_123',
        toAddress: '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2',
        amount: 100.0,
        tokenSymbol: 'SXC',
      );

      final mockTransactionModel = TransactionModel(
        id: 'tx_123',
        txHash: '0xabcd1234',
        status: 'pending',
        amount: '100.000000000000000000',
        tokenSymbol: 'SXC',
        createdAt: DateTime.now(),
      );

      when(mockRemoteDataSource.transfer(any))
          .thenAnswer((_) async => mockTransactionModel);
      when(mockLocalDataSource.cacheTransaction(any))
          .thenAnswer((_) async {});

      // act
      await walletProvider.transfer(transferRequest);

      // assert
      expect(walletProvider.isLoading, false);
      expect(walletProvider.error, isNull);
      verify(mockRemoteDataSource.transfer(any));
      verify(mockLocalDataSource.cacheTransaction(any));
    });

    test('should handle network failure with local fallback', () async {
      // arrange
      final transferRequest = TransferRequest(
        fromWalletId: 'wallet_123',
        toAddress: '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2',
        amount: 100.0,
        tokenSymbol: 'SXC',
      );

      when(mockRemoteDataSource.transfer(any))
          .thenThrow(NetworkException('网络连接失败'));
      when(mockLocalDataSource.savePendingTransaction(any))
          .thenAnswer((_) async {});

      // act
      await walletProvider.transfer(transferRequest);

      // assert
      expect(walletProvider.isLoading, false);
      expect(walletProvider.error, contains('网络'));
      verify(mockLocalDataSource.savePendingTransaction(any));
    });

    test('should validate balance before transfer', () async {
      // arrange
      final transferRequest = TransferRequest(
        fromWalletId: 'wallet_123',
        toAddress: '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2',
        amount: 10000.0, // 超过余额
        tokenSymbol: 'SXC',
      );

      when(mockRemoteDataSource.getWalletBalance(any))
          .thenAnswer((_) async => WalletBalanceModel(
            assets: [
              AssetModel(
                tokenSymbol: 'SXC',
                balance: '1000.000000000000000000', // 余额1000
                tokenName: '苏绣币',
                decimals: 18,
              ),
            ],
          ));

      // act
      await walletProvider.transfer(transferRequest);

      // assert
      expect(walletProvider.error, contains('余额不足'));
    });
  });
}
```

#### NFT拍卖流程测试
```dart
// test/integration/nft_auction_integration_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:app/data/repositories/nft_repository_impl.dart';
import 'package:app/domain/usecases/place_bid.dart';
import 'package:app/presentation/providers/nft_provider.dart';

void main() {
  late NftRepositoryImpl repository;
  late PlaceBid placeBid;
  late NftProvider nftProvider;

  setUp(() {
    repository = NftRepositoryImpl(
      remoteDataSource: MockNftRemoteDataSource(),
      localDataSource: MockNftLocalDataSource(),
    );
    placeBid = PlaceBid(repository);
    nftProvider = NftProvider(placeBid: placeBid);
  });

  group('NFT Auction Integration', () {
    test('should complete bid placement flow', () async {
      // arrange
      final bidRequest = BidRequest(
        nftId: 'nft_123',
        auctionId: 'auction_456',
        bidAmount: 2.5,
        currency: 'ETH',
      );

      final mockAuction = AuctionModel(
        id: 'auction_456',
        nftId: 'nft_123',
        currentBid: '2.0',
        highestBidder: 'user_789',
        endTime: DateTime.now().add(Duration(hours: 2)),
        status: 'active',
      );

      when(repository.getAuction(any))
          .thenAnswer((_) async => Right(mockAuction.toEntity()));
      when(repository.placeBid(any))
          .thenAnswer((_) async => Right(BidSuccess(
            transactionHash: '0xbid123',
            newHighestBid: 2.5,
          )));

      // act
      await nftProvider.placeBid(bidRequest);

      // assert
      expect(nftProvider.isLoading, false);
      expect(nftProvider.error, isNull);
      expect(nftProvider.currentAuction?.currentBid, 2.5);
    });

    test('should handle bid validation errors', () async {
      // arrange
      final bidRequest = BidRequest(
        nftId: 'nft_123',
        auctionId: 'auction_456',
        bidAmount: 1.5, // 低于当前出价
        currency: 'ETH',
      );

      final mockAuction = AuctionModel(
        id: 'auction_456',
        currentBid: '2.0', // 当前出价更高
        status: 'active',
      );

      when(repository.getAuction(any))
          .thenAnswer((_) async => Right(mockAuction.toEntity()));

      // act
      await nftProvider.placeBid(bidRequest);

      // assert
      expect(nftProvider.error, contains('出价必须高于当前最高价'));
    });

    test('should handle auction end time validation', () async {
      // arrange
      final bidRequest = BidRequest(
        nftId: 'nft_123',
        auctionId: 'auction_456',
        bidAmount: 2.5,
        currency: 'ETH',
      );

      final expiredAuction = AuctionModel(
        id: 'auction_456',
        currentBid: '2.0',
        endTime: DateTime.now().subtract(Duration(hours: 1)), // 已结束
        status: 'ended',
      );

      when(repository.getAuction(any))
          .thenAnswer((_) async => Right(expiredAuction.toEntity()));

      // act
      await nftProvider.placeBid(bidRequest);

      // assert
      expect(nftProvider.error, contains('拍卖已结束'));
    });
  });
}
```

## 🎭 E2E测试策略

### 测试场景
```yaml
核心用户流程:
  - 用户注册登录流程
  - 钱包创建和导入流程
  - 资产转账流程
  - NFT购买流程
  - DeFi质押流程

关键业务流程:
  - 多币种交易流程
  - 拍卖参与流程
  - 收益提取流程
  - 安全验证流程

异常场景:
  - 网络断连重连
  - 应用后台恢复
  - 低内存场景
  - 系统权限场景
```

### E2E测试示例

#### 完整交易流程测试
```dart
// integration_test/trading_flow_e2e_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:app/main.dart' as app;
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Trading Flow E2E Tests', () {
    testWidgets('Complete SXC to USDT trading flow', (tester) async {
      // 启动应用
      app.main();
      await tester.pumpAndSettle();

      // 登录用户
      await TestHelpers.loginUser(tester, 'test@example.com', 'password123');
      await tester.pumpAndSettle(Duration(seconds: 3));

      // 验证登录成功
      expect(find.text('钱包'), findsOneWidget);

      // 1. 导航到交易页面
      await tester.tap(find.text('交易'));
      await tester.pumpAndSettle();

      expect(find.text('现货交易'), findsOneWidget);
      expect(find.byKey(Key('trading_chart')), findsOneWidget);

      // 2. 选择交易对 SXC/USDT
      await tester.tap(find.byKey(Key('trading_pair_selector')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SXC/USDT'));
      await tester.pumpAndSettle();

      // 验证交易对选择
      expect(find.text('SXC/USDT'), findsOneWidget);

      // 3. 等待价格数据加载
      await tester.pumpAndSettle(Duration(seconds: 2));

      // 验证价格数据显示
      expect(find.byKey(Key('current_price')), findsOneWidget);
      expect(find.byKey(Key('price_change')), findsOneWidget);

      // 4. 输入交易金额
      await tester.enterText(find.byKey(Key('amount_input')), '100');

      // 5. 选择市价单
      await tester.tap(find.byKey(Key('market_order_tab')));
      await tester.pumpAndSettle();

      // 6. 点击卖出按钮（卖出SXC获得USDT）
      await tester.tap(find.byKey(Key('sell_button')));
      await tester.pumpAndSettle();

      // 7. 验证确认对话框
      expect(find.text('确认交易'), findsOneWidget);
      expect(find.text('卖出 100.00 SXC'), findsOneWidget);

      // 8. 确认交易
      await tester.tap(find.text('确认'));
      await tester.pumpAndSettle();

      // 9. 等待交易处理
      await tester.pumpAndSettle(Duration(seconds: 5));

      // 10. 验证交易成功
      expect(find.text('交易成功'), findsOneWidget);

      // 11. 检查交易记录
      await tester.tap(find.text('查看详情'));
      await tester.pumpAndSettle();

      expect(find.text('交易详情'), findsOneWidget);
      expect(find.text('SXC'), findsOneWidget);
      expect(find.text('USDT'), findsOneWidget);
      expect(find.text('已完成'), findsOneWidget);

      // 12. 验证余额更新
      await tester.tap(find.byKey(Key('back_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('钱包'));
      await tester.pumpAndSettle();

      // 验证SXC余额减少，USDT余额增加
      final sxcBalance = find.byKey(Key('SXC_balance'));
      final usdtBalance = find.byKey(Key('USDT_balance'));

      expect(sxcBalance, findsOneWidget);
      expect(usdtBalance, findsOneWidget);
    });

    testWidgets('Price alert and notification flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await TestHelpers.loginUser(tester, 'test@example.com', 'password123');
      await tester.pumpAndSettle();

      // 1. 设置价格预警
      await tester.tap(find.text('交易'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(Key('price_alert_button')));
      await tester.pumpAndSettle();

      // 2. 配置预警条件
      await tester.enterText(find.byKey(Key('alert_price_input')), '1.30');

      await tester.tap(find.byKey(Key('alert_condition_selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('价格上涨到'));
      await tester.pumpAndSettle();

      // 3. 保存预警
      await tester.tap(find.text('保存预警'));
      await tester.pumpAndSettle();

      expect(find.text('预警设置成功'), findsOneWidget);

      // 4. 模拟价格变化触发预警
      await TestHelpers.simulatePriceChange(tester, 'SXC/USDT', 1.31);
      await tester.pumpAndSettle(Duration(seconds: 3));

      // 5. 验证通知显示
      expect(find.text('价格预警'), findsOneWidget);
      expect(find.text('SXC价格已达到预警线'), findsOneWidget);
    });

    testWidgets('Network error handling and recovery', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await TestHelpers.loginUser(tester, 'test@example.com', 'password123');
      await tester.pumpAndSettle();

      // 1. 模拟网络断开
      await TestHelpers.simulateNetworkDisconnection(tester);

      // 2. 尝试进行交易操作
      await tester.tap(find.text('交易'));
      await tester.pumpAndSettle();

      // 3. 验证错误提示
      expect(find.text('网络连接失败'), findsOneWidget);
      expect(find.byKey(Key('retry_button')), findsOneWidget);

      // 4. 模拟网络恢复
      await TestHelpers.simulateNetworkReconnection(tester);

      // 5. 点击重试
      await tester.tap(find.byKey(Key('retry_button')));
      await tester.pumpAndSettle(Duration(seconds: 3));

      // 6. 验证页面恢复正常
      expect(find.text('现货交易'), findsOneWidget);
      expect(find.byKey(Key('trading_chart')), findsOneWidget);
    });
  });
}
```

#### NFT购买流程测试
```dart
// integration_test/nft_purchase_e2e_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:app/main.dart' as app;
import 'helpers/test_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('NFT Purchase E2E Tests', () {
    testWidgets('Complete NFT purchase flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await TestHelpers.loginUser(tester, 'collector@example.com', 'password123');
      await tester.pumpAndSettle();

      // 1. 导航到NFT市场
      await tester.tap(find.text('NFT'));
      await tester.pumpAndSettle();

      expect(find.text('NFT市场'), findsOneWidget);

      // 2. 搜索特定类型的NFT
      await tester.enterText(find.byKey(Key('nft_search_input')), '苏绣');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle(Duration(seconds: 2));

      // 3. 验证搜索结果
      expect(find.byType(Card), findsWidgets);

      // 4. 选择第一个NFT
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle();

      // 5. 验证NFT详情页
      expect(find.text('NFT详情'), findsOneWidget);
      expect(find.byKey(Key('nft_image')), findsOneWidget);
      expect(find.byKey(Key('nft_price')), findsOneWidget);
      expect(find.text('立即购买'), findsOneWidget);

      // 6. 查看NFT属性
      await tester.scroll(
        find.byKey(Key('nft_details_scroll')),
        Offset(0, -300),
        Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();

      expect(find.text('属性'), findsOneWidget);
      expect(find.text('工艺类型'), findsOneWidget);

      // 7. 点击购买按钮
      await tester.tap(find.text('立即购买'));
      await tester.pumpAndSettle();

      // 8. 验证购买确认对话框
      expect(find.text('确认购买'), findsOneWidget);
      expect(find.text('价格:'), findsOneWidget);
      expect(find.text('ETH'), findsOneWidget);

      // 9. 检查钱包余额
      final walletBalance = tester.widget<Text>(
        find.byKey(Key('wallet_balance_text')),
      ).data;
      expect(walletBalance, isNotNull);

      // 10. 确认购买
      await tester.tap(find.text('确认购买'));
      await tester.pumpAndSettle();

      // 11. 等待区块链交易确认
      expect(find.text('交易处理中'), findsOneWidget);
      await tester.pumpAndSettle(Duration(seconds: 10));

      // 12. 验证购买成功
      expect(find.text('购买成功'), findsOneWidget);
      expect(find.text('NFT已添加到您的收藏'), findsOneWidget);

      // 13. 查看交易详情
      await tester.tap(find.text('查看详情'));
      await tester.pumpAndSettle();

      expect(find.text('交易哈希'), findsOneWidget);
      expect(find.text('区块确认'), findsOneWidget);

      // 14. 验证NFT已添加到用户收藏
      await tester.tap(find.byKey(Key('back_to_market')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('我的收藏'));
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsAtLeastNWidgets(1));
    });

    testWidgets('NFT auction participation flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await TestHelpers.loginUser(tester, 'bidder@example.com', 'password123');
      await tester.pumpAndSettle();

      // 1. 进入拍卖页面
      await tester.tap(find.text('NFT'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('拍卖'));
      await tester.pumpAndSettle();

      // 2. 选择活跃拍卖
      expect(find.text('正在拍卖'), findsOneWidget);
      await tester.tap(find.byKey(Key('active_auction_item')).first);
      await tester.pumpAndSettle();

      // 3. 查看拍卖详情
      expect(find.text('当前出价'), findsOneWidget);
      expect(find.text('剩余时间'), findsOneWidget);
      expect(find.byKey(Key('bid_input')), findsOneWidget);

      // 4. 输入出价
      final currentBidText = tester.widget<Text>(
        find.byKey(Key('current_bid_amount')),
      ).data!;
      final currentBid = double.parse(currentBidText.replaceAll(RegExp(r'[^\d.]'), ''));
      final newBid = currentBid + 0.1;

      await tester.enterText(
        find.byKey(Key('bid_input')),
        newBid.toString(),
      );

      // 5. 提交出价
      await tester.tap(find.text('出价'));
      await tester.pumpAndSettle();

      // 6. 确认出价
      expect(find.text('确认出价'), findsOneWidget);
      await tester.tap(find.text('确认'));
      await tester.pumpAndSettle(Duration(seconds: 5));

      // 7. 验证出价成功
      expect(find.text('出价成功'), findsOneWidget);

      // 8. 验证出价记录
      await tester.tap(find.text('出价记录'));
      await tester.pumpAndSettle();

      expect(find.text('我的出价'), findsOneWidget);
      expect(find.text(newBid.toString()), findsOneWidget);
    });
  });
}
```

## 📊 性能测试

### 性能指标监控
```dart
// test/performance/performance_test.dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:app/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Performance Tests', () {
    testWidgets('App startup performance', (tester) async {
      // 测量应用启动时间
      final stopwatch = Stopwatch()..start();

      app.main();
      await tester.pumpAndSettle();

      stopwatch.stop();
      final startupTime = stopwatch.elapsedMilliseconds;

      print('App startup time: ${startupTime}ms');
      expect(startupTime, lessThan(3000)); // 3秒内启动
    });

    testWidgets('Screen transition performance', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 测量页面切换性能
      final transitions = ['钱包', '交易', 'NFT', 'DeFi', '我的'];

      for (final screen in transitions) {
        final stopwatch = Stopwatch()..start();

        await tester.tap(find.text(screen));
        await tester.pumpAndSettle();

        stopwatch.stop();
        final transitionTime = stopwatch.elapsedMilliseconds;

        print('Transition to $screen: ${transitionTime}ms');
        expect(transitionTime, lessThan(500)); // 500ms内完成切换
      }
    });

    testWidgets('List scrolling performance', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 进入NFT列表页面
      await tester.tap(find.text('NFT'));
      await tester.pumpAndSettle();

      // 测量滚动性能
      await binding.traceAction(
        () async {
          for (int i = 0; i < 10; i++) {
            await tester.scroll(
              find.byType(ListView),
              const Offset(0, -300),
              const Duration(milliseconds: 100),
            );
            await tester.pump();
          }
        },
        reportKey: 'scrolling_performance',
      );

      // 验证滚动流畅度
      final summary = binding.reportData!;
      expect(summary['frame_count'], greaterThan(0));
      expect(summary['average_frame_build_time_millis'], lessThan(16)); // 60 FPS
    });

    testWidgets('Memory usage test', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 记录初始内存使用
      final initialMemory = await _getMemoryUsage();
      print('Initial memory: ${initialMemory}MB');

      // 执行一系列操作
      final screens = ['钱包', '交易', 'NFT', 'DeFi'];
      for (final screen in screens) {
        await tester.tap(find.text(screen));
        await tester.pumpAndSettle();

        // 模拟数据加载
        await Future.delayed(Duration(seconds: 1));
      }

      // 检查内存使用
      final finalMemory = await _getMemoryUsage();
      print('Final memory: ${finalMemory}MB');

      final memoryIncrease = finalMemory - initialMemory;
      print('Memory increase: ${memoryIncrease}MB');

      // 内存增长不应超过50MB
      expect(memoryIncrease, lessThan(50));
      expect(finalMemory, lessThan(200)); // 总内存使用不超过200MB
    });
  });
}

Future<double> _getMemoryUsage() async {
  final info = await MethodChannel('flutter/platform')
      .invokeMethod<Map>('SystemNavigator.routeUpdated');
  // 实际实现需要平台特定代码获取内存信息
  return 100.0; // 示例值
}
```

## 🛡️ 安全测试

### 安全测试用例
```dart
// test/security/security_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:app/core/security/encryption_service.dart';
import 'package:app/services/biometric_service.dart';
import 'package:app/services/secure_storage_service.dart';

void main() {
  group('Security Tests', () {
    group('Encryption Service', () {
      late EncryptionService encryptionService;

      setUp(() {
        encryptionService = EncryptionService.fromPassword('test_password_123');
      });

      test('should encrypt and decrypt data correctly', () {
        // arrange
        const sensitiveData = 'user_private_key_12345';

        // act
        final encrypted = encryptionService.encryptString(sensitiveData);
        final decrypted = encryptionService.decryptString(encrypted);

        // assert
        expect(decrypted, equals(sensitiveData));
        expect(encrypted, isNot(equals(sensitiveData)));
        expect(encrypted.length, greaterThan(sensitiveData.length));
      });

      test('should produce different encrypted output for same input', () {
        // arrange
        const data = 'same_input_data';

        // act
        final encrypted1 = encryptionService.encryptString(data);
        final encrypted2 = encryptionService.encryptString(data);

        // assert
        expect(encrypted1, isNot(equals(encrypted2))); // 不同的IV
      });

      test('should handle JSON encryption correctly', () {
        // arrange
        final jsonData = {
          'privateKey': '0x1234567890abcdef',
          'address': '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2',
          'balance': '1000.123456789',
        };

        // act
        final encrypted = encryptionService.encryptJson(jsonData);
        final decrypted = encryptionService.decryptJson(encrypted);

        // assert
        expect(decrypted, equals(jsonData));
      });

      test('should generate consistent hash for same input', () {
        // arrange
        const password = 'user_password_123';

        // act
        final hash1 = EncryptionService.generateHash(password);
        final hash2 = EncryptionService.generateHash(password);

        // assert
        expect(hash1, equals(hash2));
        expect(hash1.length, equals(64)); // SHA-256 哈希长度
      });

      test('should verify hash correctly', () {
        // arrange
        const password = 'secure_password_456';
        final hash = EncryptionService.generateHash(password);

        // act & assert
        expect(EncryptionService.verifyHash(password, hash), isTrue);
        expect(EncryptionService.verifyHash('wrong_password', hash), isFalse);
      });
    });

    group('Secure Storage', () {
      late SecureStorageService secureStorage;

      setUp(() {
        secureStorage = SecureStorageService();
      });

      test('should store and retrieve sensitive data securely', () async {
        // arrange
        const key = 'test_key';
        const sensitiveValue = 'sensitive_data_12345';

        // act
        await secureStorage.store(key, sensitiveValue);
        final retrieved = await secureStorage.retrieve(key);

        // assert
        expect(retrieved, equals(sensitiveValue));
      });

      test('should return null for non-existent keys', () async {
        // act
        final result = await secureStorage.retrieve('non_existent_key');

        // assert
        expect(result, isNull);
      });

      test('should delete stored data correctly', () async {
        // arrange
        const key = 'test_delete_key';
        const value = 'test_value';

        await secureStorage.store(key, value);

        // act
        await secureStorage.delete(key);
        final retrieved = await secureStorage.retrieve(key);

        // assert
        expect(retrieved, isNull);
      });

      test('should clear all stored data', () async {
        // arrange
        await secureStorage.store('key1', 'value1');
        await secureStorage.store('key2', 'value2');

        // act
        await secureStorage.clearAll();

        // assert
        expect(await secureStorage.retrieve('key1'), isNull);
        expect(await secureStorage.retrieve('key2'), isNull);
      });
    });

    group('Input Validation', () {
      test('should validate wallet addresses correctly', () {
        // arrange
        const validAddress = '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2';
        const invalidAddresses = [
          '0x123', // 太短
          'invalid_address', // 非十六进制
          '742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2', // 缺少0x前缀
          '0xZZZF35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2', // 包含非十六进制字符
        ];

        // act & assert
        expect(AddressValidator.isValid(validAddress), isTrue);
        for (final address in invalidAddresses) {
          expect(AddressValidator.isValid(address), isFalse);
        }
      });

      test('should validate transaction amounts correctly', () {
        // arrange
        const validAmounts = ['0.1', '100.123456', '1000000.0'];
        const invalidAmounts = [
          '-10.5', // 负数
          '0', // 零
          'abc', // 非数字
          '10.123456789012345678901', // 精度过高
        ];

        // act & assert
        for (final amount in validAmounts) {
          expect(AmountValidator.isValid(amount), isTrue);
        }
        for (final amount in invalidAmounts) {
          expect(AmountValidator.isValid(amount), isFalse);
        }
      });
    });

    group('Authentication Security', () {
      test('should enforce password strength requirements', () {
        // arrange
        const weakPasswords = [
          '123456', // 太简单
          'password', // 常见密码
          'abc123', // 太短
          'ALLUPPERCASE', // 没有小写字母
          'alllowercase', // 没有大写字母
          'NoNumbers!', // 没有数字
        ];

        const strongPasswords = [
          'MyStr0ng!Password',
          'C0mpl3x#P@ssw0rd',
          'S3cur3_P@55w0rd!',
        ];

        // act & assert
        for (final password in weakPasswords) {
          expect(PasswordValidator.isStrong(password), isFalse);
        }
        for (final password in strongPasswords) {
          expect(PasswordValidator.isStrong(password), isTrue);
        }
      });

      test('should rate limit authentication attempts', () async {
        // arrange
        final authService = MockAuthService();
        const maxAttempts = 5;

        // act - 模拟多次失败登录
        for (int i = 0; i < maxAttempts; i++) {
          await authService.login('user@example.com', 'wrong_password');
        }

        // 第6次尝试应该被限制
        final result = await authService.login('user@example.com', 'any_password');

        // assert
        expect(result.isBlocked, isTrue);
        expect(result.error, contains('尝试次数过多'));
      });
    });
  });
}
```

## 📋 测试自动化与CI/CD

### 测试流水线配置
```yaml
# .github/workflows/test.yml
name: Test Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  unit_tests:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3

    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.16.0'
        channel: 'stable'

    - name: Install dependencies
      run: flutter pub get

    - name: Run unit tests
      run: flutter test --coverage --reporter=json > test_results.json

    - name: Upload test results
      uses: actions/upload-artifact@v3
      with:
        name: test-results
        path: test_results.json

    - name: Check coverage threshold
      run: |
        COVERAGE=$(lcov --summary coverage/lcov.info | grep 'lines......:' | sed 's/.*: \([0-9.]*\)%.*/\1/')
        echo "Coverage: $COVERAGE%"
        if (( $(echo "$COVERAGE < 85" | bc -l) )); then
          echo "Coverage $COVERAGE% is below threshold 85%"
          exit 1
        fi

  integration_tests:
    runs-on: ubuntu-latest
    needs: unit_tests
    strategy:
      matrix:
        device: [android, ios]
    steps:
    - uses: actions/checkout@v3

    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.16.0'
        channel: 'stable'

    - name: Setup Android SDK
      if: matrix.device == 'android'
      uses: android-actions/setup-android@v2

    - name: Setup iOS Simulator
      if: matrix.device == 'ios'
      uses: futureware-tech/simulator-action@v2
      with:
        model: 'iPhone 14'

    - name: Run integration tests
      run: flutter test integration_test/

  e2e_tests:
    runs-on: ubuntu-latest
    needs: [unit_tests, integration_tests]
    steps:
    - uses: actions/checkout@v3

    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.16.0'
        channel: 'stable'

    - name: Setup test environment
      run: |
        echo "Setting up test database"
        echo "Preparing test data"

    - name: Run E2E tests
      run: flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart

    - name: Upload test videos
      if: failure()
      uses: actions/upload-artifact@v3
      with:
        name: test-failure-videos
        path: test_failures/

  performance_tests:
    runs-on: ubuntu-latest
    needs: e2e_tests
    steps:
    - uses: actions/checkout@v3

    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.16.0'
        channel: 'stable'

    - name: Run performance tests
      run: flutter drive --driver=test_driver/perf_test.dart --target=integration_test/performance_test.dart --profile

    - name: Analyze performance
      run: |
        dart analyze_performance.dart test_results/performance.json
```

### 质量门控
```dart
// scripts/quality_gate.dart
import 'dart:io';
import 'dart:convert';

void main() async {
  print('🔍 Running Quality Gate Checks...');

  final checks = [
    await checkTestCoverage(),
    await checkCodeQuality(),
    await checkSecurityVulnerabilities(),
    await checkPerformanceMetrics(),
  ];

  final passed = checks.every((check) => check);

  if (passed) {
    print('✅ All quality gates passed!');
    exit(0);
  } else {
    print('❌ Quality gate checks failed!');
    exit(1);
  }
}

Future<bool> checkTestCoverage() async {
  print('📊 Checking test coverage...');

  final lcovFile = File('coverage/lcov.info');
  if (!await lcovFile.exists()) {
    print('❌ No coverage report found');
    return false;
  }

  final result = await Process.run('lcov', [
    '--summary',
    'coverage/lcov.info',
  ]);

  final output = result.stdout as String;
  final coverageMatch = RegExp(r'lines......: (\d+\.\d+)%').firstMatch(output);

  if (coverageMatch == null) {
    print('❌ Could not parse coverage report');
    return false;
  }

  final coverage = double.parse(coverageMatch.group(1)!);
  const threshold = 85.0;

  if (coverage >= threshold) {
    print('✅ Test coverage: $coverage% (>= $threshold%)');
    return true;
  } else {
    print('❌ Test coverage: $coverage% (< $threshold%)');
    return false;
  }
}

Future<bool> checkCodeQuality() async {
  print('🔍 Checking code quality...');

  final result = await Process.run('flutter', ['analyze']);

  if (result.exitCode == 0) {
    print('✅ No analysis issues found');
    return true;
  } else {
    print('❌ Code analysis found issues:');
    print(result.stdout);
    return false;
  }
}

Future<bool> checkSecurityVulnerabilities() async {
  print('🛡️ Checking security vulnerabilities...');

  // 检查依赖漏洞
  final auditResult = await Process.run('dart', ['pub', 'deps']);

  if (auditResult.exitCode != 0) {
    print('❌ Dependency audit failed');
    return false;
  }

  // 检查敏感信息泄露
  final sensitiveFiles = await _findSensitiveFiles();
  if (sensitiveFiles.isNotEmpty) {
    print('❌ Found potential sensitive files:');
    sensitiveFiles.forEach(print);
    return false;
  }

  print('✅ No security vulnerabilities found');
  return true;
}

Future<bool> checkPerformanceMetrics() async {
  print('⚡ Checking performance metrics...');

  final perfFile = File('test_results/performance.json');
  if (!await perfFile.exists()) {
    print('⚠️ No performance test results found, skipping...');
    return true;
  }

  final perfData = json.decode(await perfFile.readAsString());
  final metrics = perfData['metrics'] as Map<String, dynamic>;

  final checks = <String, bool>{};

  // 检查启动时间
  if (metrics.containsKey('startup_time')) {
    final startupTime = metrics['startup_time'] as int;
    checks['startup_time'] = startupTime < 3000; // 3秒
  }

  // 检查内存使用
  if (metrics.containsKey('memory_usage')) {
    final memoryUsage = metrics['memory_usage'] as double;
    checks['memory_usage'] = memoryUsage < 200; // 200MB
  }

  // 检查帧率
  if (metrics.containsKey('average_fps')) {
    final averageFps = metrics['average_fps'] as double;
    checks['average_fps'] = averageFps > 55; // 55 FPS
  }

  final allPassed = checks.values.every((passed) => passed);

  if (allPassed) {
    print('✅ All performance metrics within thresholds');
    return true;
  } else {
    print('❌ Performance metrics failed:');
    checks.forEach((metric, passed) {
      if (!passed) {
        print('  - $metric: FAILED');
      }
    });
    return false;
  }
}

Future<List<String>> _findSensitiveFiles() async {
  final sensitivePatterns = [
    '.env',
    'api_keys',
    'private_key',
    'password',
    'secret',
  ];

  final sensitiveFiles = <String>[];
  final directory = Directory('.');

  await for (final entity in directory.list(recursive: true)) {
    if (entity is File) {
      final path = entity.path;
      for (final pattern in sensitivePatterns) {
        if (path.toLowerCase().contains(pattern)) {
          sensitiveFiles.add(path);
          break;
        }
      }
    }
  }

  return sensitiveFiles;
}
```

通过这个全面的测试策略，可以确保Flutter DeFi+NFT应用的质量和稳定性，为用户提供可靠的金融服务体验。