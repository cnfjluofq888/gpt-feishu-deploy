# Obsidian 工作流集成指南

## 📋 概述

本文档介绍如何将 gpt-feishu-deploy 项目与 Obsidian 进行高效协同。

## 🎯 核心工作流

### 1. 数据流向
```
飞书文档 → GPT 处理 → 自动摘要+标签 → Obsidian 归档 → 知识图谱构建
```

### 2. Obsidian Vault 推荐结构

```
your-vault/
├── 00-Inbox/              # 待处理的飞书文档
├── 01-Projects/           # 项目文件夹
│   ├── ProjectA/
│   ├── ProjectB/
│   └── ...
├── 02-Daily/              # 每日笔记
├── 03-Archive/            # 已完成项目归档
├── 04-Templates/          # 模板文件
│   ├── project-template.md
│   └── daily-template.md
└── 05-Meta/              # 元数据和索引
    ├── tags-index.md
    └── projects-index.md
```

## 🔧 实施步骤

### Step 1: 配置导出脚本

在项目中添加 Markdown 导出功能：

```javascript
// 示例：导出 GPT 处理结果到 Obsidian
function exportToObsidian(docData) {
  const obsidianPath = process.env.OBSIDIAN_VAULT_PATH;
  const projectFolder = `${obsidianPath}/01-Projects/${docData.projectName}`;

  const markdown = `---
title: ${docData.title}
tags: [${docData.tags.join(', ')}]
created: ${new Date().toISOString()}
source: ${docData.feishuUrl}
---

# ${docData.title}

## 摘要
${docData.summary}

## 标签
${docData.tags.map(tag => `#${tag}`).join(' ')}

## 原始内容
${docData.content}
`;

  fs.writeFileSync(`${projectFolder}/${docData.title}.md`, markdown);
}
```

### Step 2: 使用 Obsidian 插件

推荐安装的插件：

1. **Dataview** - 动态查询和聚合项目数据
   ```dataview
   TABLE tags, summary
   FROM "01-Projects"
   WHERE contains(tags, "urgent")
   SORT created DESC
   ```

2. **Templater** - 自动化模板生成
3. **Periodic Notes** - 每日工作日志
4. **QuickAdd** - 快速添加来自飞书的内容
5. **Graph Analysis** - 可视化项目关系

### Step 3: 建立标签系统

映射 GPT 项目池标签到 Obsidian：

| GPT 标签 | Obsidian 标签 | 用途 |
|---------|--------------|-----|
| urgent | #urgent | 紧急任务 |
| feature | #feature | 功能开发 |
| bug | #bug | 问题修复 |
| docs | #documentation | 文档 |

### Step 4: 双向链接

利用 Obsidian 的双向链接功能：

```markdown
这个功能需求来自 [[ProjectA/需求文档]]
相关技术方案见 [[技术架构/API设计]]
```

## 🚀 高级技巧

### 1. Obsidian URI 集成

在飞书文档中添加链接，直接跳转到 Obsidian：

```
obsidian://open?vault=MyVault&file=01-Projects/ProjectA/doc.md
```

### 2. 使用 Dataview 创建项目仪表板

创建 `projects-dashboard.md`：

```markdown
# 项目仪表板

## 🔥 进行中的项目
\`\`\`dataview
TABLE tags, summary as "摘要"
FROM "01-Projects"
WHERE !contains(file.folder, "Archive")
SORT created DESC
LIMIT 10
\`\`\`

## 📊 按标签统计
\`\`\`dataview
TABLE length(rows) as "数量"
FROM "01-Projects"
FLATTEN tags
GROUP BY tags
SORT length(rows) DESC
\`\`\`
```

### 3. 自动化工作流（使用 Obsidian Advanced URI）

通过 API 调用自动创建笔记：

```bash
curl "obsidian://advanced-uri?vault=MyVault&filepath=00-Inbox/new-doc.md&data=content"
```

## 💡 最佳实践

1. **定期同步**：设置定时任务，每小时同步飞书文档到 Obsidian
2. **统一命名规范**：使用 YYYY-MM-DD 格式的日期前缀
3. **标签规范化**：维护一个标签词典，避免重复标签
4. **定期归档**：将完成的项目移动到 Archive 文件夹
5. **备份策略**：使用 Git 管理 Obsidian Vault

## 🔗 相关资源

- [Obsidian 官方文档](https://help.obsidian.md/)
- [Dataview 插件文档](https://blacksmithgu.github.io/obsidian-dataview/)
- [Templater 使用指南](https://silentvoid13.github.io/Templater/)
