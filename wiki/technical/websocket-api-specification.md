# WebSocket API规范文档

Flutter DeFi+NFT应用的实时数据推送和双向通信接口规范，支持交易数据、价格更新、通知推送等实时功能。

## 🔌 连接规范

### 连接端点
```yaml
生产环境: wss://api.hrc.example.com/ws
测试环境: wss://api-staging.hrc.example.com/ws
本地开发: ws://localhost:3000/ws
```

### 认证机制
```javascript
// 连接时携带认证信息
const ws = new WebSocket('wss://api.hrc.example.com/ws', {
  headers: {
    'Authorization': 'Bearer ' + accessToken,
    'X-Client-Version': '2.0.0',
    'X-Device-ID': deviceId
  }
});

// 连接后验证响应
{
  "type": "auth_response",
  "success": true,
  "data": {
    "sessionId": "sess_1234567890",
    "serverTime": "2024-01-15T10:30:00Z",
    "subscriptions": []
  }
}
```

### 连接管理
```yaml
心跳机制:
  间隔: 30秒
  超时: 10秒
  重连策略: 指数退避 (1s, 2s, 4s, 8s, 16s, 30s)

连接限制:
  单用户最大连接数: 5个
  单IP最大连接数: 20个
  消息频率限制: 100条/分钟
```

## 📊 实时交易数据

### 价格数据推送
```json
// 订阅价格更新
{
  "type": "subscribe",
  "channel": "price",
  "symbol": "SXC/USDT"
}

// 服务器推送价格数据
{
  "type": "price_update",
  "channel": "price",
  "symbol": "SXC/USDT",
  "data": {
    "price": "1.2345",
    "change": "0.0123",
    "changePercent": "1.01",
    "volume": "1234567.89",
    "timestamp": 1704024000000
  }
}
```

### K线数据推送
```json
// 订阅K线数据
{
  "type": "subscribe",
  "channel": "kline",
  "symbol": "SXC/USDT",
  "interval": "1h"
}

// 服务器推送K线数据
{
  "type": "kline_update",
  "channel": "kline",
  "symbol": "SXC/USDT",
  "interval": "1h",
  "data": {
    "openTime": 1704024000000,
    "closeTime": 1704027599999,
    "open": "1.2300",
    "high": "1.2400",
    "low": "1.2200",
    "close": "1.2345",
    "volume": "123456.789",
    "count": 1234
  }
}
```

### 订单簿数据
```json
// 订阅订单簿
{
  "type": "subscribe",
  "channel": "depth",
  "symbol": "SXC/USDT",
  "level": 20
}

// 订单簿快照
{
  "type": "depth_snapshot",
  "channel": "depth",
  "symbol": "SXC/USDT",
  "data": {
    "bids": [
      ["1.2340", "100.00"],
      ["1.2339", "150.50"]
    ],
    "asks": [
      ["1.2345", "80.00"],
      ["1.2346", "120.75"]
    ],
    "timestamp": 1704024000000
  }
}

// 订单簿增量更新
{
  "type": "depth_update",
  "channel": "depth",
  "symbol": "SXC/USDT",
  "data": {
    "bids": [
      ["1.2340", "0.00"]  // 价格为0表示删除该档位
    ],
    "asks": [
      ["1.2347", "95.30"]  // 新增或更新档位
    ],
    "timestamp": 1704024001000
  }
}
```

### 成交记录推送
```json
// 订阅成交记录
{
  "type": "subscribe",
  "channel": "trades",
  "symbol": "SXC/USDT"
}

// 最新成交推送
{
  "type": "trade_update",
  "channel": "trades",
  "symbol": "SXC/USDT",
  "data": {
    "id": "trade_1234567890",
    "price": "1.2345",
    "quantity": "100.00",
    "side": "buy",
    "timestamp": 1704024000000
  }
}
```

## 💰 钱包实时通知

### 余额变动通知
```json
// 自动推送余额变化
{
  "type": "balance_update",
  "channel": "wallet",
  "data": {
    "walletId": "wal_1234567890",
    "tokenSymbol": "SXC",
    "oldBalance": "1000.000000000000000000",
    "newBalance": "900.000000000000000000",
    "change": "-100.000000000000000000",
    "reason": "transfer_out",
    "txHash": "0xabcdef1234567890...",
    "timestamp": 1704024000000
  }
}
```

### 交易状态更新
```json
// 交易状态实时推送
{
  "type": "transaction_update",
  "channel": "transactions",
  "data": {
    "txId": "txn_1234567890",
    "txHash": "0xabcdef1234567890...",
    "status": "confirmed",
    "confirmations": 12,
    "blockNumber": 18500000,
    "gasUsed": "21000",
    "timestamp": 1704024000000
  }
}
```

## 🖼️ NFT实时更新

