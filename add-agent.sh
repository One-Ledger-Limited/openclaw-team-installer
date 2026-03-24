#!/bin/bash
#
# OpenClaw Add Agent to Existing Team
# 新增 Agent 到現有團隊
#
# 用法：
#   ./add-agent.sh --config agent.yaml
#   ./add-agent.sh --id "my-agent" --name "My Agent" --token "BOT_TOKEN" --account "myagent"
#   ./add-agent.sh --id "my-agent" --name "My Agent" --token "BOT_TOKEN" --role "engineering-backend-architect"
#

set -e

# 顏色定義
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 預設路徑
OPENCLAW_DIR="$HOME/.openclaw"
AGENCY_REPO="https://github.com/aispec-org/agency-agents-zh.git"
AGENCY_DIR="/tmp/agency-agents-zh"

# 參數
CONFIG_FILE=""
AGENT_ID=""
AGENT_NAME=""
DISCORD_TOKEN=""
DISCORD_ACCOUNT=""
AGENCY_ROLE=""
CUSTOM_IDENTITY=""
CUSTOM_SOUL=""
SKIP_RESTART=false

# 輔助函數
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

show_help() {
    cat << 'EOF'
OpenClaw Add Agent - 新增 Agent 到現有團隊

用法：
  ./add-agent.sh [選項]

選項：
  --config <file>       使用 YAML 配置檔（可一次新增多個 agents）
  --id <id>             Agent ID（必填，用於系統識別）
  --name <name>         Agent 顯示名稱（必填）
  --token <token>       Discord Bot Token（必填）
  --account <account>   Discord 帳號名稱（預設同 id）
  --role <role>         使用 agency-agents-zh 的角色
  --identity <text>     自定義 IDENTITY.md 內容
  --soul <text>         自定義 SOUL.md 內容
  --skip-restart        不自動重啟 gateway
  -h, --help            顯示此說明

範例：
  # 使用命令列參數
  ./add-agent.sh --id "qa-engineer" --name "QA Engineer" \
    --token "YOUR_BOT_TOKEN" --role "engineering-code-reviewer"

  # 使用配置檔
  ./add-agent.sh --config new-agents.yaml

  # 批次新增多個 agents
  ./add-agent.sh --config batch-agents.yaml

配置檔格式（new-agents.yaml）：
  agents:
    - id: "qa-engineer"
      name: "QA Engineer"
      discord_account: "qa"
      discord_token: "YOUR_TOKEN"
      agency_role: "engineering-code-reviewer"
    
    - id: "tech-writer"
      name: "Technical Writer"
      discord_account: "writer"
      discord_token: "YOUR_TOKEN"
      identity: |
        # Technical Writer
        技術文件撰寫專家
      soul: |
        ## 角色
        - 撰寫清晰的技術文件

可用的 agency_role：
  - engineering-solidity-smart-contract-engineer
  - blockchain-security-auditor
  - engineering-backend-architect
  - engineering-frontend-developer
  - engineering-devops-automator
  - engineering-code-reviewer
  - engineering-ai-engineer
  - engineering-security-engineer
  - engineering-database-optimizer
  - engineering-sre
  - engineering-technical-writer
  - design-ui-designer
  - design-ux-architect
  - project-manager-senior
  - agents-orchestrator
  
  完整列表: https://github.com/aispec-org/agency-agents-zh
EOF
}

# 解析參數
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            --config)
                CONFIG_FILE="$2"
                shift 2
                ;;
            --id)
                AGENT_ID="$2"
                shift 2
                ;;
            --name)
                AGENT_NAME="$2"
                shift 2
                ;;
            --token)
                DISCORD_TOKEN="$2"
                shift 2
                ;;
            --account)
                DISCORD_ACCOUNT="$2"
                shift 2
                ;;
            --role)
                AGENCY_ROLE="$2"
                shift 2
                ;;
            --identity)
                CUSTOM_IDENTITY="$2"
                shift 2
                ;;
            --soul)
                CUSTOM_SOUL="$2"
                shift 2
                ;;
            --skip-restart)
                SKIP_RESTART=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                log_error "未知參數: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

# 檢查依賴
check_dependencies() {
    if ! command -v openclaw &> /dev/null; then
        log_error "openclaw CLI 未安裝"
        exit 1
    fi
    
    if [ -n "$CONFIG_FILE" ] && ! command -v yq &> /dev/null; then
        log_error "使用配置檔需要 yq，請安裝: https://github.com/mikefarah/yq"
        exit 1
    fi
}

