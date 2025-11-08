# GPT-飞书部署 使用指南

## 项目简介

GPT-飞书部署是一个将飞书文档与 ChatGPT 集成的智能工具，支持：
- 📄 飞书文档一键发送至 GPT 项目池
- 💬 基于项目上下文的智能对话
- 📝 自动生成文档摘要和标签
- 🗂️ 多项目统一管理

---

## 快速开始

### 1. 环境准备

#### 必需条件
- Node.js >= 16.0.0
- 飞书企业账号
- OpenAI API Key（或其他兼容的 GPT API）

#### 安装依赖
```bash
npm install
# 或
yarn install
```

---

### 2. 配置说明

#### 2.1 创建配置文件

在项目根目录创建 `.env` 文件：

```env
# 飞书配置
FEISHU_APP_ID=your_app_id
FEISHU_APP_SECRET=your_app_secret
FEISHU_VERIFICATION_TOKEN=your_verification_token
FEISHU_ENCRYPT_KEY=your_encrypt_key

# OpenAI 配置
OPENAI_API_KEY=your_openai_api_key
OPENAI_API_BASE=https://api.openai.com/v1  # 可选，自定义 API 地址
OPENAI_MODEL=gpt-4  # 默认使用的模型

# 服务配置
PORT=3000
NODE_ENV=production
```

#### 2.2 飞书应用配置

1. **创建飞书应用**
   - 访问 [飞书开放平台](https://open.feishu.cn/)
   - 创建企业自建应用
   - 获取 App ID 和 App Secret

2. **配置权限**

   需要添加以下权限：
   - `docx:document` - 读取文档内容
   - `im:message` - 接收和发送消息
   - `im:message.group_at_msg` - 群组@消息

3. **配置事件订阅**

   添加以下事件回调：
   - 接收消息 v2.0 (`im.message.receive_v1`)
   - 文档变更事件（可选）

4. **配置回调地址**
   ```
   https://your-domain.com/api/feishu/webhook
   ```

---

### 3. 使用方法

#### 3.1 启动服务

```bash
# 开发环境
npm run dev

# 生产环境
npm start
```

#### 3.2 基本操作

##### 发送文档到项目池

1. **通过@机器人**
   ```
   @机器人 添加文档 [文档链接]
   ```

2. **通过命令**
   ```
   /add [文档链接] [项目名称]
   ```

##### 智能对话

1. **项目上下文对话**
   ```
   @机器人 在[项目名]中，[你的问题]
   ```

   示例：
   ```
   @机器人 在产品需求中，用户注册流程是什么？
   ```

2. **跨项目查询**
   ```
   @机器人 总结所有项目中关于登录的内容
   ```

##### 文档管理

1. **查看项目列表**
   ```
   /projects
   ```

2. **查看项目详情**
   ```
   /project [项目名称]
   ```

3. **搜索文档**
   ```
   /search [关键词]
   ```

4. **生成摘要**
   ```
   @机器人 总结[文档链接]
   ```

---

### 4. 高级功能

#### 4.1 自动标签

系统会自动为文档生成标签：
- 📋 需求文档
- 🔧 技术方案
- 📊 数据分析
- 📝 会议纪要
- 🐛 问题追踪

#### 4.2 智能摘要

每个添加的文档会自动生成：
- 核心要点（3-5条）
- 关键人物
- 重要时间节点
- 相关文档推荐

#### 4.3 多项目管理

```bash
# 创建项目
/create-project [项目名称] [项目描述]

# 移动文档
/move [文档ID] [目标项目]

# 合并项目
/merge [源项目] [目标项目]
```

---

### 5. API 接口

#### 5.1 添加文档

```http
POST /api/documents
Content-Type: application/json

{
  "url": "https://xxx.feishu.cn/docx/xxxxx",
  "project": "项目名称"
}
```

#### 5.2 查询对话

```http
POST /api/chat
Content-Type: application/json

{
  "message": "你的问题",
  "project": "项目名称",  // 可选
  "context": true         // 是否使用上下文
}
```

#### 5.3 获取项目列表

```http
GET /api/projects
```

---

### 6. 部署指南

#### 6.1 Docker 部署

```bash
# 构建镜像
docker build -t gpt-feishu-deploy .

# 运行容器
docker run -d \
  --name gpt-feishu \
  -p 3000:3000 \
  --env-file .env \
  gpt-feishu-deploy
```

#### 6.2 云服务器部署

```bash
# 使用 PM2 管理进程
npm install -g pm2
pm2 start npm --name "gpt-feishu" -- start
pm2 save
pm2 startup
```

#### 6.3 Serverless 部署

支持部署到：
- Vercel
- AWS Lambda
- 阿里云函数计算
- 腾讯云云函数

---

### 7. 常见问题

#### Q1: 如何处理大文档？
**A:** 系统会自动分块处理超过 8000 token 的文档，确保完整分析。

#### Q2: 支持哪些文档格式？
**A:** 目前支持飞书文档、电子表格、多维表格和知识库。

#### Q3: 如何保证数据安全？
**A:**
- 所有数据传输使用 HTTPS 加密
- 敏感信息存储加密
- 支持私有化部署

#### Q4: 回复速度慢怎么办？
**A:**
- 检查网络连接
- 确认 API Key 配额
- 考虑使用更快的模型（如 gpt-3.5-turbo）

#### Q5: 如何更新文档内容？
**A:** 重新发送文档链接即可，系统会自动更新缓存。

---

### 8. 最佳实践

1. **项目命名规范**
   - 使用清晰的项目名称
   - 建议按业务模块划分
   - 避免使用特殊字符

2. **文档组织**
   - 定期清理无用文档
   - 及时更新文档摘要
   - 合理使用标签分类

3. **对话技巧**
   - 提供明确的问题上下文
   - 指定项目范围以提高准确性
   - 使用追问功能深入了解

4. **性能优化**
   - 控制单个项目文档数量（建议 < 50）
   - 定期归档历史项目
   - 使用缓存减少 API 调用

---

### 9. 开发指南

#### 9.1 项目结构

```
gpt-feishu-deploy/
├── src/
│   ├── api/          # API 路由
│   ├── services/     # 业务逻辑
│   ├── utils/        # 工具函数
│   └── types/        # 类型定义
├── config/           # 配置文件
├── tests/            # 测试文件
└── docs/             # 文档
```

#### 9.2 本地开发

```bash
# 安装依赖
npm install

# 启动开发服务器
npm run dev

# 运行测试
npm test

# 代码检查
npm run lint
```

---

### 10. 更新日志

查看 [CHANGELOG.md](./CHANGELOG.md) 了解版本更新详情。

---

### 11. 技术支持

- 📖 [完整文档](https://github.com/your-repo/docs)
- 🐛 [问题反馈](https://github.com/your-repo/issues)
- 💬 [讨论区](https://github.com/your-repo/discussions)

---

### 12. 许可证

本项目采用 MIT 许可证，详见 [LICENSE](./LICENSE) 文件。
