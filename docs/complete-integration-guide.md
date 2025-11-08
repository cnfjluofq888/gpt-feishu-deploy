# 完整集成指南：Obsidian + MCP + 飞书 + GPT

## 🎯 概述

本指南介绍如何构建一个完整的知识管理和项目协作系统，整合：
- **飞书**：团队协作和文档管理
- **GPT**：智能处理和摘要
- **MCP**：标准化数据交互
- **Obsidian**：个人知识管理
- **Claude**：AI 助手自动化

## 📐 系统架构

```
┌──────────────────────────────────────────────────────────┐
│                     完整工作流                            │
└──────────────────────────────────────────────────────────┘

    飞书文档编写
         │
         ↓
    [Feishu MCP Server] ← 读取文档内容
         │
         ↓
    Claude 处理 ← 生成摘要、提取标签、分类
         │
         ↓
    GPT 项目池 ← 上下文对话、知识整合
         │
         ↓
    [Filesystem MCP] ← 写入 Markdown
         │
         ↓
    Obsidian Vault ← 知识图谱、检索、复盘
```

## 🚀 快速开始

### 第一步：环境准备

1. **安装必要工具**

```bash
# 安装 Node.js 和 npm（如果还没有）
# macOS
brew install node

# 安装 MCP SDK
npm install -g @modelcontextprotocol/sdk

# 克隆项目
git clone <your-repo>
cd gpt-feishu-deploy
```

2. **配置 Obsidian**

