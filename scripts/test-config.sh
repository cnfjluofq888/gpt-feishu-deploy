#!/bin/bash

# Obsidian AI 工作流配置测试脚本
# 使用方法：bash test-config.sh

echo "=================================="
echo "  配置测试工具"
echo "=================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

PASS_COUNT=0
FAIL_COUNT=0

# 测试函数
test_pass() {
    echo -e "${GREEN}✅ PASS${NC}: $1"
    ((PASS_COUNT++))
}

test_fail() {
    echo -e "${RED}❌ FAIL${NC}: $1"
    echo -e "   ${YELLOW}$2${NC}"
    ((FAIL_COUNT++))
}

test_warn() {
    echo -e "${YELLOW}⚠️  WARN${NC}: $1"
    echo -e "   $2"
}

test_info() {
    echo -e "${BLUE}ℹ️  INFO${NC}: $1"
}

echo "开始测试..."
echo ""

# 测试 1: Node.js
echo "【测试 1】检查 Node.js..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    test_pass "Node.js 已安装 ($NODE_VERSION)"
else
    test_fail "Node.js 未安装" "请访问 https://nodejs.org/ 下载安装"
fi
echo ""

# 测试 2: npm
echo "【测试 2】检查 npm..."
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    test_pass "npm 已安装 ($NPM_VERSION)"
else
    test_fail "npm 未安装" "npm 通常随 Node.js 一起安装"
fi
echo ""

# 测试 3: Claude Code
echo "【测试 3】检查 Claude Code..."
if command -v claude &> /dev/null; then
    CLAUDE_VERSION=$(claude --version 2>&1 || echo "unknown")
    test_pass "Claude Code 已安装 ($CLAUDE_VERSION)"
else
    test_fail "Claude Code 未安装" "执行: npm install -g @anthropic-ai/claude-code"
fi
echo ""

# 测试 4: 环境变量
echo "【测试 4】检查环境变量..."

if [ -n "$ANTHROPIC_BASE_URL" ]; then
    test_pass "ANTHROPIC_BASE_URL 已配置 ($ANTHROPIC_BASE_URL)"
else
    test_fail "ANTHROPIC_BASE_URL 未配置" "应设置为: https://api.moonshot.cn/anthropic/"
fi

if [ -n "$ANTHROPIC_API_KEY" ]; then
    # 隐藏大部分 API Key
    MASKED_KEY="${ANTHROPIC_API_KEY:0:6}...${ANTHROPIC_API_KEY: -4}"
    test_pass "ANTHROPIC_API_KEY 已配置 ($MASKED_KEY)"
else
    test_fail "ANTHROPIC_API_KEY 未配置" "请在 https://platform.moonshot.cn/console/api-keys 获取"
fi

if [ -n "$ANTHROPIC_MODEL" ]; then
    test_pass "ANTHROPIC_MODEL 已配置 ($ANTHROPIC_MODEL)"
else
    test_fail "ANTHROPIC_MODEL 未配置" "应设置为: kimi-k2-thinking-turbo"
fi

if [ -n "$ANTHROPIC_SMALL_FAST_MODEL" ]; then
    test_pass "ANTHROPIC_SMALL_FAST_MODEL 已配置 ($ANTHROPIC_SMALL_FAST_MODEL)"
else
    test_warn "ANTHROPIC_SMALL_FAST_MODEL 未配置" "建议设置为: kimi-k2-thinking-turbo"
fi
echo ""

# 测试 5: Obsidian 相关
echo "【测试 5】检查 Obsidian 配置..."

# 尝试找到常见的 Obsidian 路径
OBSIDIAN_PATHS=(
    "$HOME/Documents/Obsidian"
    "$HOME/Obsidian"
    "$HOME/Documents/obsidian"
    "$HOME/obsidian"
)

