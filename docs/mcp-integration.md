# MCP (Model Context Protocol) 集成指南

## 📋 什么是 MCP？

Model Context Protocol (MCP) 是 Anthropic 开发的开放协议，允许 AI 助手（如 Claude）与外部数据源和工具进行标准化交互。

## 🎯 在 gpt-feishu-deploy 中的应用场景

### 1. 核心价值

```
飞书文档 ←→ MCP Server ←→ Claude ←→ 项目池管理
                 ↓
            Obsidian Vault
```

通过 MCP，Claude 可以：
- 直接访问你的飞书文档
- 读写 Obsidian Vault 中的笔记
- 管理项目池和标签系统
- 执行自动化任务

## 🔧 MCP Server 配置

### 方案一：使用官方 Filesystem MCP Server

用于访问 Obsidian Vault：

```json
{
  "mcpServers": {
    "obsidian-vault": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "/path/to/your/obsidian-vault"
      ]
    }
  }
}
```

### 方案二：自定义飞书 MCP Server

创建专门的飞书集成服务器：

```javascript
// feishu-mcp-server.js
import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import {
  ListResourcesRequestSchema,
  ReadResourceRequestSchema,
  ListToolsRequestSchema,
  CallToolRequestSchema,
} from "@modelcontextprotocol/sdk/types.js";

class FeishuMCPServer {
  constructor() {
    this.server = new Server(
      {
        name: "feishu-mcp-server",
        version: "1.0.0",
      },
      {
        capabilities: {
          resources: {},
          tools: {},
        },
      }
    );

    this.setupHandlers();
  }

  setupHandlers() {
    // 列出可用资源（飞书文档）
    this.server.setRequestHandler(
      ListResourcesRequestSchema,
      async () => ({
        resources: [
          {
            uri: "feishu://documents",
            name: "飞书文档列表",
            mimeType: "application/json",
          },
          {
            uri: "feishu://projects",
            name: "项目池",
            mimeType: "application/json",
          },
        ],
      })
    );

    // 读取资源内容
    this.server.setRequestHandler(
      ReadResourceRequestSchema,
      async (request) => {
        const uri = request.params.uri;

        if (uri === "feishu://documents") {
          // 获取飞书文档列表
          const docs = await this.fetchFeishuDocuments();
          return {
            contents: [
              {
                uri,
                mimeType: "application/json",
                text: JSON.stringify(docs, null, 2),
              },
            ],
          };
        }

        throw new Error(`Unknown resource: ${uri}`);
      }
    );

    // 列出可用工具
    this.server.setRequestHandler(
      ListToolsRequestSchema,
      async () => ({
        tools: [
          {
            name: "send_to_gpt",
            description: "将飞书文档发送到 GPT 进行处理",
            inputSchema: {
              type: "object",
              properties: {
                doc_id: {
                  type: "string",
                  description: "飞书文档 ID",
                },
                project_name: {
                  type: "string",
                  description: "项目名称",
                },
              },
              required: ["doc_id", "project_name"],
            },
          },
          {
            name: "export_to_obsidian",
            description: "导出处理结果到 Obsidian",
            inputSchema: {
              type: "object",
              properties: {
                content: {
                  type: "string",
                  description: "要导出的内容",
                },
                filename: {
                  type: "string",
                  description: "文件名",
                },
                tags: {
                  type: "array",
                  items: { type: "string" },
                  description: "标签列表",
                },
              },
              required: ["content", "filename"],
            },
          },
          {
            name: "search_projects",
            description: "搜索项目池",
            inputSchema: {
              type: "object",
              properties: {
                query: {
                  type: "string",
                  description: "搜索关键词",
                },
                tags: {
                  type: "array",
                  items: { type: "string" },
                  description: "标签过滤",
                },
              },
              required: ["query"],
            },
          },
        ],
      })
    );

    // 执行工具调用
    this.server.setRequestHandler(
      CallToolRequestSchema,
      async (request) => {
        const { name, arguments: args } = request.params;

        switch (name) {
          case "send_to_gpt":
            return await this.sendToGPT(args);
          case "export_to_obsidian":
            return await this.exportToObsidian(args);
          case "search_projects":
            return await this.searchProjects(args);
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      }
    );
  }

  async fetchFeishuDocuments() {
    // 实现飞书 API 调用
    // 返回文档列表
    return [];
  }

  async sendToGPT(args) {
    // 实现发送到 GPT 的逻辑
    return {
      content: [
        {
          type: "text",
          text: `已将文档 ${args.doc_id} 发送到项目 ${args.project_name}`,
        },
      ],
    };
  }

  async exportToObsidian(args) {
    // 实现导出到 Obsidian 的逻辑
    const fs = require('fs').promises;
    const path = require('path');

    const obsidianPath = process.env.OBSIDIAN_VAULT_PATH;
    const filePath = path.join(obsidianPath, '00-Inbox', args.filename);

    let content = args.content;
    if (args.tags && args.tags.length > 0) {
      const frontmatter = `---
