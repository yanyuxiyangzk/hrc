# 开发指南与最佳实践

Flutter DeFi+NFT应用的开发规范、代码规范、架构模式和质量保证指南。

## 📂 项目结构规范

### 标准目录结构
```
app/
├── lib/
│   ├── main.dart                    # 应用入口
│   ├── config/                      # 配置文件
│   │   ├── app_config.dart         # 应用配置
│   │   ├── api_config.dart         # API配置
│   │   └── theme_config.dart       # 主题配置
│   ├── core/                       # 核心功能
│   │   ├── constants/              # 常量定义
│   │   ├── errors/                 # 错误处理
│   │   ├── utils/                  # 工具类
│   │   └── extensions/             # 扩展方法
│   ├── data/                       # 数据层
│   │   ├── models/                 # 数据模型
│   │   ├── repositories/           # 数据仓库
│   │   ├── datasources/            # 数据源
│   │   └── local/                  # 本地存储
│   ├── domain/                     # 业务逻辑层
│   │   ├── entities/               # 业务实体
│   │   ├── usecases/               # 用例
│   │   └── repositories/           # 仓库接口
│   ├── presentation/               # 表现层
│   │   ├── screens/                # 页面
│   │   ├── widgets/                # 组件
│   │   ├── providers/              # 状态管理
│   │   └── themes/                 # 主题
│   └── services/                   # 服务层
│       ├── api/                    # API服务
│       ├── blockchain/             # 区块链服务
│       ├── storage/                # 存储服务
│       └── notification/           # 通知服务
├── test/                           # 测试文件
├── integration_test/               # 集成测试
├── assets/                         # 资源文件
└── pubspec.yaml                    # 依赖配置
```

### 文件命名规范
```yaml
Dart文件: snake_case
  ✅ user_profile_screen.dart
  ❌ UserProfileScreen.dart
  ❌ userProfileScreen.dart

类名: PascalCase
  ✅ UserProfileScreen
  ✅ WalletProvider
  ✅ ApiService

变量和方法: camelCase
  ✅ getUserData()
  ✅ currentBalance
  ✅ isLoading

常量: SCREAMING_SNAKE_CASE
  ✅ API_BASE_URL
  ✅ DEFAULT_TIMEOUT
  ✅ MAX_RETRY_COUNT
```

## 🏗️ 架构模式

### Clean Architecture实现
```dart
// domain/entities/user.dart
class User {
  final String id;
  final String username;
  final String email;
  final UserStatus status;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.status,
  });
}

// domain/repositories/user_repository.dart
abstract class UserRepository {
  Future<Either<Failure, User>> getUser(String id);
  Future<Either<Failure, List<User>>> getUsers();
  Future<Either<Failure, void>> updateUser(User user);
}

// domain/usecases/get_user.dart
class GetUser {
  final UserRepository repository;

  GetUser(this.repository);

  Future<Either<Failure, User>> call(String userId) async {
    return await repository.getUser(userId);
  }
}

// data/repositories/user_repository_impl.dart
class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, User>> getUser(String id) async {
    try {
      final userModel = await remoteDataSource.getUser(id);
      await localDataSource.cacheUser(userModel);
      return Right(userModel.toEntity());
    } catch (e) {
      // 网络失败时使用缓存
      try {
        final cachedUser = await localDataSource.getCachedUser(id);
        return Right(cachedUser.toEntity());
      } catch (cacheError) {
        return Left(NetworkFailure());
      }
    }
  }
}
```