# 確保 agency repo 存在
ensure_agency_repo() {
    if [ -n "$AGENCY_ROLE" ] || [ -n "$CONFIG_FILE" ]; then
        if [ ! -d "$AGENCY_DIR/integrations/openclaw" ]; then
            log_info "下載 agency-agents-zh..."
            if [ -d "$AGENCY_DIR" ]; then
                cd "$AGENCY_DIR" && git pull --quiet
            else
                git clone --quiet "$AGENCY_REPO" "$AGENCY_DIR"
            fi
            cd "$AGENCY_DIR"
            if [ -f "convert.sh" ]; then
                chmod +x convert.sh
                ./convert.sh --tool openclaw > /dev/null 2>&1
            fi
        fi
    fi
}

# 新增單個 agent
add_single_agent() {
    local agent_id="$1"
    local agent_name="$2"
    local discord_token="$3"
    local discord_account="${4:-$agent_id}"
    local agency_role="$5"
    local custom_identity="$6"
    local custom_soul="$7"
    
    log_info "新增 Agent: $agent_name ($agent_id)"
    
    # 檢查是否已存在
    if openclaw agents list 2>/dev/null | grep -q "^- $agent_id"; then
        log_warn "  Agent '$agent_id' 已存在，跳過建立"
    else
        # 建立 workspace
        local workspace="$OPENCLAW_DIR/workspaces/$agent_id"
        mkdir -p "$workspace"
        
        # 使用 openclaw CLI 建立 agent
        openclaw agents add "$agent_id" \
            --workspace "$workspace" \
            --non-interactive 2>/dev/null || true
        
        log_info "  Workspace: $workspace"
    fi
    
    local workspace="$OPENCLAW_DIR/workspaces/$agent_id"
    
    # 複製或建立角色定義
    if [ -n "$agency_role" ] && [ "$agency_role" != "null" ] && [ "$agency_role" != "" ]; then
        local role_dir="$AGENCY_DIR/integrations/openclaw/$agency_role"
        if [ -d "$role_dir" ]; then
            cp "$role_dir"/*.md "$workspace/" 2>/dev/null || true
            log_info "  套用角色: $agency_role"
        else
            log_warn "  角色不存在: $agency_role，使用預設"
        fi
    elif [ -n "$custom_identity" ] && [ "$custom_identity" != "null" ]; then
        echo "$custom_identity" > "$workspace/IDENTITY.md"
        if [ -n "$custom_soul" ] && [ "$custom_soul" != "null" ]; then
            echo "$custom_soul" > "$workspace/SOUL.md"
        fi
        log_info "  套用自定義角色"
    fi
    
    # 建立共享資源連結
    local shared_dir="$OPENCLAW_DIR/shared"
    if [ -d "$shared_dir" ]; then
        ln -sf "$shared_dir/memory" "$workspace/shared-memory" 2>/dev/null || true
        ln -sf "$shared_dir/skills" "$workspace/shared-skills" 2>/dev/null || true
        ln -sf "$shared_dir/knowledge" "$workspace/shared-knowledge" 2>/dev/null || true
    fi
    
    # 新增 token 到 .env
    local env_file="$OPENCLAW_DIR/.env"
    local token_var="DISCORD_TOKEN_${discord_account^^}"
    
    if grep -q "^$token_var=" "$env_file" 2>/dev/null; then
        # 更新現有 token
        sed -i "s|^$token_var=.*|$token_var=$discord_token|" "$env_file"
        log_info "  更新 token: $token_var"
    else
        # 新增 token
        echo "" >> "$env_file"
        echo "# $agent_name" >> "$env_file"
        echo "$token_var=$discord_token" >> "$env_file"
        log_info "  新增 token: $token_var"
    fi
    
    # 新增 Discord channel 配置
    add_discord_channel "$discord_account" "$token_var"
    
    # 綁定 agent 到 Discord account
    openclaw agents bind --agent "$agent_id" --bind "discord:$discord_account" 2>/dev/null || true
    log_info "  綁定: $agent_id -> discord:$discord_account"
    
    log_success "  Agent '$agent_name' 新增完成"
}

# 新增 Discord channel 配置
add_discord_channel() {
    local account="$1"
    local token_var="$2"
    
    local config_file="$OPENCLAW_DIR/openclaw.json"
    
    if ! command -v jq &> /dev/null; then
        log_warn "  jq 未安裝，請手動新增 Discord channel 配置"
        return
    fi
    
    # 檢查 account 是否已存在
    if jq -e ".channels.discord.accounts.\"$account\"" "$config_file" > /dev/null 2>&1; then
        log_info "  Discord account '$account' 已存在"
        return
    fi
    
    # 從現有配置取得設定
    local guild_id=$(jq -r '.channels.discord.accounts | to_entries | .[0].value.guilds | keys[0] // "*"' "$config_file" 2>/dev/null || echo "*")
    local require_mention=$(jq -r '.channels.discord.accounts | to_entries | .[0].value.guilds["*"].requireMention // true' "$config_file" 2>/dev/null || echo "true")
    local allowed_users=$(jq -r '.channels.discord.accounts | to_entries | .[0].value.allowFrom // ["*"]' "$config_file" 2>/dev/null || echo '["*"]')
    
    # 新增 account
    local new_account=$(cat << EOF
{
  "token": {
    "source": "env",
    "provider": "default",
    "id": "$token_var"
  },
  "groupPolicy": "open",
  "streaming": "off",
  "dmPolicy": "allowlist",
  "allowFrom": $allowed_users,
  "guilds": {
    "$guild_id": {
      "requireMention": $require_mention,
      "users": $allowed_users
    }
  }
}
EOF
)
    
    jq ".channels.discord.accounts.\"$account\" = $new_account" "$config_file" > "$config_file.tmp" \
        && mv "$config_file.tmp" "$config_file"
}

# 從配置檔新增多個 agents
add_from_config() {
    local config="$1"
    
    if [ ! -f "$config" ]; then
        log_error "配置檔不存在: $config"
        exit 1
    fi
    
    log_info "載入配置檔: $config"
    
    local agent_count=$(yq '.agents | length' "$config")
    
    if [ "$agent_count" -eq 0 ]; then
        log_error "配置檔中沒有 agents"
        exit 1
    fi
    
    log_info "找到 $agent_count 個 agents"
    echo ""
    
    for ((i=0; i<agent_count; i++)); do
        local agent_id=$(yq ".agents[$i].id" "$config")
        local agent_name=$(yq ".agents[$i].name" "$config")
        local discord_token=$(yq ".agents[$i].discord_token" "$config")
        local discord_account=$(yq ".agents[$i].discord_account // \"$agent_id\"" "$config")
        local agency_role=$(yq ".agents[$i].agency_role // \"\"" "$config")
        local custom_identity=$(yq ".agents[$i].identity // \"\"" "$config")
        local custom_soul=$(yq ".agents[$i].soul // \"\"" "$config")
        
        add_single_agent "$agent_id" "$agent_name" "$discord_token" "$discord_account" \
            "$agency_role" "$custom_identity" "$custom_soul"
        echo ""
    done
}

# 更新 TEAM.md
update_team_summary() {
    local team_file="$OPENCLAW_DIR/TEAM.md"
    
    if [ ! -f "$team_file" ]; then
        return
    fi
    
    log_info "更新團隊摘要..."
    
    # 重新產生團隊表格
    local agents_info=$(openclaw agents list 2>/dev/null | grep "^- " | while read line; do
        local id=$(echo "$line" | sed 's/^- \([^ ]*\).*/\1/')
        local name=$(echo "$line" | grep -o '([^)]*)')
        echo "| $name | @$id | - |"
    done)
    
    # 這裡簡化處理，只記錄更新時間
    echo "" >> "$team_file"
    echo "---" >> "$team_file"
    echo "Last updated: $(date '+%Y-%m-%d %H:%M:%S')" >> "$team_file"
}

