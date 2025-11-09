# 快速开始指南 🚀

> 5 分钟快速搭建 Obsidian AI 工作流

## 最简配置（3 步）

### 步骤 1：安装 Claude Code

```bash
# 安装 Claude Code
npm install -g @anthropic-ai/claude-code

# 验证安装
claude --version
```

### 步骤 2：配置 Kimi K2 Thinking

1. 获取 API Key：访问 https://platform.moonshot.cn/console/api-keys

2. 配置环境变量：

```bash
export ANTHROPIC_BASE_URL="https://api.moonshot.cn/anthropic/"
export ANTHROPIC_API_KEY="sk-你的API-Key"
export ANTHROPIC_MODEL="kimi-k2-thinking-turbo"
export ANTHROPIC_SMALL_FAST_MODEL="kimi-k2-thinking-turbo"
```

3. 启动 Claude Code：

```bash
claude
```

看到欢迎界面，说明配置成功！✅

### 步骤 3：开始使用

在 Claude Code 中输入：

```
你好，请介绍一下你自己，并告诉我你有什么能力
```

如果能收到回复，恭喜你，基础配置完成！🎉

---

## 进阶配置（可选）

### 配置飞书 MCP（推荐）

**用途**：将数据同步到飞书多维表格、文档等

1. **创建飞书应用**
   - 访问：https://open.feishu.cn/app
   - 点击「创建自建应用」
   - 记录 App ID 和 App Secret

2. **配置权限**
   - 复制权限代码：
     ```
     im:chat:create, im:chat, im:message, wiki:wiki, wiki:wiki:readonly, docx:document, bitable:app, drive:drive, docs:document:import, contact:user.id:readonly
     ```
   - 在应用「权限管理」页面添加这些权限
   - 添加所有多维表格（bitable）相关权限

3. **安全设置**
   - 在「安全设置」中添加重定向 URL：`http://localhost:3000/callback`

4. **授权登录**
   ```bash
   npx -y @larksuiteoapi/lark-mcp login -a <你的App ID> -s <你的App Secret>
   ```

   在浏览器中点击「同意授权」

5. **配置 .mcp.json**

   在你的 Obsidian 仓库根目录创建 `.mcp.json`：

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
           "你的App ID",
           "-s",
           "你的App Secret",
           "--oauth"
         ]
       }
     }
   }
   ```

6. **测试**

   在 Claude Code 中输入：
   ```
   帮我创建一个飞书多维表格，名称为"测试表格"，包含字段：姓名、年龄
   ```

---

## 使用示例

### 示例 1：快速调研

```
我打算写一篇关于「人工智能」的文章，请帮我搜索最新信息，并生成调研报告
```

### 示例 2：生成文章

```
请帮我写一篇关于「提升工作效率」的文章，包含：
1. 调研最新方法
2. 生成 3-5 个标题供选择
3. 撰写正文（1000-1500字）
4. 配图建议
```

### 示例 3：数据同步飞书

```
请将以下数据创建为飞书多维表格：

产品名称：iPhone 15
价格：5999
发布日期：2023-09-15
```

### 示例 4：标题生成

```
帮我为主题「AI 工具推荐」生成 5 个吸引人的标题
```

---

## 常用提示词模板

### 📝 文章创作

```
请你按照以下要求生成一篇文章：
主题：{你的主题}
字数：{字数要求}
风格：{专业/轻松/科普等}
要求：
1. 先进行主题调研
2. 生成 5 个候选标题
3. 撰写正文
4. 添加配图建议
```

### 🔍 深度调研

```
请帮我调研「{主题}」，包括：
- 最新进展（近 3 个月）
- 核心技术/特点
- 应用场景和案例
- 行业对比分析
- 未来趋势