### Provider状态管理模式
```dart
// presentation/providers/wallet_provider.dart
class WalletProvider extends ChangeNotifier {
  final GetWalletBalance _getWalletBalance;
  final TransferFunds _transferFunds;

  WalletProvider({
    required GetWalletBalance getWalletBalance,
    required TransferFunds transferFunds,
  }) : _getWalletBalance = getWalletBalance,
       _transferFunds = transferFunds;

  // 状态
  WalletState _state = WalletState.initial();
  WalletState get state => _state;

  bool get isLoading => _state.isLoading;
  List<Asset> get assets => _state.assets;
  String? get error => _state.error;

  // 获取钱包余额
  Future<void> loadBalance(String walletId) async {
    _updateState(_state.copyWith(isLoading: true, error: null));

    final result = await _getWalletBalance(walletId);
    result.fold(
      (failure) => _updateState(_state.copyWith(
        isLoading: false,
        error: _mapFailureToMessage(failure),
      )),
      (assets) => _updateState(_state.copyWith(
        isLoading: false,
        assets: assets,
        error: null,
      )),
    );
  }

  // 转账
  Future<void> transfer(TransferRequest request) async {
    _updateState(_state.copyWith(isLoading: true, error: null));

    final result = await _transferFunds(request);
    result.fold(
      (failure) => _updateState(_state.copyWith(
        isLoading: false,
        error: _mapFailureToMessage(failure),
      )),
      (success) {
        _updateState(_state.copyWith(isLoading: false, error: null));
        // 重新加载余额
        loadBalance(request.fromWalletId);
      },
    );
  }

  void _updateState(WalletState newState) {
    _state = newState;
    notifyListeners();
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return '网络连接失败，请检查网络设置';
      case InsufficientFundsFailure:
        return '余额不足，无法完成转账';
      case InvalidAddressFailure:
        return '收款地址格式不正确';
      default:
        return '操作失败，请稍后重试';
    }
  }
}

// presentation/providers/wallet_state.dart
class WalletState {
  final bool isLoading;
  final List<Asset> assets;
  final String? error;
  final TransactionHistory? history;

  const WalletState({
    required this.isLoading,
    required this.assets,
    this.error,
    this.history,
  });

  factory WalletState.initial() => const WalletState(
    isLoading: false,
    assets: [],
    error: null,
    history: null,
  );

  WalletState copyWith({
    bool? isLoading,
    List<Asset>? assets,
    String? error,
    TransactionHistory? history,
  }) {
    return WalletState(
      isLoading: isLoading ?? this.isLoading,
      assets: assets ?? this.assets,
      error: error,
      history: history ?? this.history,
    );
  }
}
```

### 依赖注入模式
```dart
// core/injection/injection.dart
final GetIt sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // 外部依赖
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => InternetConnectionChecker());

  // 核心服务
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));
  sl.registerLazySingleton<ApiService>(() => ApiServiceImpl(sl()));
  sl.registerLazySingleton<LocalStorage>(() => LocalStorageImpl(sl()));

  // 数据源
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSourceImpl(sl()),
  );

  // 仓库
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );

  // 用例
  sl.registerLazySingleton(() => GetUser(sl()));
  sl.registerLazySingleton(() => UpdateUser(sl()));

  // 状态管理
  sl.registerFactory(() => UserProvider(
    getUser: sl(),
    updateUser: sl(),
  ));
}

// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  runApp(MyApp());
}
```

## 📋 代码规范

### Dart代码风格
```dart
// ✅ 良好示例
class WalletService {
  static const int _maxRetryCount = 3;
  static const Duration _defaultTimeout = Duration(seconds: 30);

  final ApiService _apiService;
  final Logger _logger;

  WalletService({
    required ApiService apiService,
    required Logger logger,
  }) : _apiService = apiService,
       _logger = logger;

  /// 获取钱包余额
  ///
  /// [walletId] 钱包ID
  /// [forceRefresh] 是否强制刷新缓存
  ///
  /// 返回 [WalletBalance] 或抛出 [WalletException]
  Future<WalletBalance> getBalance(
    String walletId, {
    bool forceRefresh = false,
  }) async {
    ArgumentError.checkNotNull(walletId, 'walletId');

    try {
      _logger.info('获取钱包余额: $walletId');

      final response = await _apiService.get(
        '/wallets/$walletId/balance',
        queryParameters: {'refresh': forceRefresh},
      );

      return WalletBalance.fromJson(response.data);
    } on DioException catch (e) {
      _logger.error('获取钱包余额失败', e);
      throw WalletException.fromDioError(e);
    }
  }
}

// ❌ 避免的模式
class BadWalletService {
  var api; // 缺少类型声明

  getbalance(id) async { // 命名和参数不规范
    var result = await api.get("/wallet/" + id); // 字符串拼接
    return result; // 缺少错误处理
  }
}
```

