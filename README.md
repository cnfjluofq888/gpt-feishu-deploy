# GPT-飞书部署 🚀

支持飞书文档一键发送至 GPT 项目池 | 支持 ChatGPT 项目上下文式对话回答 | 自动摘要 + 标签 + 多项目管理

## 功能特性

- 📄 **飞书文档集成** - 一键将飞书文档导入 GPT 项目池
- 💬 **智能对话** - 基于项目上下文的智能问答
- 📝 **自动摘要** - AI 自动生成文档摘要和关键信息
- 🏷️ **智能标签** - 自动分类和标注文档
- 🗂️ **多项目管理** - 统一管理多个项目的文档和对话

## 快速开始

### 安装

```bash
npm install
```

### 配置

创建 `.env` 文件：

```env
FEISHU_APP_ID=your_app_id
FEISHU_APP_SECRET=your_app_secret
OPENAI_API_KEY=your_openai_api_key
```

### 运行

```bash
npm start
```

## 使用文档

详细使用说明请查看 [使用指南](./USAGE.md)

## 主要功能

1. **文档管理** - 通过 @机器人 或命令添加飞书文档
2. **智能问答** - 在特定项目上下文中提问
3. **自动分析** - 自动生成摘要、标签和关键信息
4. **跨项目检索** - 在所有项目中搜索相关内容

## 技术栈

- Node.js / TypeScript
- 飞书开放平台 API
- OpenAI GPT API
- Express / Koa（Web 框架）

## 贡献

欢迎提交 Issue 和 Pull Request！

## 许可证

MIT License