FOUND_OBSIDIAN=false
for path in "${OBSIDIAN_PATHS[@]}"; do
    if [ -d "$path" ]; then
        test_info "发现 Obsidian 仓库: $path"
        FOUND_OBSIDIAN=true

        # 检查 .mcp.json
        if [ -f "$path/.mcp.json" ]; then
            test_pass "找到 MCP 配置文件: $path/.mcp.json"
        else
            test_warn "未找到 MCP 配置文件" "需要在 Obsidian 仓库创建 .mcp.json"
        fi

        # 检查提示词目录
        if [ -d "$path/prompts" ] || [ -d "$path/提示词模板" ]; then
            test_pass "找到提示词目录"
        else
            test_info "未找到提示词目录，可以从模板复制"
        fi

        break
    fi
done

if [ "$FOUND_OBSIDIAN" = false ]; then
    test_warn "未自动找到 Obsidian 仓库" "请确保你已安装 Obsidian 并创建了仓库"
fi
echo ""

# 测试 6: 飞书 MCP
echo "【测试 6】检查飞书 MCP..."

# 检查是否已安装飞书 MCP
if npm list -g @larksuiteoapi/lark-mcp &> /dev/null; then
    test_pass "飞书 MCP 已安装"
else
    test_info "飞书 MCP 未全局安装（使用 npx 运行也可以）"
fi

# 检查飞书 token（如果存在）
LARK_TOKEN_PATH="$HOME/.lark-mcp/token.json"
if [ -f "$LARK_TOKEN_PATH" ]; then
    test_pass "找到飞书 MCP 授权文件"
else
    test_info "未找到飞书 MCP 授权文件（如需使用请先授权）"
fi
echo ""

# 测试 7: 其他 MCP 服务
echo "【测试 7】检查其他 MCP 服务..."

# Brave Search
if [ -n "$BRAVE_API_KEY" ]; then
    test_pass "Brave Search API Key 已配置"
else
    test_info "Brave Search 未配置（可选）"
fi

# Unsplash
if [ -n "$UNSPLASH_ACCESS_KEY" ]; then
    test_pass "Unsplash API Key 已配置"
else
    test_info "Unsplash 未配置（可选）"
fi

# Playwright
if command -v playwright &> /dev/null; then
    test_pass "Playwright 已安装"
else
    test_info "Playwright 未安装（用于截图功能，可选）"
fi
echo ""

# 测试总结
echo "=================================="
echo "  测试总结"
echo "=================================="
echo ""
echo -e "通过: ${GREEN}$PASS_COUNT${NC}"
echo -e "失败: ${RED}$FAIL_COUNT${NC}"
echo ""

if [ $FAIL_COUNT -eq 0 ]; then
    echo -e "${GREEN}🎉 所有关键测试通过！你可以开始使用了。${NC}"
    echo ""
    echo "下一步："
    echo "1. 启动 Claude Code: claude"
    echo "2. 测试命令: 你好，请介绍一下你自己"
    echo "3. 查看快速开始: cat QUICK_START.md"
else
    echo -e "${YELLOW}⚠️  有 $FAIL_COUNT 个测试失败，请先解决这些问题。${NC}"
    echo ""
    echo "获取帮助："
    echo "1. 查看完整教程: cat OBSIDIAN_WORKFLOW_SETUP.md"
    echo "2. 运行自动配置: bash scripts/setup.sh"
fi
echo ""

# 创建配置报告
REPORT_FILE="config-report-$(date +%Y%m%d_%H%M%S).txt"
{
    echo "配置测试报告"
    echo "生成时间: $(date)"
    echo ""
    echo "通过: $PASS_COUNT"
    echo "失败: $FAIL_COUNT"
    echo ""
    echo "环境信息:"
    echo "- Node.js: $(node --version 2>&1 || echo 'not installed')"
    echo "- npm: $(npm --version 2>&1 || echo 'not installed')"
    echo "- Claude Code: $(claude --version 2>&1 || echo 'not installed')"
    echo "- Shell: $SHELL"
    echo "- OS: $(uname -s)"
    echo ""
    echo "环境变量:"
    echo "- ANTHROPIC_BASE_URL: ${ANTHROPIC_BASE_URL:-not set}"
    echo "- ANTHROPIC_API_KEY: ${ANTHROPIC_API_KEY:+configured}"
    echo "- ANTHROPIC_MODEL: ${ANTHROPIC_MODEL:-not set}"
} > "$REPORT_FILE"

echo "📄 配置报告已保存: $REPORT_FILE"
echo ""
