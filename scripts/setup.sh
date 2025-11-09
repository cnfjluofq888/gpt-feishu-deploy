#!/bin/bash

# Obsidian AI 工作流自动配置脚本
# 使用方法：bash setup.sh

set -e  # 遇到错误立即退出

echo "=================================="
echo "  Obsidian AI 工作流 - 自动配置"
echo "=================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查 Node.js
echo "📦 检查 Node.js..."
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js 未安装${NC}"
    echo "请先安装 Node.js: https://nodejs.org/"
    exit 1
else
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✅ Node.js 已安装: $NODE_VERSION${NC}"
fi

# 检查 npm
echo "📦 检查 npm..."
if ! command -v npm &> /dev/null; then
    echo -e "${RED}❌ npm 未安装${NC}"
    exit 1
else
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✅ npm 已安装: $NPM_VERSION${NC}"
fi

echo ""

# 安装 Claude Code
echo "🔧 安装 Claude Code..."
if command -v claude &> /dev/null; then
    CLAUDE_VERSION=$(claude --version 2>/dev/null || echo "unknown")
    echo -e "${YELLOW}⚠️  Claude Code 已安装: $CLAUDE_VERSION${NC}"
    read -p "是否重新安装？(y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        npm install -g @anthropic-ai/claude-code
        echo -e "${GREEN}✅ Claude Code 安装完成${NC}"
    else
        echo "跳过安装"
    fi
else
    npm install -g @anthropic-ai/claude-code
    echo -e "${GREEN}✅ Claude Code 安装完成${NC}"
fi

echo ""

# 配置 Kimi API Key
echo "🔑 配置 Kimi K2 Thinking..."
echo ""
echo "请访问以下网址获取 API Key："
echo "https://platform.moonshot.cn/console/api-keys"
echo ""
read -p "请输入你的 Kimi API Key (sk-...): " KIMI_API_KEY

if [ -z "$KIMI_API_KEY" ]; then
    echo -e "${RED}❌ API Key 不能为空${NC}"
    exit 1
fi

# 检测 shell 类型
if [ -n "$ZSH_VERSION" ]; then
    SHELL_RC="$HOME/.zshrc"
elif [ -n "$BASH_VERSION" ]; then
    SHELL_RC="$HOME/.bashrc"
else
    SHELL_RC="$HOME/.profile"
fi

echo ""
echo "📝 将配置写入 $SHELL_RC..."

# 备份原配置文件
cp "$SHELL_RC" "${SHELL_RC}.backup.$(date +%Y%m%d_%H%M%S)"

# 移除旧配置（如果存在）
sed -i.bak '/# Kimi K2 Thinking Configuration/,/# End Kimi Configuration/d' "$SHELL_RC"

# 添加新配置
cat >> "$SHELL_RC" << EOF

# Kimi K2 Thinking Configuration
export ANTHROPIC_BASE_URL="https://api.moonshot.cn/anthropic/"
export ANTHROPIC_API_KEY="$KIMI_API_KEY"
export ANTHROPIC_MODEL="kimi-k2-thinking-turbo"
export ANTHROPIC_SMALL_FAST_MODEL="kimi-k2-thinking-turbo"
# End Kimi Configuration
EOF

echo -e "${GREEN}✅ 配置已写入 $SHELL_RC${NC}"

# 加载配置
source "$SHELL_RC"

echo ""

# 测试配置
echo "🧪 测试配置..."
if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo -e "${RED}❌ 环境变量配置失败${NC}"
    echo "请手动执行: source $SHELL_RC"
else
    echo -e "${GREEN}✅ 环境变量配置成功${NC}"
fi

echo ""

# 询问是否配置飞书 MCP
read -p "是否配置飞书 MCP？(y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "📱 配置飞书 MCP..."
    echo ""
    echo "请先完成以下步骤："
    echo "1. 访问 https://open.feishu.cn/app"
    echo "2. 创建自建应用"
    echo "3. 获取 App ID 和 App Secret"
    echo "4. 配置权限（见文档）"
    echo ""
    read -p "请输入飞书 App ID: " FEISHU_APP_ID
    read -p "请输入飞书 App Secret: " FEISHU_APP_SECRET

    if [ -n "$FEISHU_APP_ID" ] && [ -n "$FEISHU_APP_SECRET" ]; then
        echo ""
        echo "🔐 执行授权..."
        npx -y @larksuiteoapi/lark-mcp login -a "$FEISHU_APP_ID" -s "$FEISHU_APP_SECRET"

        # 创建 .mcp.json
        read -p "请输入 Obsidian 仓库路径（绝对路径）: " OBSIDIAN_PATH
        if [ -n "$OBSIDIAN_PATH" ] && [ -d "$OBSIDIAN_PATH" ]; then
            cat > "$OBSIDIAN_PATH/.mcp.json" << EOF
{
  "mcpServers": {
    "lark-mcp": {
      "command": "npx",
      "args": [
        "-y",
        "@larksuiteoapi/lark-mcp",
        "mcp",
        "-a",
        "$FEISHU_APP_ID",
        "-s",
        "$FEISHU_APP_SECRET",
        "--oauth"
      ]
    }
  }
}
EOF
            echo -e "${GREEN}✅ .mcp.json 已创建: $OBSIDIAN_PATH/.mcp.json${NC}"
        else
            echo -e "${YELLOW}⚠️  路径无效，请手动创建 .mcp.json${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  跳过飞书 MCP 配置${NC}"
    fi
fi

echo ""
echo "=================================="
echo "  🎉 配置完成！"
echo "=================================="
echo ""
echo "下一步："
echo "1. 重新打开终端，或执行: source $SHELL_RC"
echo "2. 启动 Claude Code: claude"
echo "3. 查看快速开始指南: cat QUICK_START.md"
echo ""
echo "测试命令："
echo "  claude"
echo "  然后输入: 你好，请介绍一下你自己"
echo ""
echo "💡 提示："
echo "  - 详细教程: OBSIDIAN_WORKFLOW_SETUP.md"
echo "  - 提示词模板: prompts/"
echo "  - 配置备份: ${SHELL_RC}.backup.*"
echo ""
