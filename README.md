# gpt-feishu-deploy

支持飞书文档一键发送至 GPT 项目池 | 支持 ChatGPT 项目上下文式对话回答 | 自动摘要 + 标签 + 多项目管理

## ✨ 核心功能

- 📄 **飞书集成**：一键发送飞书文档到 GPT 项目池
- 🤖 **智能处理**：自动生成摘要和标签
- 💬 **上下文对话**：基于项目上下文的智能问答
- 📊 **多项目管理**：支持多个项目同时管理
- 🔗 **Obsidian 集成**：知识管理和双向链接
- 🌐 **MCP 支持**：通过 Model Context Protocol 实现标准化集成

## 🚀 快速开始

### 基础安装

```bash
git clone https://github.com/yourusername/gpt-feishu-deploy.git
cd gpt-feishu-deploy
npm install
```

### 配置环境变量

```bash
cp config/.env.example .env
# 编辑 .env 文件，填入你的配置
```

### 配置 MCP（可选）

如果你想使用 Obsidian 集成和 MCP 功能：

```bash
cp config/mcp-config.example.json config/mcp-config.json
# 编辑 mcp-config.json，配置你的路径
```

## 📚 文档

- [Obsidian 工作流集成指南](docs/obsidian-workflow.md)
- [MCP 集成指南](docs/mcp-integration.md)
- [完整集成指南](docs/complete-integration-guide.md)

## 🎯 核心工作流

```
飞书文档 → GPT 处理 → 自动摘要+标签 → Obsidian 归档 → 知识图谱
```

## 🔧 高级功能

### Obsidian 集成

将处理后的文档自动导出到 Obsidian，构建你的个人知识库：

- 自动标签和双向链接
- Dataview 动态查询
- 知识图谱可视化
- 项目仪表板

详见：[Obsidian 工作流集成指南](docs/obsidian-workflow.md)

### MCP 集成

通过 Model Context Protocol 实现标准化的工具集成：

- 文件系统访问
- 飞书 API 封装
- Claude 自动化工作流
- 自定义 MCP Server

详见：[MCP 集成指南](docs/mcp-integration.md)

## 📖 使用示例

### 基础使用

```javascript
// 发送飞书文档到 GPT 项目池
await sendToGPT({
  docId: 'feishu-doc-id',
  projectName: '项目名称'
});
```

### 与 Obsidian 协同

```javascript
// 自动导出到 Obsidian
await exportToObsidian({
  content: '文档内容',
  filename: '文档标题.md',
  tags: ['tag1', 'tag2']
});
```

### 使用 Claude + MCP 自动化

```
你: 帮我同步昨天的飞书文档到 Obsidian

Claude: 好的，我开始处理...
[已同步 5 个文档]
[已生成摘要和标签]
[已导出到 Obsidian Inbox]
```

## 🛠️ 技术栈

- **后端**：Node.js
- **AI**：GPT-4 / Claude
- **协议**：MCP (Model Context Protocol)
- **知识管理**：Obsidian
- **协作平台**：飞书

## 📋 TODO

- [ ] 支持批量导入历史文档
- [ ] 添加 Web UI 界面
- [ ] 支持更多知识管理工具
- [ ] 完善 Webhook 集成
- [ ] 添加单元测试

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 License

MIT License

## 🔗 相关链接

- [飞书开放平台](https://open.feishu.cn/)
- [Obsidian 官网](https://obsidian.md/)
- [MCP 协议文档](https://modelcontextprotocol.io/)
- [Claude API](https://docs.anthropic.com/)