### 异常处理规范
```dart
// core/errors/failures.dart
abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure([String message = '网络连接失败'])
    : super(message, code: 'NETWORK_ERROR');
}

class ServerFailure extends Failure {
  const ServerFailure(String message, {String? code})
    : super(message, code: code);
}

class ValidationFailure extends Failure {
  final Map<String, String> errors;

  const ValidationFailure(this.errors)
    : super('数据验证失败', code: 'VALIDATION_ERROR');
}

// core/errors/exceptions.dart
class WalletException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const WalletException(
    this.message, {
    this.code,
    this.originalError,
  });

  factory WalletException.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return const WalletException(
          '连接超时，请检查网络设置',
          code: 'CONNECTION_TIMEOUT',
        );
      case DioExceptionType.receiveTimeout:
        return const WalletException(
          '请求超时，请稍后重试',
          code: 'RECEIVE_TIMEOUT',
        );
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = error.response?.data?['message'] ?? '服务器错误';
        return WalletException(
          message,
          code: 'HTTP_$statusCode',
          originalError: error,
        );
      default:
        return WalletException(
          '网络请求失败',
          code: 'NETWORK_ERROR',
          originalError: error,
        );
    }
  }
}
```

### JSON序列化规范
```dart
// data/models/wallet_model.dart
import 'package:json_annotation/json_annotation.dart';

part 'wallet_model.g.dart';

@JsonSerializable()
class WalletModel {
  final String id;
  final String address;
  @JsonKey(name: 'wallet_type')
  final String walletType;
  final String network;
  @JsonKey(name: 'is_default')
  final bool isDefault;
  final List<AssetModel> assets;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  const WalletModel({
    required this.id,
    required this.address,
    required this.walletType,
    required this.network,
    required this.isDefault,
    required this.assets,
    required this.createdAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) =>
      _$WalletModelFromJson(json);

  Map<String, dynamic> toJson() => _$WalletModelToJson(this);

  // 转换为业务实体
  Wallet toEntity() {
    return Wallet(
      id: id,
      address: address,
      type: WalletType.fromString(walletType),
      network: BlockchainNetwork.fromString(network),
      isDefault: isDefault,
      assets: assets.map((asset) => asset.toEntity()).toList(),
      createdAt: createdAt,
    );
  }
}

@JsonSerializable()
class AssetModel {
  @JsonKey(name: 'token_address')
  final String? tokenAddress;
  @JsonKey(name: 'token_symbol')
  final String tokenSymbol;
  @JsonKey(name: 'token_name')
  final String tokenName;
  final String balance;
  @JsonKey(name: 'locked_balance')
  final String lockedBalance;
  final int decimals;
  final String? price;
  final String? value;

  const AssetModel({
    this.tokenAddress,
    required this.tokenSymbol,
    required this.tokenName,
    required this.balance,
    required this.lockedBalance,
    required this.decimals,
    this.price,
    this.value,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) =>
      _$AssetModelFromJson(json);

  Map<String, dynamic> toJson() => _$AssetModelToJson(this);

  Asset toEntity() {
    return Asset(
      tokenAddress: tokenAddress,
      symbol: tokenSymbol,
      name: tokenName,
      balance: BigInt.parse(balance),
      lockedBalance: BigInt.parse(lockedBalance),
      decimals: decimals,
      price: price != null ? double.parse(price!) : null,
      value: value != null ? double.parse(value!) : null,
    );
  }
}
```

## 🎨 UI组件规范

