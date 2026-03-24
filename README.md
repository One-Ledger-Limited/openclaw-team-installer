# OpenClaw Multi-Agent Team Installer

[English](#english) | [繁體中文](#繁體中文)

---

## English

### Overview

One-click installer scripts for setting up a multi-agent AI team with [OpenClaw](https://openclaw.ai) and Discord integration. Create a team of specialized AI agents that can collaborate and communicate through Discord.

### Features

- **One-click installation** - Set up a complete AI team with a single command
- **Discord integration** - Each agent has its own Discord bot
- **Secure token management** - Uses environment variables with SecretRef
- **Pre-built roles** - Leverage 186+ agent roles from [agency-agents-zh](https://github.com/aispec-org/agency-agents-zh)
- **Shared resources** - Agents can share memory, skills, and knowledge
- **Easy expansion** - Add new agents to existing teams anytime

### Prerequisites

- [OpenClaw CLI](https://openclaw.ai) installed
- [yq](https://github.com/mikefarah/yq) (YAML processor)
- [jq](https://jqlang.github.io/jq/) (JSON processor)
- Git
- Discord bot tokens (one per agent)

### Quick Start

1. **Clone this repository**
   ```bash
   git clone https://github.com/One-Ledger-Limited/openclaw-team-installer.git
   cd openclaw-team-installer
   ```

2. **Copy and customize the configuration**
   ```bash
   mkdir -p ~/.openclaw/setup
   cp examples/team-config.yaml ~/.openclaw/setup/team-config.yaml
   
   # Edit with your Discord tokens and settings
   nano ~/.openclaw/setup/team-config.yaml
   ```

3. **Run the installer**
   ```bash
   chmod +x install-team.sh
   ./install-team.sh
   ```

4. **Verify installation**
   ```bash
   openclaw agents list --bindings
   openclaw channels status --probe
   ```

### Adding Agents to Existing Team

```bash
# Using command line arguments
./add-agent.sh --id "qa-engineer" --name "QA Engineer" \
  --token "YOUR_BOT_TOKEN" --role "engineering-code-reviewer"

# Using config file
./add-agent.sh --config examples/add-agents-example.yaml
```

### Available Roles

| Category | Roles |
|----------|-------|
| Blockchain | `blockchain-security-auditor`, `engineering-solidity-smart-contract-engineer` |
| Engineering | `engineering-backend-architect`, `engineering-frontend-developer`, `engineering-devops-automator`, `engineering-code-reviewer`, `engineering-ai-engineer`, `engineering-sre` |
| Design | `design-ui-designer`, `design-ux-architect`, `design-ux-researcher` |
| Management | `project-manager-senior`, `product-manager`, `agents-orchestrator` |

See the full list at [agency-agents-zh](https://github.com/aispec-org/agency-agents-zh).

### Directory Structure After Installation

```
~/.openclaw/
├── .env                    # Discord tokens (chmod 600)
├── openclaw.json           # Main configuration
├── TEAM.md                 # Team summary
├── workspace/              # Main agent workspace
├── workspaces/             # Team agent workspaces
│   ├── <agent-id>/
│   └── ...
├── shared/                 # Shared resources
│   ├── memory/
│   ├── skills/
│   └── knowledge/
└── agents/                 # Agent state directories
```

### Getting Discord Bot Tokens

1. Go to [Discord Developer Portal](https://discord.com/developers/applications)
2. Click "New Application" and give it a name
3. Go to "Bot" section and click "Add Bot"
4. Copy the token (this is your `discord_token`)
5. Enable required intents (Message Content, Server Members)
6. Go to OAuth2 > URL Generator, select `bot` scope
7. Select permissions: Send Messages, Read Message History, etc.
8. Use the generated URL to invite the bot to your server

---

## 繁體中文

### 概述

一鍵安裝腳本，用於設定 [OpenClaw](https://openclaw.ai) 多智能體 AI 團隊，整合 Discord 通訊。建立專業分工的 AI 團隊，透過 Discord 協作溝通。

### 特色功能

- **一鍵安裝** - 單一指令即可完成整個 AI 團隊設定
- **Discord 整合** - 每個 Agent 都有獨立的 Discord bot
- **安全的 Token 管理** - 使用環境變數搭配 SecretRef
- **預建角色** - 利用 [agency-agents-zh](https://github.com/aispec-org/agency-agents-zh) 的 186+ 個角色
- **共享資源** - Agents 可共享記憶、技能和知識
- **易於擴展** - 隨時可新增 Agent 到現有團隊

### 前置需求

- 已安裝 [OpenClaw CLI](https://openclaw.ai)
- [yq](https://github.com/mikefarah/yq)（YAML 處理器）
- [jq](https://jqlang.github.io/jq/)（JSON 處理器）
- Git
- Discord bot tokens（每個 agent 一個）

### 快速開始

1. **Clone 此 repository**
   ```bash
   git clone https://github.com/One-Ledger-Limited/openclaw-team-installer.git
   cd openclaw-team-installer
   ```

2. **複製並自訂配置檔**
   ```bash
   mkdir -p ~/.openclaw/setup
   cp examples/team-config.yaml ~/.openclaw/setup/team-config.yaml
   
   # 編輯您的 Discord tokens 和設定
   nano ~/.openclaw/setup/team-config.yaml
   ```

3. **執行安裝腳本**
   ```bash
   chmod +x install-team.sh
   ./install-team.sh
   ```

4. **驗證安裝**
   ```bash
   openclaw agents list --bindings
   openclaw channels status --probe
   ```

### 新增 Agent 到現有團隊

```bash
# 使用命令列參數
./add-agent.sh --id "qa-engineer" --name "QA Engineer" \
  --token "YOUR_BOT_TOKEN" --role "engineering-code-reviewer"

# 使用配置檔
./add-agent.sh --config examples/add-agents-example.yaml
```

### 可用角色

| 分類 | 角色 |
|------|------|
| 區塊鏈 | `blockchain-security-auditor`、`engineering-solidity-smart-contract-engineer` |
| 工程 | `engineering-backend-architect`、`engineering-frontend-developer`、`engineering-devops-automator`、`engineering-code-reviewer`、`engineering-ai-engineer`、`engineering-sre` |
| 設計 | `design-ui-designer`、`design-ux-architect`、`design-ux-researcher` |
| 管理 | `project-manager-senior`、`product-manager`、`agents-orchestrator` |

完整列表請參考 [agency-agents-zh](https://github.com/aispec-org/agency-agents-zh)。

### 安裝後目錄結構

```
~/.openclaw/
├── .env                    # Discord tokens（權限 600）
├── openclaw.json           # 主配置檔
├── TEAM.md                 # 團隊摘要
├── workspace/              # Main agent 工作區
├── workspaces/             # 團隊 agent 工作區
│   ├── <agent-id>/
│   └── ...
├── shared/                 # 共享資源
│   ├── memory/
│   ├── skills/
│   └── knowledge/
└── agents/                 # Agent 狀態目錄
```

### 取得 Discord Bot Token

1. 前往 [Discord Developer Portal](https://discord.com/developers/applications)
2. 點擊 "New Application" 並命名
3. 進入 "Bot" 區段，點擊 "Add Bot"
4. 複製 token（這就是你的 `discord_token`）
5. 啟用所需的 intents（Message Content、Server Members）
6. 進入 OAuth2 > URL Generator，選擇 `bot` scope
7. 選擇權限：Send Messages、Read Message History 等
8. 使用產生的 URL 邀請 bot 到你的伺服器

---

## License

MIT License - see [LICENSE](LICENSE) file.

## Contributing

Pull requests are welcome! For major changes, please open an issue first.

## Support

- [OpenClaw Documentation](https://openclaw.ai/docs)
- [Discord Developer Portal](https://discord.com/developers/docs)
- [Issues](https://github.com/One-Ledger-Limited/openclaw-team-installer/issues)