并生成详细的调研报告，保存为 md 文件
```

### 📊 数据整理

```
请阅读文件「{文件名}」，提取其中的关键数据，创建飞书多维表格，包含以下字段：
- {字段1}
- {字段2}
- {字段3}
```

### 🎨 配图生成

```
请为主题「{主题}」生成一张配图：
风格：{简约/科技/插画等}
要求：{具体要求}
```

---

## 快捷操作

### 在 Obsidian 中使用

1. **安装 Terminal 插件**
   - 打开 Obsidian
   - 设置 → 社区插件 → 搜索 "Terminal"
   - 安装并启用

2. **在 Obsidian 中启动 Claude Code**
   - 打开 Terminal 插件（快捷键）
   - 输入 `claude`
   - 开始使用

### 配置快捷命令

在你的 shell 配置文件（`~/.bashrc` 或 `~/.zshrc`）中添加：

```bash
# 快速启动 Claude Code
alias cc="claude"

# 快速切换到 Obsidian 目录并启动 Claude Code
alias obscc="cd /path/to/your/obsidian/vault && claude"

# 配置 Kimi 环境变量（永久生效）
export ANTHROPIC_BASE_URL="https://api.moonshot.cn/anthropic/"
export ANTHROPIC_API_KEY="你的API Key"
export ANTHROPIC_MODEL="kimi-k2-thinking-turbo"
export ANTHROPIC_SMALL_FAST_MODEL="kimi-k2-thinking-turbo"
```

保存后执行：
```bash
source ~/.bashrc  # 或 source ~/.zshrc
```

---

## 费用说明

### Kimi K2 Thinking 定价

- **输入**：约 ¥1.00 / 1M tokens
- **输出**：约 ¥3.00 / 1M tokens

**实际使用成本估算**：

| 任务 | 预计 tokens | 预计费用 |
|------|-------------|----------|
| 简单问答 | 500 - 2K | ¥0.001 - ¥0.01 |
| 文章调研 | 5K - 15K | ¥0.01 - ¥0.05 |
| 生成文章（1500字） | 10K - 30K | ¥0.05 - ¥0.15 |
| 完整工作流 | 30K - 100K | ¥0.15 - ¥0.50 |

**建议充值**：首次使用充值 10-20 元即可体验较长时间。

---

## 故障排查

### 问题 1：找不到 claude 命令

**解决方案**：
```bash
# 重新安装
npm install -g @anthropic-ai/claude-code

# 检查 npm 全局路径
npm config get prefix

# 将全局路径添加到 PATH
export PATH="$PATH:$(npm config get prefix)/bin"
```

### 问题 2：API 调用失败

**解决方案**：
1. 检查 API Key 是否正确
2. 检查网络连接
3. 检查余额是否充足
4. 查看环境变量是否生效：
   ```bash
   echo $ANTHROPIC_API_KEY
   echo $ANTHROPIC_BASE_URL
   ```

### 问题 3：飞书 MCP 授权失败

**解决方案**：
1. 检查重定向 URL 配置
2. 检查权限是否完整
3. 重新执行授权命令
4. 检查应用是否已启用

### 问题 4：中文乱码

**解决方案**：
```bash
# macOS/Linux
export LANG=zh_CN.UTF-8

# 或在配置文件中添加
echo 'export LANG=zh_CN.UTF-8' >> ~/.bashrc
source ~/.bashrc
```

---

## 下一步

✅ 基础配置完成后，你可以：

1. **查看完整教程**：`OBSIDIAN_WORKFLOW_SETUP.md`
2. **探索提示词模板**：`prompts/` 目录
3. **配置更多 MCP 服务**：图片搜索、图片生成等
4. **定制工作流**：根据你的需求调整

---

## 获取帮助

- **问题反馈**：在使用过程中遇到问题，可以直接在 Claude Code 中询问
- **文档查看**：详细文档见 `OBSIDIAN_WORKFLOW_SETUP.md`
- **社区交流**：（可以添加社区链接）

---

**🎉 恭喜你！现在可以开始享受 AI 增强的写作体验了！**

试试对 Claude Code 说：
```
请帮我规划一篇关于「时间管理」的文章，从调研到成稿的完整流程
```