### 通用组件设计
```dart
// presentation/widgets/common/custom_button.dart
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final ButtonSize size;
  final bool isLoading;
  final Widget? icon;
  final double? width;

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.size = ButtonSize.medium,
    this.isLoading = false,
    this.icon,
    this.width,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonStyle = _getButtonStyle(theme);

    return SizedBox(
      width: width,
      height: _getHeight(),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: isLoading
            ? _buildLoadingIndicator()
            : _buildButtonContent(),
      ),
    );
  }

  Widget _buildButtonContent() {
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon!,
          const SizedBox(width: 8),
          Text(text),
        ],
      );
    }
    return Text(text);
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
          type == ButtonType.primary ? Colors.white : Colors.grey,
        ),
      ),
    );
  }

  ButtonStyle _getButtonStyle(ThemeData theme) {
    switch (type) {
      case ButtonType.primary:
        return ElevatedButton.styleFrom(
          backgroundColor: theme.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        );
      case ButtonType.secondary:
        return ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: theme.primaryColor,
          side: BorderSide(color: theme.primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        );
      case ButtonType.text:
        return ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: theme.primaryColor,
          elevation: 0,
        );
    }
  }

  double _getHeight() {
    switch (size) {
      case ButtonSize.small:
        return 32;
      case ButtonSize.medium:
        return 40;
      case ButtonSize.large:
        return 48;
    }
  }
}

enum ButtonType { primary, secondary, text }
enum ButtonSize { small, medium, large }
```

### 状态管理组件
```dart
// presentation/widgets/common/state_wrapper.dart
class StateWrapper<T> extends StatelessWidget {
  final AsyncValue<T> state;
  final Widget Function(T data) onData;
  final Widget Function(String error)? onError;
  final Widget? onLoading;
  final bool showErrorDialog;

  const StateWrapper({
    Key? key,
    required this.state,
    required this.onData,
    this.onError,
    this.onLoading,
    this.showErrorDialog = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return state.when(
      data: onData,
      loading: () => onLoading ?? _defaultLoadingWidget(),
      error: (error, stackTrace) {
        if (showErrorDialog) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorDialog(context, error.toString());
          });
        }

        return onError?.call(error.toString()) ??
               _defaultErrorWidget(context, error.toString());
      },
    );
  }

  Widget _defaultLoadingWidget() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _defaultErrorWidget(BuildContext context, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).errorColor,
          ),
          const SizedBox(height: 16),
          Text(
            error,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: '重试',
            onPressed: () {
              // 触发重新加载
            },
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('错误'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
```

## 🧪 测试规范

### 单元测试模式
```dart
// test/domain/usecases/get_wallet_balance_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';

import 'package:app/domain/usecases/get_wallet_balance.dart';
import 'package:app/domain/entities/wallet.dart';
import 'package:app/core/errors/failures.dart';

import '../../helpers/test_helper.mocks.dart';

void main() {
  late GetWalletBalance usecase;
  late MockWalletRepository mockRepository;

  setUp(() {
    mockRepository = MockWalletRepository();
    usecase = GetWalletBalance(mockRepository);
  });

  group('GetWalletBalance', () {
    const tWalletId = 'wallet123';
    final tWallet = Wallet(
      id: tWalletId,
      address: '0x123...abc',
      type: WalletType.hot,
      network: BlockchainNetwork.ethereum,
      assets: [],
      createdAt: DateTime.now(),
    );

    test('should return wallet balance when repository call is successful', () async {
      // arrange
      when(mockRepository.getWalletBalance(any))
          .thenAnswer((_) async => Right(tWallet));

      // act
      final result = await usecase(tWalletId);

      // assert
      expect(result, Right(tWallet));
      verify(mockRepository.getWalletBalance(tWalletId));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return network failure when repository call fails', () async {
      // arrange
      when(mockRepository.getWalletBalance(any))
          .thenAnswer((_) async => Left(NetworkFailure()));

      // act
      final result = await usecase(tWalletId);

      // assert
      expect(result, Left(NetworkFailure()));
      verify(mockRepository.getWalletBalance(tWalletId));
    });

    test('should throw ArgumentError when wallet id is empty', () async {
      // act & assert
      expect(
        () => usecase(''),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
```

