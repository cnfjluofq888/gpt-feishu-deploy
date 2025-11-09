# Obsidian AI 工作流搭建完整教程

## 📋 目录

- [前置准备](#前置准备)
- [第一步：安装 Claude Code](#第一步安装-claude-code)
- [第二步：配置 Kimi K2 Thinking](#第二步配置-kimi-k2-thinking)
- [第三步：配置飞书 MCP](#第三步配置飞书-mcp)
- [第四步：配置其他 MCP 服务](#第四步配置其他-mcp-服务)
- [第五步：配置提示词模板](#第五步配置提示词模板)
- [验证配置](#验证配置)
- [使用示例](#使用示例)
- [常见问题](#常见问题)

---

## 前置准备

### 1. 必需软件

- **Node.js** (v18 或以上版本)
  ```bash
  # 检查是否已安装
  node --version

  # 如未安装，从官网下载：https://nodejs.org/
  ```

- **Obsidian**
  - 下载地址：https://obsidian.md/
  - 安装 Terminal 插件（在 Obsidian 社区插件中搜索 "Terminal"）

- **代理工具**（可选但推荐）
  - 用于加速 npm 安装和 API 访问
  - 如果使用 Clash，建议开启 TUN 模式

### 2. 必需账号

1. **Kimi 开放平台账号**
   - 注册地址：https://platform.moonshot.cn/
   - 申请 API Key：https://platform.moonshot.cn/console/api-keys
   - 充值余额（建议至少 10 元）

2. **飞书开放平台账号**
   - 注册地址：https://open.feishu.cn/
   - 需要创建自建应用

---

## 第一步：安装 Claude Code

### 1.1 全局安装 Claude Code

打开终端（Terminal），执行以下命令：

```bash
npm install -g @anthropic-ai/claude-code
```

如果安装速度慢，可以配置 npm 镜像：

```bash
# 使用淘宝镜像
npm config set registry https://registry.npmmirror.com

# 然后重新安装
npm install -g @anthropic-ai/claude-code
```

### 1.2 验证安装

```bash
claude --version
```

如果显示版本号，说明安装成功。

---

## 第二步：配置 Kimi K2 Thinking

### 2.1 获取 Kimi API Key

1. 访问 https://platform.moonshot.cn/console/api-keys
2. 点击「创建 API Key」
3. 复制生成的 Key（格式：sk-xxx...）

### 2.2 配置环境变量

在 Obsidian 的 Terminal 插件中，或系统终端中执行：

```bash
export ANTHROPIC_BASE_URL="https://api.moonshot.cn/anthropic/"
export ANTHROPIC_API_KEY="替换为你的Kimi API Key"
export ANTHROPIC_MODEL="kimi-k2-thinking-turbo"
export ANTHROPIC_SMALL_FAST_MODEL="kimi-k2-thinking-turbo"
```

**重要说明：**
- 将 `替换为你的Kimi API Key` 改为实际的 API Key
- 这些环境变量在终端关闭后会失效，需要重新设置
- 如需永久配置，见下方"永久配置方法"

### 2.3 永久配置方法（推荐）

**macOS/Linux 用户：**

编辑 `~/.bashrc` 或 `~/.zshrc` 文件（取决于你使用的 shell）：

```bash
# 编辑配置文件
nano ~/.bashrc  # 或 nano ~/.zshrc

# 添加以下内容（将 API Key 替换为你的实际 Key）
export ANTHROPIC_BASE_URL="https://api.moonshot.cn/anthropic/"
export ANTHROPIC_API_KEY="你的Kimi API Key"
export ANTHROPIC_MODEL="kimi-k2-thinking-turbo"
export ANTHROPIC_SMALL_FAST_MODEL="kimi-k2-thinking-turbo"

# 保存后执行
source ~/.bashrc  # 或 source ~/.zshrc
```

**Windows 用户：**

1. 右键「此电脑」→「属性」→「高级系统设置」→「环境变量」
2. 在「用户变量」中新建以下变量：
   - `ANTHROPIC_BASE_URL` = `https://api.moonshot.cn/anthropic/`
   - `ANTHROPIC_API_KEY` = `你的Kimi API Key`
   - `ANTHROPIC_MODEL` = `kimi-k2-thinking-turbo`
   - `ANTHROPIC_SMALL_FAST_MODEL` = `kimi-k2-thinking-turbo`

### 2.4 启动 Claude Code

在 Obsidian 的 Terminal 中，或任何终端中执行：

```bash
claude
```

如果看到 Claude Code 的欢迎界面，说明配置成功！

**使用技巧：**
- 按住 **Tab** 键可以切换 Thinking 模式的开关
- 建议始终开启 Thinking 模式，以获得更好的推理能力

---

## 第三步：配置飞书 MCP

### 3.1 创建飞书自建应用

1. **登录飞书开放平台**
   - 访问：https://open.feishu.cn/app
   - 点击「创建自建应用」

2. **基本信息配置**
   - 应用名称：随意（如"Obsidian AI 助手"）
   - 应用描述：随意
   - 创建完成后，记录 **App ID** 和 **App Secret**

### 3.2 配置应用权限

在应用管理页面，找到「权限管理」：

1. **复制以下权限代码**：
   ```
   im:chat:create, im:chat, im:message, wiki:wiki, wiki:wiki:readonly, docx:document, bitable:app, drive:drive, docs:document:import, contact:user.id:readonly
   ```

2. **在「权限管理」页面**：
   - 在搜索框粘贴上述权限代码
   - 逐个添加这些权限（应用身份权限和用户身份权限都要添加）

3. **添加多维表格权限**：
   - 搜索 "bitable"
   - 将所有多维表格相关权限都添加上

### 3.3 配置安全设置

1. 在应用管理页面，找到「安全设置」
2. 在「重定向 URL」中添加：
   ```
   http://localhost:3000/callback
   ```

### 3.4 安装并授权飞书 MCP

在终端中执行：

```bash
npx -y @larksuiteoapi/lark-mcp login -a <你的App ID> -s <你的App Secret>
```

**注意：** 将 `<你的App ID>` 和 `<你的App Secret>` 替换为实际值

执行后会自动打开浏览器进行授权，点击「同意授权」即可。

### 3.5 在 Obsidian 仓库中配置 MCP

在你的 Obsidian 仓库根目录下创建 `.mcp.json` 文件：

```bash
cd /path/to/your/obsidian/vault
nano .mcp.json
```

粘贴以下内容（记得替换 App ID 和 App Secret）：

```json
{
  "mcpServers": {
    "lark-mcp": {
      "command": "npx",
      "args": [
        "-y",
        "@larksuiteoapi/lark-mcp",
        "mcp",
        "-a",
        "你的飞书应用AppID",
        "-s",
        "你的飞书应用Secret",
        "--oauth"
      ]
    }
  }
}
```

---

## 第四步：配置其他 MCP 服务

根据文章中提到的功能，还需要配置以下 MCP 服务：

### 4.1 配置联网搜索 MCP

在 `.mcp.json` 中添加搜索服务（推荐使用 Brave Search 或 Tavily）：

**方式一：Brave Search**

1. 获取 API Key：https://api.search.brave.com/app/keys
2. 添加到 `.mcp.json`：

```json
{
  "mcpServers": {
    "lark-mcp": { ... },
    "brave-search": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-brave-search"
      ],
      "env": {
        "BRAVE_API_KEY": "你的Brave Search API Key"
      }
    }
  }
}
```

**方式二：使用 Kimi 内置搜索**

Kimi K2 Thinking 本身支持联网搜索，无需额外配置。

### 4.2 配置 Unsplash 图片搜索 MCP

1. 获取 Unsplash API Key：https://unsplash.com/developers
2. 添加到 `.mcp.json`：

```json
{
  "mcpServers": {
    "lark-mcp": { ... },
    "unsplash": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-server-unsplash"
      ],
      "env": {
        "UNSPLASH_ACCESS_KEY": "你的Unsplash Access Key"
      }
    }
  }
}
```

### 4.3 配置 MiniMax 图片生成 MCP

1. 获取 MiniMax API Key：https://platform.minimaxi.com/
2. 添加到 `.mcp.json`：

```json
{
  "mcpServers": {
    "lark-mcp": { ... },
    "minimax": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-server-minimax"
      ],
      "env": {
        "MINIMAX_API_KEY": "你的MiniMax API Key",
        "MINIMAX_GROUP_ID": "你的Group ID"
      }
    }
  }
}
```

### 4.4 配置 Playwright（用于截图）

```bash
# 安装 Playwright MCP
npm install -g @playwright/mcp-server

# 安装浏览器
npx playwright install chromium
```

添加到 `.mcp.json`：

```json
{
  "mcpServers": {
    "lark-mcp": { ... },
    "playwright": {
      "command": "npx",
      "args": [
        "@playwright/mcp-server"
      ]
    }
  }
}
```

### 4.5 完整的 .mcp.json 示例

见项目中的 `.mcp.json.template` 文件。

---

## 第五步：配置提示词模板

在 Obsidian 仓库中创建提示词文件夹和模板文件。

### 5.1 创建提示词目录

```bash
mkdir -p 提示词模板
```

### 5.2 创建各种提示词文件

详细的提示词模板文件会在项目的 `prompts/` 目录中提供，包括：

- `文章生成提示词.md` - 完整文章生成工作流
- `文章信息图生成提示词.md` - 信息图生成
- `上传oss提示词.md` - 图片上传到 OSS
- `选题调研提示词.md` - 选题调研分析
- `爆款标题生成提示词.md` - 标题仿写

---

## 验证配置

### 测试 1：Claude Code 基础功能

在 Obsidian Terminal 中启动 Claude Code：

```bash
claude
```

输入测试命令：

```
你好，请介绍一下你自己
```

如果收到回复，说明基础配置成功。

### 测试 2：Thinking 模式

按住 **Tab** 键，确保 Thinking 模式已开启（会显示提示）。

输入：

```
请用 thinking 模式思考：如何提升写作效率？
```

如果能看到详细的思考过程，说明 Thinking 模式正常。

### 测试 3：飞书 MCP

输入：

```
帮我创建一个飞书多维表格，名称为"测试表格"，包含字段：姓名、年龄、职位
```

如果能成功创建表格，说明飞书 MCP 配置成功。

### 测试 4：图片搜索

输入：

```
使用 Unsplash 帮我搜索一张"夕阳"的图片
```

### 测试 5：完整工作流

输入：

```
请帮我写一篇关于"AI 提升工作效率"的简短文章，包括调研和配图
```

---

## 使用示例

### 示例 1：选题调研

```
我打算写一篇关于「AI Agent」的文章，请帮我搜索查询它的最新信息，包括（但不限于）关键技术、应用场景、行业趋势。请帮我汇总一份调研报告，并以 md 文件保存在当前文件夹下的「调研报告」中。
```

### 示例 2：数据同步到飞书

```
请阅读"调研报告"文件夹中的"AI Agent调研报告.md"文件，帮我创建一个名为「AI Agent 技术对比」的飞书多维表格。
表格需要包含以下字段：技术名称、公司、核心能力、应用场景、优势
请从报告中提取相关信息填充到表格中。
```

### 示例 3：生成配图

```
使用 minimax 为我生成一张关于"AI 机器人工作"的插画，风格要简约现代。生成后保存到当前文件夹。
```

### 示例 4：完整文章生成

```
请你严格按照"文章生成提示词.md"要求，生成一篇主题为"AI 如何改变工作方式"的文章
```

---

## 常见问题

### Q1: Claude Code 无法启动

**A:** 检查环境变量是否正确配置：

```bash
echo $ANTHROPIC_API_KEY
echo $ANTHROPIC_BASE_URL
```

如果输出为空，说明环境变量未生效，需要重新配置。

### Q2: Kimi API 调用失败

**A:** 可能的原因：
1. API Key 错误或已失效 - 重新生成
2. 余额不足 - 充值
3. 网络问题 - 检查代理设置

### Q3: 飞书 MCP 授权失败

**A:** 检查：
1. 重定向 URL 是否正确配置
2. 权限是否完整添加
3. 应用是否已启用

### Q4: 图片 MCP 无法使用

**A:** 确保：
1. API Key 正确配置
2. `.mcp.json` 中的环境变量格式正确
3. 网络连接正常

### Q5: 提示词不生效

**A:** 检查：
1. 提示词文件路径是否正确
2. 文件名是否完全匹配（包括大小写）
3. 文件编码是否为 UTF-8

---

## 进阶配置

### 配置 OSS 图片上传

如需将图片上传到阿里云 OSS、腾讯云 COS 等，需要额外配置相关 MCP 服务。

详见项目中的 `OSS_SETUP.md` 文件（待补充）。

### 自定义提示词

你可以根据自己的需求修改提示词模板，让 AI 更符合你的写作风格。

### 集成更多 MCP 服务

可以在 https://github.com/modelcontextprotocol/servers 查看更多官方 MCP 服务。

---

## 获取帮助

如遇到问题，可以：

1. 查看 Claude Code 官方文档：https://docs.claude.com/
2. 查看 Kimi 开放平台文档：https://platform.moonshot.cn/docs
3. 查看飞书 MCP 文档：https://github.com/larksuite/lark-mcp

---

## 更新日志

- 2025-11-09：初始版本创建

---

**祝你使用愉快！如有问题，随时询问。** 🚀
