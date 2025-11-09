# Obsidian AI 工作流 + 飞书集成

> 用 Claude Code + Kimi K2 Thinking 打造高效的 AI 驱动写作和知识管理工作流

## ✨ 功能特性

### 📝 智能写作工作流
- **选题调研**：自动搜索最新资讯、行业分析，生成调研报告
- **爆款标题生成**：基于你的历史风格，AI 生成吸引人的标题
- **智能配图**：自动搜索无版权图片或生成 AI 配图
- **文章生成**：一句话生成完整文章，包含调研、写作、配图全流程
- **信息图制作**：自动生成美观的数据可视化信息图

### 📊 飞书数据同步
- **多维表格**：自动将数据整理到飞书多维表格
- **文档同步**：支持同步到飞书文档
- **竞品分析**：自动创建对比分析表格

### 🔍 知识管理
- **金句提取**：从你的 Obsidian 笔记和读书笔记中查找相关金句
- **智能搜索**：在知识库中快速找到需要的信息
- **自动归档**：智能分类和标签管理

## 🚀 快速开始

### 方式一：自动配置（推荐）

```bash
# 克隆项目
git clone <your-repo-url>
cd gpt-feishu-deploy

# 运行自动配置脚本
bash scripts/setup.sh

# 测试配置
bash scripts/test-config.sh

# 启动 Claude Code
claude
```

### 方式二：手动配置

查看详细教程：[QUICK_START.md](./QUICK_START.md)

## 📖 文档

- **[快速开始](./QUICK_START.md)** - 5 分钟上手指南
- **[完整教程](./OBSIDIAN_WORKFLOW_SETUP.md)** - 详细配置步骤
- **[提示词模板](./prompts/)** - 各种场景的提示词

## 💡 使用示例

### 示例 1：快速生成文章

```
请你按照"文章生成提示词.md"要求，生成一篇主题为"AI 提升工作效率"的文章
```

### 示例 2：选题调研

```
我打算写一篇关于「Kimi K2 Thinking」的文章，请帮我调研最新信息并生成报告
```

### 示例 3：数据同步飞书

```
请阅读调研报告，提取核心数据，创建飞书多维表格
```

## 📁 项目结构

```
gpt-feishu-deploy/
├── README.md                          # 项目说明
├── QUICK_START.md                     # 快速开始指南
├── OBSIDIAN_WORKFLOW_SETUP.md         # 完整配置教程
├── .mcp.json.template                 # MCP 配置模板
├── prompts/                           # 提示词模板目录
│   ├── 文章生成提示词.md
│   ├── 选题调研提示词.md
│   ├── 爆款标题生成提示词.md
│   ├── 文章信息图生成提示词.md
│   └── 上传oss提示词.md
└── scripts/                           # 脚本目录
    ├── setup.sh                       # 自动配置脚本
    └── test-config.sh                 # 配置测试脚本
```

## 🎯 工作流说明

### 完整文章创作流程

1. **选题调研** → 搜索最新信息，生成调研报告
2. **数据整理** → 同步到飞书多维表格（可选）
3. **标题生成** → 基于风格生成多个候选标题
4. **正文撰写** → 结合调研结果撰写文章
5. **配图搜索** → 自动搜索/生成合适配图
6. **信息图制作** → 生成数据可视化图表（可选）
7. **图片上传** → 上传到 OSS（可选）
8. **发布预览** → 保存为 Markdown 文件

## ⚙️ 技术栈

- **Claude Code** - AI 编程助手
- **Kimi K2 Thinking** - 强大的推理和思考能力
- **飞书 MCP** - 飞书数据同步
- **Obsidian** - 知识管理和笔记
- **Playwright** - 网页截图（可选）
- **Unsplash/MiniMax** - 图片搜索和生成（可选）

## 💰 费用说明

- **Kimi K2 Thinking**：约 ¥1-3/1M tokens
- **完整文章工作流**：约 ¥0.15-0.50 每篇
- **飞书 MCP**：免费
- **其他 MCP 服务**：部分需要 API Key

建议首次充值 10-20 元即可体验较长时间。

## 🔧 配置要求

- **Node.js** >= 18
- **npm** >= 9
- **Obsidian**（可选，用于知识管理）
- **Kimi API Key**（必需）
- **飞书应用**（可选，用于数据同步）

## 📝 常见问题

**Q: 如何获取 Kimi API Key？**
A: 访问 https://platform.moonshot.cn/console/api-keys 申请

**Q: 飞书 MCP 如何配置？**
A: 查看 [OBSIDIAN_WORKFLOW_SETUP.md](./OBSIDIAN_WORKFLOW_SETUP.md#第三步配置飞书-mcp)

**Q: 可以不用 Obsidian 吗？**
A: 可以，Claude Code 可以在任何目录使用，Obsidian 只是提供更好的笔记管理体验

**Q: 费用大概多少？**
A: 生成一篇 1500 字文章（含调研、配图）大约 ¥0.15-0.50

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 License

MIT License

## 🙏 致谢

- 感谢 [Anthropic](https://www.anthropic.com/) 提供 Claude Code
- 感谢 [Moonshot AI](https://www.moonshot.cn/) 提供 Kimi K2 Thinking
- 感谢 [飞书开放平台](https://open.feishu.cn/) 提供 API 支持
- 灵感来源于苍何的文章《用 Claude Code + Kimi新模型跑通了 Obsidian 工作流，效率起飞！》

---

**如有问题，欢迎在 Issues 中讨论！**