### Widget测试模式
```dart
// test/presentation/widgets/wallet_balance_widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mockito/mockito.dart';

import 'package:app/presentation/widgets/wallet_balance_widget.dart';
import 'package:app/presentation/providers/wallet_provider.dart';
import 'package:app/domain/entities/asset.dart';

import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockWalletProvider mockWalletProvider;

  setUp(() {
    mockWalletProvider = MockWalletProvider();
  });

  Widget makeTestableWidget(Widget body) {
    return MaterialApp(
      home: ChangeNotifierProvider<WalletProvider>(
        create: (_) => mockWalletProvider,
        child: body,
      ),
    );
  }

  group('WalletBalanceWidget', () {
    testWidgets('should show loading indicator when loading', (tester) async {
      // arrange
      when(mockWalletProvider.isLoading).thenReturn(true);
      when(mockWalletProvider.assets).thenReturn([]);
      when(mockWalletProvider.error).thenReturn(null);

      // act
      await tester.pumpWidget(makeTestableWidget(
        const WalletBalanceWidget(walletId: 'wallet123'),
      ));

      // assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should show asset list when data is loaded', (tester) async {
      // arrange
      final assets = [
        Asset(
          symbol: 'SXC',
          name: '苏绣币',
          balance: BigInt.from(1000),
          decimals: 18,
        ),
        Asset(
          symbol: 'USDT',
          name: 'Tether USD',
          balance: BigInt.from(500),
          decimals: 6,
        ),
      ];

      when(mockWalletProvider.isLoading).thenReturn(false);
      when(mockWalletProvider.assets).thenReturn(assets);
      when(mockWalletProvider.error).thenReturn(null);

      // act
      await tester.pumpWidget(makeTestableWidget(
        const WalletBalanceWidget(walletId: 'wallet123'),
      ));

      // assert
      expect(find.text('SXC'), findsOneWidget);
      expect(find.text('USDT'), findsOneWidget);
      expect(find.text('1,000.00'), findsOneWidget);
      expect(find.text('500.00'), findsOneWidget);
    });

    testWidgets('should show error message when error occurs', (tester) async {
      // arrange
      when(mockWalletProvider.isLoading).thenReturn(false);
      when(mockWalletProvider.assets).thenReturn([]);
      when(mockWalletProvider.error).thenReturn('Network error');

      // act
      await tester.pumpWidget(makeTestableWidget(
        const WalletBalanceWidget(walletId: 'wallet123'),
      ));

      // assert
      expect(find.text('Network error'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('should call loadBalance when widget is initialized', (tester) async {
      // arrange
      when(mockWalletProvider.isLoading).thenReturn(false);
      when(mockWalletProvider.assets).thenReturn([]);
      when(mockWalletProvider.error).thenReturn(null);

      // act
      await tester.pumpWidget(makeTestableWidget(
        const WalletBalanceWidget(walletId: 'wallet123'),
      ));

      // assert
      verify(mockWalletProvider.loadBalance('wallet123'));
    });
  });
}
```

### 集成测试模式
```dart
// integration_test/wallet_flow_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Wallet Flow Integration Test', () {
    testWidgets('complete wallet operation flow', (tester) async {
      // 启动应用
      app.main();
      await tester.pumpAndSettle();

      // 登录
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('password_field')), 'password123');
      await tester.tap(find.byKey(const Key('submit_login')));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // 验证登录成功
      expect(find.text('钱包'), findsOneWidget);

      // 导航到钱包页面
      await tester.tap(find.text('钱包'));
      await tester.pumpAndSettle();

      // 验证钱包页面加载
      expect(find.text('总资产'), findsOneWidget);
      expect(find.text('SXC'), findsOneWidget);

      // 点击转账按钮
      await tester.tap(find.byKey(const Key('transfer_button')));
      await tester.pumpAndSettle();

      // 填写转账信息
      await tester.enterText(
        find.byKey(const Key('recipient_address')),
        '0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2',
      );
      await tester.enterText(find.byKey(const Key('amount_field')), '10.0');

      // 选择代币
      await tester.tap(find.byKey(const Key('token_selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SXC'));
      await tester.pumpAndSettle();

      // 确认转账
      await tester.tap(find.byKey(const Key('confirm_transfer')));
      await tester.pumpAndSettle();

      // 验证确认对话框
      expect(find.text('确认转账'), findsOneWidget);
      expect(find.text('10.0 SXC'), findsOneWidget);

      // 最终确认
      await tester.tap(find.text('确认'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // 验证成功消息
      expect(find.text('转账成功'), findsOneWidget);
    });

    testWidgets('NFT purchase flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 导航到NFT市场
      await tester.tap(find.text('NFT'));
      await tester.pumpAndSettle();

      // 搜索特定NFT
      await tester.enterText(find.byKey(const Key('nft_search')), '苏绣');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // 选择NFT
      await tester.tap(find.byType(Card).first);
      await tester.pumpAndSettle();

      // 验证NFT详情页
      expect(find.text('立即购买'), findsOneWidget);
      expect(find.text('加入拍卖'), findsOneWidget);

      // 购买NFT
      await tester.tap(find.text('立即购买'));
      await tester.pumpAndSettle();

      // 确认购买
      await tester.tap(find.text('确认购买'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // 验证购买成功
      expect(find.text('购买成功'), findsOneWidget);
    });
  });
}
```