### NFT拍卖状态
```json
// 订阅NFT拍卖更新
{
  "type": "subscribe",
  "channel": "nft_auction",
  "nftId": "nft_1234567890"
}

// 拍卖状态推送
{
  "type": "auction_update",
  "channel": "nft_auction",
  "data": {
    "auctionId": "auction_1234567890",
    "nftId": "nft_1234567890",
    "currentBid": "2.5",
    "bidder": "usr_bidder123",
    "bidCount": 15,
    "timeRemaining": 3600,
    "status": "active",
    "timestamp": 1704024000000
  }
}
```

### NFT市场活动
```json
// NFT市场动态推送
{
  "type": "nft_activity",
  "channel": "nft_market",
  "data": {
    "activityType": "sale",
    "nftId": "nft_1234567890",
    "from": "usr_seller123",
    "to": "usr_buyer456",
    "price": "1.5",
    "currency": "ETH",
    "txHash": "0xnft_transaction_hash",
    "timestamp": 1704024000000
  }
}
```

## 💎 DeFi质押通知

### 质押收益推送
```json
// 质押收益实时通知
{
  "type": "staking_yield",
  "channel": "staking",
  "data": {
    "stakingId": "stake_1234567890",
    "poolId": "pool_stable_sxc",
    "yieldAmount": "2.33",
    "yieldDate": "2024-01-15",
    "totalYield": "45.67",
    "annualizedYield": "8.5",
    "autoCompounded": true,
    "timestamp": 1704024000000
  }
}
```

### 质押池状态更新
```json
// 质押池实时状态
{
  "type": "pool_update",
  "channel": "staking_pools",
  "data": {
    "poolId": "pool_stable_sxc",
    "totalStaked": "5234567.89",
    "availableCapacity": "4765432.11",
    "currentApy": "8.5",
    "participantCount": 1256,
    "timestamp": 1704024000000
  }
}
```

## 🔔 系统通知

### 价格预警
```json
// 价格预警推送
{
  "type": "price_alert",
  "channel": "alerts",
  "data": {
    "alertId": "alert_1234567890",
    "symbol": "SXC/USDT",
    "alertType": "price_above",
    "triggerPrice": "1.30",
    "currentPrice": "1.3005",
    "message": "SXC价格已突破1.30 USDT预警线",
    "timestamp": 1704024000000
  }
}
```

### 系统公告
```json
// 系统公告推送
{
  "type": "system_announcement",
  "channel": "announcements",
  "data": {
    "id": "announce_1234567890",
    "title": "系统维护通知",
    "content": "系统将于今晚22:00-24:00进行维护升级",
    "priority": "high",
    "category": "maintenance",
    "startTime": "2024-01-15T22:00:00Z",
    "endTime": "2024-01-16T00:00:00Z",
    "timestamp": 1704024000000
  }
}
```

## 💬 社区聊天

### 聊天消息
```json
// 发送聊天消息
{
  "type": "chat_message",
  "channel": "community",
  "data": {
    "roomId": "room_general",
    "message": "今天SXC表现不错！",
    "messageType": "text"
  }
}

// 接收聊天消息
{
  "type": "chat_message",
  "channel": "community",
  "data": {
    "messageId": "msg_1234567890",
    "roomId": "room_general",
    "userId": "usr_1234567890",
    "username": "投资达人",
    "avatar": "https://avatar.url",
    "message": "今天SXC表现不错！",
    "messageType": "text",
    "timestamp": 1704024000000
  }
}
```

### 专家观点推送
```json
// 专家观点实时推送
{
  "type": "expert_insight",
  "channel": "expert_views",
  "data": {
    "expertId": "expert_1234567890",
    "expertName": "苏绣大师",
    "expertLevel": "verified",
    "content": "本季度苏绣NFT市场呈现稳步上升趋势，建议关注传统工艺数字化项目。",
    "contentType": "text",
    "tags": ["苏绣", "NFT", "市场分析"],
    "timestamp": 1704024000000
  }
}
```

## 📱 客户端集成示例

### Flutter WebSocket集成
```dart
class WebSocketService {
  late WebSocketChannel _channel;
  final StreamController<dynamic> _messageController = StreamController.broadcast();

  // 连接WebSocket
  Future<void> connect(String token) async {
    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('wss://api.hrc.example.com/ws'),
        protocols: ['Bearer', token],
      );

      // 监听消息
      _channel.stream.listen(
        (message) => _handleMessage(jsonDecode(message)),
        onError: (error) => _handleError(error),
        onDone: () => _handleDisconnect(),
      );

      // 发送认证消息
      await _authenticate(token);
    } catch (e) {
      print('WebSocket连接失败: $e');
    }
  }

  // 订阅频道
  void subscribe(String channel, Map<String, dynamic> params) {
    final message = {
      'type': 'subscribe',
      'channel': channel,
      ...params,
    };
    _channel.sink.add(jsonEncode(message));
  }

  // 取消订阅
  void unsubscribe(String channel, Map<String, dynamic> params) {
    final message = {
      'type': 'unsubscribe',
      'channel': channel,
      ...params,
    };
    _channel.sink.add(jsonEncode(message));
  }

  // 处理消息
  void _handleMessage(Map<String, dynamic> message) {
    switch (message['type']) {
      case 'price_update':
        _handlePriceUpdate(message['data']);
        break;
      case 'balance_update':
        _handleBalanceUpdate(message['data']);
        break;
      case 'notification':
        _handleNotification(message['data']);
        break;
      default:
        print('未知消息类型: ${message['type']}');
    }
  }

  // 处理价格更新
  void _handlePriceUpdate(Map<String, dynamic> data) {
    // 更新Provider中的价格数据
    final priceProvider = Provider.of<PriceProvider>(context, listen: false);
    priceProvider.updatePrice(data['symbol'], data);
  }

  // 处理余额更新
  void _handleBalanceUpdate(Map<String, dynamic> data) {
    // 更新钱包余额
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    walletProvider.updateBalance(data);
  }

  // 断开连接
  void disconnect() {
    _channel.sink.close();
    _messageController.close();
  }
}
```

