# 百度服务配置指南

HRC非遗通平台使用多项百度云服务,本文档提供详细的申请和配置步骤。

## 目录

1. [百度AI开放平台 - API Key申请](#百度ai开放平台)
2. [百度BOS云存储 - Bucket创建](#百度bos云存储)
3. [百度超级链 - NFT服务配置](#百度超级链)
4. [环境变量配置](#环境变量配置)

---

## 百度AI开放平台

### 1.1 服务说明

HRC平台使用百度AI开放平台的以下服务:

- **文化价值评估API**: 对非遗项目进行AI辅助价值评估
- **图像识别API**: 识别和分类非遗作品图片
- **内容审核API**: 审核用户上传的内容合规性
- **自然语言处理API**: 分析用户评论和描述文本

### 1.2 申请步骤

#### Step 1: 注册百度账号
1. 访问百度AI开放平台: https://ai.baidu.com/
2. 点击右上角"控制台"或"登录"
3. 使用百度账号登录(如无账号,先注册)

#### Step 2: 实名认证
1. 进入控制台后,点击右上角用户名
2. 选择"账号管理" > "实名认证"
3. 根据企业/个人情况完成认证
   - **企业认证**: 需要营业执照、法人信息
   - **个人认证**: 需要身份证信息

#### Step 3: 创建应用
1. 在控制台首页,选择"人工智能" > "文字识别"(或其他需要的服务)
2. 点击"创建应用"
3. 填写应用信息:
   ```
   应用名称: HRC非遗通平台
   应用类型: Web应用
   应用描述: 非遗文化传承与数字化资产保护平台
   接口选择: 根据需要勾选所需API
   ```
4. 提交创建

#### Step 4: 获取API Key和Secret Key
1. 应用创建成功后,在"应用列表"中找到刚创建的应用
2. 点击"管理"进入应用详情
3. 在"API Key"和"Secret Key"处复制凭证:
   ```
   API Key: 24位字符串 (如: AbCdEfGhIjKlMnOpQrStUvWx)
   Secret Key: 32位字符串 (如: AbCdEfGhIjKlMnOpQrStUvWxYz123456)
   ```

#### Step 5: 配置到环境变量
将获取的凭证配置到 `backend/.env.development`:
```env
BAIDU_API_KEY=你的API_Key
BAIDU_SECRET_KEY=你的Secret_Key
```

### 1.3 API调用测试

创建测试脚本验证API Key配置:

```bash
# 进入backend目录
cd backend

# 创建测试脚本
node scripts/test-baidu-ai.js
```

测试脚本内容(`backend/scripts/test-baidu-ai.js`):
```javascript
const axios = require('axios');
require('dotenv').config({ path: '.env.development' });

async function getAccessToken() {
  const url = 'https://aip.baidubce.com/oauth/2.0/token';
  const params = {
    grant_type: 'client_credentials',
    client_id: process.env.BAIDU_API_KEY,
    client_secret: process.env.BAIDU_SECRET_KEY
  };

  try {
    const response = await axios.get(url, { params });
    console.log('✅ 百度AI API Key验证成功!');
    console.log('Access Token:', response.data.access_token);
    return response.data.access_token;
  } catch (error) {
    console.error('❌ API Key验证失败:', error.response?.data || error.message);
    process.exit(1);
  }
}

getAccessToken();
```

### 1.4 服务限额

**免费额度** (个人认证):
- 通用文字识别: 500次/天
- 图像识别: 500次/天
- 内容审核: 500次/天

**企业认证**: 可获得更高配额或购买付费套餐

**计费方式**: 按调用次数计费,超出免费额度后按阶梯定价

---

## 百度BOS云存储

### 2.1 服务说明

百度对象存储(BOS)用于存储:
- 非遗作品图片和视频
- 用户上传的文件
- NFT数字资产元数据

### 2.2 创建Bucket

#### Step 1: 开通BOS服务
1. 访问百度智能云: https://cloud.baidu.com/
2. 登录百度账号
3. 搜索"对象存储BOS"
4. 点击"立即使用"开通服务

#### Step 2: 创建Bucket
1. 进入BOS控制台: https://console.bce.baidu.com/bos/
2. 点击左侧"Bucket列表" > "创建Bucket"
3. 配置Bucket参数:
   ```
   Bucket名称:
     - 开发环境: hrc-heritage-assets-dev
     - 生产环境: hrc-heritage-assets

   所属地域: 北京 (bj)

   存储类型: 标准存储 (Standard)

   读写权限:
     - 开发环境: 公共读 (public-read)
     - 生产环境: 私有 (private) + CDN加速

   版本控制: 关闭 (可选)

   日志记录: 开启 (建议)
   ```
4. 点击"确定"创建

#### Step 3: 配置跨域资源共享(CORS)
1. 进入创建的Bucket详情页
2. 点击"权限管理" > "跨域资源共享CORS"
3. 添加CORS规则:
   ```
   允许的来源:
     - 开发: http://localhost:*
     - 生产: https://app.hrcplatform.com

   允许的方法: GET, POST, PUT, DELETE, HEAD

   允许的Headers: *

   暴露的Headers: ETag, x-bce-request-id

   最大缓存时间: 3600秒
   ```

#### Step 4: 获取访问凭证
1. 点击右上角用户名 > "安全认证"
2. 选择"Access Key管理"
3. 创建新的Access Key:
   ```
   Access Key ID: 20位字符串
   Secret Access Key: 32位字符串
   ```
4. **重要**: 立即保存Secret Access Key,离开页面后无法再次查看

#### Step 5: 配置环境变量
将Bucket信息和访问凭证配置到 `.env.development`:
```env
BAIDU_BOS_BUCKET=hrc-heritage-assets-dev
BAIDU_BOS_REGION=bj
BAIDU_BOS_ENDPOINT=https://bj.bcebos.com
BAIDU_BOS_ACCESS_KEY_ID=你的AccessKeyID
BAIDU_BOS_SECRET_ACCESS_KEY=你的SecretAccessKey
```

### 2.3 BOS SDK使用示例

安装依赖:
```bash
npm install @baiducloud/sdk
```

上传文件示例:
```javascript
const BosClient = require('@baiducloud/sdk').BosClient;

const config = {
  endpoint: process.env.BAIDU_BOS_ENDPOINT,
  credentials: {
    ak: process.env.BAIDU_BOS_ACCESS_KEY_ID,
    sk: process.env.BAIDU_BOS_SECRET_ACCESS_KEY
  }
};

const client = new BosClient(config);
const bucket = process.env.BAIDU_BOS_BUCKET;

// 上传文件
async function uploadFile(localFile, objectKey) {
  try {
    const response = await client.putObjectFromFile(bucket, objectKey, localFile);
    console.log('上传成功:', response);
    return response;
  } catch (error) {
    console.error('上传失败:', error);
    throw error;
  }
}

// 获取文件URL
function getFileUrl(objectKey) {
  return `${config.endpoint}/${bucket}/${objectKey}`;
}
```

### 2.4 目录结构规范

```
hrc-heritage-assets-dev/
├── assets/                   # 非遗作品资产
│   ├── images/              # 图片
│   │   └── {asset_id}/      # 按资产ID组织
│   ├── videos/              # 视频
│   └── documents/           # 文档
├── nft/                     # NFT元数据
│   └── metadata/            # JSON元数据文件
├── user-uploads/            # 用户上传
│   └── {user_id}/           # 按用户ID组织
└── temp/                    # 临时文件(定期清理)
```

---

## 百度超级链

### 3.1 服务说明

百度超级链(XuperChain)用于:
- NFT数字资产铸造和交易
- 资产所有权上链存证
- 传承基金智能合约

### 3.2 开通步骤

#### Step 1: 开通超级链服务
1. 访问百度超级链官网: https://xuper.baidu.com/
2. 点击"控制台"登录
3. 完成企业认证(超级链要求企业身份)
4. 开通"智能合约"和"NFT"服务

#### Step 2: 创建链账户
1. 进入超级链控制台
2. 创建链账户(链上身份)
3. 保存账户地址和私钥

#### Step 3: 配置环境变量
```env
XUPER_CHAIN_TYPE=xuper
XUPER_NODE_URL=https://xuper.baidu.com
XUPER_CHAIN_NAME=xuper
XUPER_NFT_API_BASE=https://aip.baidubce.com/rpc/2.0/smartapp/nft
```

### 3.3 NFT API调用

百度NFT API需要access_token认证:
```javascript
// 获取access_token(与AI API共用凭证)
const accessToken = await getAccessToken();

// 铸造NFT
const nftData = {
  access_token: accessToken,
  name: '非遗作品名称',
  description: '作品描述',
  image_url: 'https://bj.bcebos.com/hrc-heritage-assets/...',
  metadata: {
    artist: '传承人姓名',
    category: '非遗类别',
    created_at: '2025-10-01'
  }
};

const response = await axios.post(
  `${process.env.XUPER_NFT_API_BASE}/mint`,
  nftData
);
```

---

## 环境变量配置

### 4.1 完整配置检查清单

确保以下环境变量已正确配置:

**百度AI开放平台**:
```env
✅ BAIDU_API_KEY=已填写24位字符
✅ BAIDU_SECRET_KEY=已填写32位字符
```

**百度BOS云存储**:
```env
✅ BAIDU_BOS_BUCKET=hrc-heritage-assets-dev
✅ BAIDU_BOS_REGION=bj
✅ BAIDU_BOS_ENDPOINT=https://bj.bcebos.com
✅ BAIDU_BOS_ACCESS_KEY_ID=已填写20位字符
✅ BAIDU_BOS_SECRET_ACCESS_KEY=已填写32位字符
```

**百度超级链**:
```env
✅ XUPER_CHAIN_TYPE=xuper
✅ XUPER_NODE_URL=https://xuper.baidu.com
✅ XUPER_CHAIN_NAME=xuper
✅ XUPER_NFT_API_BASE=https://aip.baidubce.com/rpc/2.0/smartapp/nft
```

### 4.2 验证脚本

运行以下命令验证所有百度服务配置:
```bash
cd backend
node scripts/verify-baidu-services.js
```

该脚本将检查:
1. 环境变量是否完整
2. API Key是否有效
3. BOS Bucket是否可访问
4. 超级链连接是否正常

---

## 常见问题

### Q1: API Key提示无效?
**A**: 检查以下几点:
1. 确认API Key和Secret Key没有多余空格
2. 确认应用状态为"正常"(未被冻结)
3. 确认选择的API接口已启用
4. 尝试重新生成凭证

### Q2: BOS上传失败?
**A**: 可能原因:
1. Access Key配置错误
2. Bucket名称拼写错误
3. 区域(Region)配置不匹配
4. CORS配置未生效(等待5-10分钟)

### Q3: NFT API调用失败?
**A**: 超级链服务需要:
1. 企业认证(个人账号无法使用)
2. 完成区块链账户创建
3. 可能需要充值(具体查看控制台)

---

## 下一步

完成百度服务配置后:
1. 运行验证脚本确认配置正确
2. 更新项目记忆: 百度服务配置完成
3. 继续TASK-1.2: 数据库Schema初始化

---

**文档版本**: v1.0
**最后更新**: 2025-10-01
**维护者**: HRC平台开发团队