## 🔒 安全规范

### 数据加密
```dart
// core/security/encryption_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

class EncryptionService {
  static const String _keyDerivationSalt = 'HRC_APP_SALT_2024';

  final Encrypter _encrypter;
  final IV _iv;

  EncryptionService._({
    required Encrypter encrypter,
    required IV iv,
  }) : _encrypter = encrypter,
       _iv = iv;

  factory EncryptionService.fromPassword(String password) {
    final key = _deriveKeyFromPassword(password);
    final encrypter = Encrypter(AES(key));
    final iv = IV.fromSecureRandom(16);

    return EncryptionService._(
      encrypter: encrypter,
      iv: iv,
    );
  }

  /// 加密字符串
  String encryptString(String plainText) {
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  /// 解密字符串
  String decryptString(String encryptedText) {
    final encrypted = Encrypted.fromBase64(encryptedText);
    return _encrypter.decrypt(encrypted, iv: _iv);
  }

  /// 加密JSON对象
  String encryptJson(Map<String, dynamic> data) {
    final jsonString = jsonEncode(data);
    return encryptString(jsonString);
  }

  /// 解密JSON对象
  Map<String, dynamic> decryptJson(String encryptedText) {
    final jsonString = decryptString(encryptedText);
    return jsonDecode(jsonString) as Map<String, dynamic>;
  }

  /// 生成哈希
  static String generateHash(String input) {
    final bytes = utf8.encode(input + _keyDerivationSalt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// 验证哈希
  static bool verifyHash(String input, String hash) {
    return generateHash(input) == hash;
  }

  static Key _deriveKeyFromPassword(String password) {
    final bytes = utf8.encode(password + _keyDerivationSalt);
    final digest = sha256.convert(bytes);
    return Key(Uint8List.fromList(digest.bytes.take(32).toList()));
  }
}
```