tags: [${args.tags.join(', ')}]
created: ${new Date().toISOString()}
---

`;
      content = frontmatter + content;
    }

    await fs.writeFile(filePath, content, 'utf-8');

    return {
      content: [
        {
          type: "text",
          text: `已导出到 Obsidian: ${filePath}`,
        },
      ],
    };
  }

  async searchProjects(args) {
    // 实现项目搜索逻辑
    return {
      content: [
        {
          type: "text",
          text: `搜索结果: ${args.query}`,
        },
      ],
    };
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error("Feishu MCP Server running on stdio");
  }
}

const server = new FeishuMCPServer();
server.run().catch(console.error);
```

### 配置 Claude Desktop 使用 MCP Server

编辑 `claude_desktop_config.json`：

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
    "feishu-integration": {
      "command": "node",
      "args": ["/path/to/feishu-mcp-server.js"],
      "env": {
        "FEISHU_APP_ID": "your-app-id",
        "FEISHU_APP_SECRET": "your-app-secret",
        "OBSIDIAN_VAULT_PATH": "/Users/yourname/Documents/ObsidianVault"
      }
    }
  }
}
```

## 🚀 使用示例

### 示例 1: 自动处理飞书文档

在 Claude Code 中：

```
用户: 请将飞书文档 doc_12345 发送到项目 "AI助手开发"，并生成摘要后导出到 Obsidian

Claude:
1. 使用 MCP 工具 send_to_gpt 处理文档
2. 生成摘要和标签
3. 使用 export_to_obsidian 导出
4. 在 Obsidian 中创建笔记，包含双向链接
```

### 示例 2: 跨平台搜索

```
用户: 搜索所有与"API设计"相关的项目和文档

Claude:
1. 使用 search_projects 工具搜索项目池
2. 使用 Obsidian MCP 搜索 Vault 中的笔记
3. 汇总结果并建立关联
```

### 示例 3: 自动化工作流

```
用户: 每天早上生成项目进度报告

Claude:
1. 从飞书获取昨日更新的文档
2. 从 Obsidian 读取相关项目笔记
3. 生成进度摘要
4. 导出到 Obsidian Daily Note
5. 可选：发送到飞书群组
```

## 📊 架构图

```
┌─────────────────┐
│   飞书文档      │
└────────┬────────┘
         │
         ↓
┌─────────────────┐      ┌──────────────┐
│  Feishu MCP     │←────→│   Claude     │
│   Server        │      │   Desktop    │
└─────────────────┘      └──────┬───────┘
         │                      │
         ↓                      ↓
┌─────────────────┐      ┌──────────────┐
│ GPT 项目池      │      │  Filesystem  │
│                 │      │  MCP Server  │
└─────────────────┘      └──────┬───────┘
                                │
                                ↓
                         ┌──────────────┐
                         │   Obsidian   │
                         │    Vault     │
                         └──────────────┘
```

## 💡 高级技巧

### 1. 自动标签建议

利用 MCP 和 Claude 的能力：

```javascript
async function suggestTags(content) {
  // Claude 通过 MCP 分析内容
  // 返回建议的标签列表
}
```

### 2. 智能项目关联

```javascript
async function findRelatedProjects(docId) {
  // 基于文档内容查找相关项目
  // 在 Obsidian 中建立双向链接
}
```

### 3. 定期同步

创建定时任务，利用 MCP 保持数据同步：

```bash
# crontab
0 * * * * node /path/to/sync-script.js
```

## 🔗 相关资源

- [MCP 官方文档](https://modelcontextprotocol.io/)
- [MCP Servers GitHub](https://github.com/modelcontextprotocol/servers)
- [Claude Desktop MCP 配置指南](https://docs.anthropic.com/claude/docs/mcp)

## ⚠️ 注意事项

1. **安全性**：MCP Server 可以访问本地文件系统，请确保权限配置正确
2. **性能**：大量文档处理时注意批处理和限流
3. **版本控制**：建议使用 Git 管理 Obsidian Vault
4. **API 限制**：注意飞书 API 的调用频率限制