### 实时价格组件
```dart
class RealTimePriceWidget extends StatefulWidget {
  final String symbol;

  @override
  _RealTimePriceWidgetState createState() => _RealTimePriceWidgetState();
}

class _RealTimePriceWidgetState extends State<RealTimePriceWidget> {
  late WebSocketService _wsService;
  Map<String, dynamic>? _priceData;

  @override
  void initState() {
    super.initState();
    _wsService = GetIt.instance<WebSocketService>();

    // 订阅价格更新
    _wsService.subscribe('price', {'symbol': widget.symbol});

    // 监听价格数据
    _wsService.messageStream.listen((message) {
      if (message['type'] == 'price_update' &&
          message['data']['symbol'] == widget.symbol) {
        setState(() {
          _priceData = message['data'];
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_priceData == null) {
      return CircularProgressIndicator();
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            widget.symbol,
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            '\$${_priceData!['price']}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                double.parse(_priceData!['change']) >= 0
                  ? Icons.trending_up
                  : Icons.trending_down,
                color: double.parse(_priceData!['change']) >= 0
                  ? Colors.green
                  : Colors.red,
                size: 16,
              ),
              SizedBox(width: 4),
              Text(
                '${_priceData!['changePercent']}%',
                style: TextStyle(
                  color: double.parse(_priceData!['change']) >= 0
                    ? Colors.green
                    : Colors.red,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _wsService.unsubscribe('price', {'symbol': widget.symbol});
    super.dispose();
  }
}
```

## 🔧 技术规范

### 消息格式标准
```yaml
消息结构:
  type: string (required) # 消息类型
  channel: string (optional) # 频道名称
  data: object (optional) # 消息数据
  timestamp: number (optional) # 时间戳
  requestId: string (optional) # 请求ID

编码格式: UTF-8 JSON
最大消息长度: 64KB
压缩支持: gzip (可选)
```

### 错误处理
```json
// 错误消息格式
{
  "type": "error",
  "error": {
    "code": "INVALID_SYMBOL",
    "message": "无效的交易对符号",
    "details": {
      "symbol": "INVALID/PAIR",
      "validSymbols": ["SXC/USDT", "BTC/USDT"]
    }
  },
  "requestId": "req_1234567890",
  "timestamp": 1704024000000
}
```

### 性能优化
```yaml
连接优化:
  连接复用: 单连接多频道订阅
  批量操作: 合并多个订阅请求
  智能重连: 断线自动重连，保持订阅状态

数据优化:
  增量更新: 只推送变化的数据
  数据压缩: gzip压缩大量数据
  频率控制: 防止消息过载

缓存策略:
  本地缓存: 缓存最新数据状态
  离线支持: 断线时显示缓存数据
  数据同步: 重连后同步最新状态
```

## 📊 监控和调试

### 连接状态监控
```dart
class WebSocketMonitor {
  static void trackConnection(String event, Map<String, dynamic> data) {
    // 发送到分析服务
    FirebaseAnalytics.instance.logEvent(
      name: 'websocket_$event',
      parameters: data,
    );
  }

  static void trackMessage(String type, int size) {
    // 消息统计
    trackConnection('message_received', {
      'type': type,
      'size_bytes': size,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  static void trackLatency(String channel, int latency) {
    // 延迟监控
    trackConnection('latency', {
      'channel': channel,
      'latency_ms': latency,
    });
  }
}
```

### 调试工具
```dart
class WebSocketDebugger {
  static bool _debugEnabled = true;

  static void logMessage(String direction, Map<String, dynamic> message) {
    if (!_debugEnabled) return;

    print('WebSocket [$direction] ${DateTime.now()}: ${jsonEncode(message)}');
  }

  static void enableDebug(bool enabled) {
    _debugEnabled = enabled;
  }

  static Map<String, dynamic> getConnectionStats() {
    return {
      'connected': _isConnected,
      'subscriptions': _activeSubscriptions.length,
      'messagesReceived': _messageCount,
      'uptime': _connectionUptime,
    };
  }
}
```

通过这个WebSocket API规范，Flutter应用可以实现完整的实时数据交互功能，为用户提供流畅的交易体验和及时的信息更新。