### 生物识别认证
```dart
// services/biometric_service.dart
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_ios/local_auth_ios.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();

  /// 检查设备是否支持生物识别
  Future<bool> isAvailable() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } catch (e) {
      return false;
    }
  }

  /// 获取可用的生物识别类型
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// 执行生物识别认证
  Future<BiometricAuthResult> authenticate({
    String reason = '请验证您的身份',
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      final isAvailable = await this.isAvailable();
      if (!isAvailable) {
        return BiometricAuthResult.notAvailable();
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedFallbackTitle: '使用密码',
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: '生物识别认证',
            cancelButton: '取消',
            deviceCredentialsRequiredTitle: '需要设备凭据',
          ),
          IOSAuthMessages(
            cancelButton: '取消',
            goToSettingsButton: '设置',
            goToSettingsDescription: '请在设置中启用生物识别',
            lockOut: '生物识别已被锁定',
          ),
        ],
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: true,
        ),
      );

      return didAuthenticate
          ? BiometricAuthResult.success()
          : BiometricAuthResult.userCancel();

    } on PlatformException catch (e) {
      switch (e.code) {
        case 'NotAvailable':
          return BiometricAuthResult.notAvailable();
        case 'NotEnrolled':
          return BiometricAuthResult.notEnrolled();
        case 'LockedOut':
          return BiometricAuthResult.lockedOut();
        case 'PermanentlyLockedOut':
          return BiometricAuthResult.permanentlyLockedOut();
        default:
          return BiometricAuthResult.error(e.message ?? '认证失败');
      }
    } catch (e) {
      return BiometricAuthResult.error(e.toString());
    }
  }
}

class BiometricAuthResult {
  final BiometricAuthStatus status;
  final String? message;

  const BiometricAuthResult._(this.status, {this.message});

  factory BiometricAuthResult.success() =>
      const BiometricAuthResult._(BiometricAuthStatus.success);

  factory BiometricAuthResult.userCancel() =>
      const BiometricAuthResult._(BiometricAuthStatus.userCancel);

  factory BiometricAuthResult.notAvailable() =>
      const BiometricAuthResult._(BiometricAuthStatus.notAvailable);

  factory BiometricAuthResult.notEnrolled() =>
      const BiometricAuthResult._(BiometricAuthStatus.notEnrolled);

  factory BiometricAuthResult.lockedOut() =>
      const BiometricAuthResult._(BiometricAuthStatus.lockedOut);

  factory BiometricAuthResult.permanentlyLockedOut() =>
      const BiometricAuthResult._(BiometricAuthStatus.permanentlyLockedOut);

  factory BiometricAuthResult.error(String message) =>
      BiometricAuthResult._(BiometricAuthStatus.error, message: message);

  bool get isSuccess => status == BiometricAuthStatus.success;
  bool get isError => status == BiometricAuthStatus.error;
}

enum BiometricAuthStatus {
  success,
  userCancel,
  notAvailable,
  notEnrolled,
  lockedOut,
  permanentlyLockedOut,
  error,
}
```

## 📊 性能优化

### 内存管理
```dart
// core/performance/memory_manager.dart
class MemoryManager {
  static const int _maxCacheSize = 50;
  static const Duration _cacheTimeout = Duration(minutes: 30);

  final Map<String, _CacheItem> _cache = {};
  final Map<String, Timer> _timers = {};

  /// 缓存数据
  void cache<T>(String key, T data) {
    // 清理过期缓存
    _cleanExpiredCache();

    // 如果缓存已满，删除最旧的项
    if (_cache.length >= _maxCacheSize) {
      _removeOldestItem();
    }

    // 取消之前的定时器
    _timers[key]?.cancel();

    // 添加新的缓存项
    _cache[key] = _CacheItem(data, DateTime.now());

    // 设置过期定时器
    _timers[key] = Timer(_cacheTimeout, () {
      _cache.remove(key);
      _timers.remove(key);
    });
  }

  /// 获取缓存数据
  T? get<T>(String key) {
    final item = _cache[key];
    if (item == null) return null;

    // 检查是否过期
    if (DateTime.now().difference(item.timestamp) > _cacheTimeout) {
      _cache.remove(key);
      _timers[key]?.cancel();
      _timers.remove(key);
      return null;
    }

    return item.data as T?;
  }

  /// 清理所有缓存
  void clearAll() {
    _cache.clear();
    _timers.values.forEach((timer) => timer.cancel());
    _timers.clear();
  }

  /// 清理特定前缀的缓存
  void clearByPrefix(String prefix) {
    final keysToRemove = _cache.keys
        .where((key) => key.startsWith(prefix))
        .toList();

    for (final key in keysToRemove) {
      _cache.remove(key);
      _timers[key]?.cancel();
      _timers.remove(key);
    }
  }

  void _cleanExpiredCache() {
    final now = DateTime.now();
    final expiredKeys = _cache.entries
        .where((entry) => now.difference(entry.value.timestamp) > _cacheTimeout)
        .map((entry) => entry.key)
        .toList();

    for (final key in expiredKeys) {
      _cache.remove(key);
      _timers[key]?.cancel();
      _timers.remove(key);
    }
  }

  void _removeOldestItem() {
    if (_cache.isEmpty) return;

    String? oldestKey;
    DateTime? oldestTime;

    for (final entry in _cache.entries) {
      if (oldestTime == null || entry.value.timestamp.isBefore(oldestTime)) {
        oldestTime = entry.value.timestamp;
        oldestKey = entry.key;
      }
    }

    if (oldestKey != null) {
      _cache.remove(oldestKey);
      _timers[oldestKey]?.cancel();
      _timers.remove(oldestKey);
    }
  }
}

class _CacheItem {
  final dynamic data;
  final DateTime timestamp;

  _CacheItem(this.data, this.timestamp);
}
```