- 下载并安装 [Obsidian](https://obsidian.md/)
- 创建新的 Vault 或使用现有的
- 安装推荐插件：
  - Dataview
  - Templater
  - QuickAdd
  - Periodic Notes

3. **配置飞书应用**

在飞书开放平台创建应用并获取凭证：
- App ID
- App Secret
- 配置权限：文档读取、群组消息

### 第二步：配置 MCP Servers

创建配置文件 `mcp-config.json`：

```json
{
  "mcpServers": {
    "obsidian": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "/Users/yourname/Documents/ObsidianVault"
      ]
    },
    "feishu": {
      "command": "node",
      "args": ["./src/mcp-servers/feishu-server.js"],
      "env": {
        "FEISHU_APP_ID": "your-app-id",
        "FEISHU_APP_SECRET": "your-app-secret",
        "OBSIDIAN_VAULT_PATH": "/Users/yourname/Documents/ObsidianVault",
        "GPT_API_KEY": "your-gpt-api-key"
      }
    }
  }
}
```

### 第三步：设置 Obsidian Vault 结构

在你的 Vault 中创建以下结构：

```bash
cd /path/to/your/ObsidianVault

# 创建文件夹结构
mkdir -p {00-Inbox,01-Projects,02-Daily,03-Archive,04-Templates,05-Meta}

# 创建项目模板
cat > 04-Templates/project-template.md << 'EOF'
---
title: {{title}}
tags: [{{tags}}]
created: {{date}}
source: {{source}}
status: active
---

# {{title}}

## 📋 项目概述

## 🎯 目标

## 📝 摘要
{{summary}}

## 🏷️ 标签
{{tags}}

## 📎 相关链接
- 飞书文档：{{source}}
- 相关项目：

## 📅 时间线

## 💭 笔记

EOF

# 创建每日笔记模板
cat > 04-Templates/daily-template.md << 'EOF'
---
date: {{date}}
tags: [daily]
---

# {{date}}

## 📊 今日处理的文档

## ✅ 完成的任务

## 💡 想法和思考

## 🔗 相关链接

EOF
```

### 第四步：部署 MCP Server

创建飞书 MCP Server 文件：

```bash
mkdir -p src/mcp-servers
```

```javascript
// src/mcp-servers/feishu-server.js
// (使用之前 mcp-integration.md 中的完整代码)
```

启动测试：

```bash
node src/mcp-servers/feishu-server.js
```

## 💼 实际使用场景

### 场景 1: 每日工作流

**早上 9:00 - 同步昨日文档**

```javascript
// 自动脚本
async function morningSync() {
  // 1. 从飞书获取昨日更新的文档
  const docs = await feishuMCP.getRecentDocuments(24); // 24小时内

  // 2. 批量处理
  for (const doc of docs) {
    const summary = await gptProcess(doc);
    await obsidianMCP.createNote({
      folder: '00-Inbox',
      filename: `${doc.title}-${Date.now()}.md`,
      content: summary,
      tags: doc.tags
    });
  }

  // 3. 生成每日笔记
  const dailyNote = await generateDailyReport(docs);
  await obsidianMCP.createNote({
    folder: '02-Daily',
    filename: `${new Date().toISOString().split('T')[0]}.md`,
    content: dailyNote
  });
}
```

**与 Claude 对话**：

```
你: 今天早上帮我同步飞书文档

Claude: 好的，我开始同步昨日的飞书文档...
[使用 Feishu MCP] 找到 5 个新文档
[处理中] 正在生成摘要和标签...
[使用 Obsidian MCP] 已导出到 Inbox
已创建每日笔记：2024-11-08.md

今日同步完成：
- 新增文档：5 个
- 生成标签：12 个
- 关联项目：3 个
```

### 场景 2: 项目整理

**整理某个项目的所有相关文档**

```
你: 帮我整理"AI 助手开发"项目的所有文档

Claude:
1. [搜索飞书] 找到 15 个相关文档
2. [GPT 分析] 识别出主题分组：
   - 需求文档 (5个)
   - 技术方案 (4个)
   - 会议纪要 (6个)
3. [创建结构] 在 Obsidian 中建立项目文件夹
4. [建立链接] 自动关联相关文档

已创建项目结构：
01-Projects/AI助手开发/
├── 需求/
├── 技术方案/
├── 会议纪要/
└── 项目概览.md (包含所有双向链接)
```

### 场景 3: 智能搜索和问答

```
你: 之前有没有讨论过"用户认证方案"？

Claude:
[搜索飞书] 找到 3 个相关讨论
[搜索 Obsidian] 找到 2 个相关笔记
[GPT 汇总] 生成综合答案

找到以下讨论：
1. 【飞书】技术方案评审 - 2024-10-15
   - OAuth 2.0 + JWT 方案
   - 链接：[飞书文档]

2. 【Obsidian】技术架构笔记
   - 已采用 JWT + Refresh Token
   - 笔记：[[01-Projects/技术架构/认证方案]]

综合结论：
当前采用 JWT + Refresh Token 方案，详见...
```

### 场景 4: 自动化报告

**每周五生成项目进度报告**

```bash
# crontab: 每周五 17:00
0 17 * * 5 node scripts/weekly-report.js
```

```javascript
// scripts/weekly-report.js
async function generateWeeklyReport() {
  // 1. 从 Obsidian 读取本周所有笔记
  const weekNotes = await obsidianMCP.getNotesInRange(7);

  // 2. 从飞书获取本周文档更新
  const weekDocs = await feishuMCP.getRecentDocuments(7 * 24);

  // 3. 使用 Claude 生成报告
  const report = await claude.generateReport({
    notes: weekNotes,
    docs: weekDocs,
    template: 'weekly-summary'
  });

  // 4. 导出到 Obsidian 和飞书
  await obsidianMCP.createNote({
    folder: '05-Meta',
    filename: `周报-${getWeekNumber()}.md`,
    content: report
  });

  await feishuMCP.sendToGroup({
    groupId: 'your-group-id',
    content: report
  });
}
```

## 🎨 Obsidian 可视化技巧

### 1. 项目仪表板

创建 `05-Meta/dashboard.md`：

````markdown
# 🎯 项目仪表板

## 📊 项目总览

```dataview
TABLE
  tags as "标签",
  status as "状态",
  date(created) as "创建时间"
FROM "01-Projects"
WHERE status != "archived"
SORT created DESC
```

## 🔥 本周活跃项目

```dataview
TABLE
  file.mtime as "最后更新",
  tags
FROM "01-Projects"
WHERE date(file.mtime) >= date(today) - dur(7 days)
SORT file.mtime DESC
LIMIT 10
```

## 🏷️ 标签云

```dataview
TABLE WITHOUT ID
  tags as "标签",
  length(rows) as "使用次数"
FROM "01-Projects"
FLATTEN tags
GROUP BY tags
SORT length(rows) DESC
LIMIT 20
```

## 📈 趋势分析

```dataviewjs
// 本月创建的项目数量
const thisMonth = dv.pages('"01-Projects"')
  .where(p => p.created && p.created >= dv.date('now').minus({days: 30}));

dv.header(3, `本月新增项目: ${thisMonth.length}个`);
```
````

### 2. 知识图谱

使用 Obsidian Graph View 可视化：

```
设置 → Graph View → Groups

Group 1: tag:#project 颜色：蓝色
Group 2: tag:#urgent 颜色：红色
Group 3: tag:#feature 颜色：绿色
Group 4: tag:#docs 颜色：黄色
```

### 3. Canvas 看板

创建 Canvas 文件来可视化项目流程：

```
01-Projects/项目看板.canvas

[待处理] → [进行中] → [待审核] → [已完成]
```

## 🔧 高级自动化

### 使用 Templater 自动化

安装 Templater 插件后，创建模板：

```javascript
// 04-Templates/auto-project-creation.md
<%*
// 从飞书导入项目
const feishuDocId = await tp.system.prompt("输入飞书文档ID");

// 通过 MCP 获取文档内容
const doc = await feishuMCP.getDocument(feishuDocId);

// GPT 处理
const processed = await gptProcess(doc);

// 填充模板
tR += `---
title: ${processed.title}
tags: [${processed.tags.join(', ')}]
created: ${tp.date.now("YYYY-MM-DD")}
source: ${doc.url}
---

# ${processed.title}

## 摘要
${processed.summary}

## 内容
${processed.content}
`;
%>
```

### Webhook 集成

在飞书文档更新时自动触发：

```javascript
// src/webhooks/feishu-webhook.js
const express = require('express');
const app = express();

app.post('/webhook/feishu', async (req, res) => {
  const event = req.body;

  if (event.type === 'document.updated') {
    // 1. 获取文档内容
    const doc = await feishuAPI.getDocument(event.doc_id);

    // 2. GPT 处理
    const summary = await gptProcess(doc);

    // 3. 更新 Obsidian（通过 MCP 或直接文件操作）
    await updateObsidianNote(doc.id, summary);

    // 4. 通知用户
    await sendNotification(`文档已更新并同步到 Obsidian`);
  }

  res.json({ success: true });
});

app.listen(3000);
```

## 📊 最佳实践总结

### 1. 数据流规范

```
创建：飞书 → GPT → Obsidian
查询：Obsidian ← MCP ← Claude
更新：飞书 ⇄ Obsidian (双向同步)
归档：Obsidian → Archive (定期)
```

### 2. 命名规范

- **文件名**：`YYYY-MM-DD-标题.md`
- **项目文件夹**：`01-Projects/项目名/`
- **标签**：使用统一词典，避免近义词
- **双向链接**：使用 `[[项目名/文档名]]` 格式

### 3. 定期维护

每周任务：
- [ ] 清理 Inbox 中的文档
- [ ] 更新项目状态
- [ ] 归档已完成项目
- [ ] 生成周报

每月任务：
- [ ] 优化标签系统
- [ ] 重新组织知识图谱
- [ ] 备份 Vault（Git commit）
- [ ] 检查 MCP Server 日志

### 4. 安全建议

1. **敏感信息**：不要在 Obsidian 中存储密码等敏感信息
2. **权限控制**：MCP Server 使用最小权限原则
3. **备份策略**：使用 Git 版本控制 + 云备份
4. **API 限流**：避免频繁调用飞书 API

## 🎓 学习路径

### 入门（第 1 周）
- [ ] 安装并配置 Obsidian
- [ ] 创建基础文件夹结构
- [ ] 手动导入几个飞书文档

### 进阶（第 2-3 周）
- [ ] 配置 MCP Servers
- [ ] 实现自动同步
- [ ] 使用 Dataview 查询

### 高级（第 4+ 周）
- [ ] 自定义 MCP Server
- [ ] 实现 Webhook 集成
- [ ] 构建完整自动化工作流

## 🔗 资源链接

- [Obsidian 官方文档](https://help.obsidian.md/)
- [MCP 协议文档](https://modelcontextprotocol.io/)
- [飞书开放平台](https://open.feishu.cn/)
- [Claude API 文档](https://docs.anthropic.com/)
- [Dataview 查询语法](https://blacksmithgu.github.io/obsidian-dataview/)

## ❓ 常见问题

**Q: MCP Server 连接失败怎么办？**
A: 检查配置文件中的路径和环境变量，确保 Node.js 版本 >= 18

**Q: Obsidian 同步冲突如何处理？**
A: 使用 Git 管理 Vault，遇到冲突时手动 merge

**Q: 如何处理大量历史文档？**
A: 使用批处理脚本，每次处理 50 个，避免 API 限流

**Q: 能否支持其他笔记工具？**
A: 可以，只需替换 Obsidian MCP Server 为其他工具的 MCP Server

## 🎉 总结

通过整合 Obsidian + MCP + 飞书 + GPT，你可以构建一个强大的知识管理系统：

✅ **自动化**：减少手动操作，提高效率
✅ **智能化**：AI 辅助摘要、标签、分类
✅ **结构化**：知识图谱，方便检索和关联
✅ **可扩展**：通过 MCP 可以接入更多工具

开始使用这套系统，让知识管理和项目协作更高效！