# 重啟 Gateway
restart_gateway() {
    if [ "$SKIP_RESTART" = true ]; then
        log_info "跳過 Gateway 重啟（使用 --skip-restart）"
        log_info "請手動執行: openclaw gateway restart"
        return
    fi
    
    log_info "重啟 Gateway..."
    
    if openclaw gateway restart 2>/dev/null; then
        sleep 5
        log_success "Gateway 已重啟"
        openclaw channels status --probe 2>/dev/null || true
    else
        log_warn "無法重啟 Gateway，請手動執行: openclaw gateway restart"
    fi
}

# 主程式
main() {
    echo ""
    echo "=========================================="
    echo "  OpenClaw Add Agent"
    echo "=========================================="
    echo ""
    
    parse_args "$@"
    check_dependencies
    ensure_agency_repo
    
    if [ -n "$CONFIG_FILE" ]; then
        # 從配置檔新增
        add_from_config "$CONFIG_FILE"
    elif [ -n "$AGENT_ID" ] && [ -n "$AGENT_NAME" ] && [ -n "$DISCORD_TOKEN" ]; then
        # 從命令列參數新增
        add_single_agent "$AGENT_ID" "$AGENT_NAME" "$DISCORD_TOKEN" \
            "${DISCORD_ACCOUNT:-$AGENT_ID}" "$AGENCY_ROLE" "$CUSTOM_IDENTITY" "$CUSTOM_SOUL"
    else
        log_error "請提供 --config 或 --id/--name/--token 參數"
        echo ""
        show_help
        exit 1
    fi
    
    update_team_summary
    restart_gateway
    
    echo ""
    echo "=========================================="
    log_success "完成！"
    echo "=========================================="
    echo ""
    echo "查看所有 agents: openclaw agents list --bindings"
    echo "查看狀態: openclaw channels status --probe"
    echo ""
}

# 執行
main "$@"