### 图片优化
```dart
// presentation/widgets/optimized_image.dart
class OptimizedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const OptimizedImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: _getOptimalWidth(),
      memCacheHeight: _getOptimalHeight(),
      maxWidthDiskCache: 800,
      maxHeightDiskCache: 800,
      placeholder: (context, url) => placeholder ?? _defaultPlaceholder(),
      errorWidget: (context, url, error) => errorWidget ?? _defaultErrorWidget(),
      fadeInDuration: const Duration(milliseconds: 300),
      fadeOutDuration: const Duration(milliseconds: 100),
    );
  }

  int? _getOptimalWidth() {
    if (width == null) return null;
    final devicePixelRatio = WidgetsBinding.instance.window.devicePixelRatio;
    return (width! * devicePixelRatio).round();
  }

  int? _getOptimalHeight() {
    if (height == null) return null;
    final devicePixelRatio = WidgetsBinding.instance.window.devicePixelRatio;
    return (height! * devicePixelRatio).round();
  }

  Widget _defaultPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _defaultErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: const Icon(
        Icons.error_outline,
        color: Colors.grey,
      ),
    );
  }
}
```

## 🚀 发布与部署

### 构建配置
```yaml
# pubspec.yaml
name: hrc_app
description: 非遗文化DeFi+NFT平台
version: 2.1.0+21

environment:
  sdk: ">=3.0.0 <4.0.0"
  flutter: ">=3.10.0"

dependencies:
  flutter:
    sdk: flutter

  # 状态管理
  provider: ^6.0.5
  riverpod: ^2.4.0

  # 网络请求
  dio: ^5.3.2
  retrofit: ^4.0.3
  json_annotation: ^4.8.1

  # 本地存储
  shared_preferences: ^2.2.0
  hive: ^2.2.3
  secure_storage: ^3.1.0

  # UI组件
  cached_network_image: ^3.2.3
  fl_chart: ^0.64.0
  lottie: ^2.6.0

  # 区块链
  web3dart: ^2.7.0
  wallet_connect_dart: ^0.0.11

  # 安全
  local_auth: ^2.1.6
  crypto: ^3.0.3
  encrypt: ^5.0.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  build_runner: ^2.4.6
  json_serializable: ^6.7.1
  retrofit_generator: ^7.0.8
  mockito: ^5.4.2
  integration_test:
    sdk: flutter

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/icons/
    - assets/animations/
  fonts:
    - family: PingFang
      fonts:
        - asset: assets/fonts/PingFang-Regular.ttf
        - asset: assets/fonts/PingFang-Medium.ttf
          weight: 500
        - asset: assets/fonts/PingFang-Bold.ttf
          weight: 700
```

### CI/CD配置
```yaml
# .github/workflows/flutter.yml
name: Flutter CI/CD

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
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

    - name: Run tests
      run: flutter test --coverage

    - name: Upload coverage to Codecov
      uses: codecov/codecov-action@v3
      with:
        file: coverage/lcov.info

  build_android:
    needs: test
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

    - name: Build APK
      run: flutter build apk --release

    - name: Upload APK
      uses: actions/upload-artifact@v3
      with:
        name: app-release.apk
        path: build/app/outputs/flutter-apk/app-release.apk

  build_ios:
    needs: test
    runs-on: macos-latest
    steps:
    - uses: actions/checkout@v3

    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.16.0'
        channel: 'stable'

    - name: Install dependencies
      run: flutter pub get

    - name: Build iOS
      run: flutter build ios --release --no-codesign
```

通过这个开发指南，团队可以保持一致的代码质量和开发规范，确保Flutter应用的可维护性和可扩展性。