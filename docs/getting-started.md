# 快速入門指南

本指南將帶您完成 OpenClaw 多智能體團隊的安裝設定。

## 目錄

1. [前置準備](#前置準備)
2. [建立 Discord Bot](#建立-discord-bot)
3. [配置團隊](#配置團隊)
4. [執行安裝](#執行安裝)
5. [驗證安裝](#驗證安裝)
6. [常用操作](#常用操作)

---

## 前置準備

### 系統需求

- Linux 或 macOS
- Bash 4.0+
- Git

### 安裝依賴

```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y git jq

# 安裝 yq
sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64
sudo chmod +x /usr/local/bin/yq

# macOS (使用 Homebrew)
brew install git jq yq
```

### 安裝 OpenClaw

請參考 [OpenClaw 官方文檔](https://openclaw.ai/docs) 安裝 OpenClaw CLI。

---

## 建立 Discord Bot

每個 AI Agent 需要一個獨立的 Discord Bot。以下是建立步驟：

### 步驟 1：建立 Application

1. 前往 [Discord Developer Portal](https://discord.com/developers/applications)
2. 點擊右上角的 **New Application**
3. 輸入名稱（例如：Mary - Solidity Engineer）
4. 點擊 **Create**

### 步驟 2：建立 Bot

1. 在左側選單點擊 **Bot**
2. 點擊 **Add Bot**
3. 點擊 **Yes, do it!** 確認

### 步驟 3：取得 Token

1. 在 Bot 頁面，找到 **Token** 區段
2. 點擊 **Copy** 複製 token
3. **重要**：妥善保管此 token，不要公開分享

### 步驟 4：設定 Intents

在 Bot 頁面下方，啟用以下 Privileged Gateway Intents：

- ✅ **MESSAGE CONTENT INTENT** - 讓 bot 讀取訊息內容
- ✅ **SERVER MEMBERS INTENT** - 讓 bot 查看成員列表

### 步驟 5：邀請 Bot 到伺服器

1. 在左側選單點擊 **OAuth2** > **URL Generator**
2. 在 **SCOPES** 區段勾選 `bot`
3. 在 **BOT PERMISSIONS** 區段勾選：
   - Send Messages
   - Read Message History
   - View Channels
   - Embed Links
   - Attach Files
4. 複製底部產生的 URL
5. 在瀏覽器開啟該 URL
6. 選擇要邀請到的伺服器，點擊 **Authorize**

對每個 AI Agent 重複以上步驟。

---

## 配置團隊

### 複製範例配置

```bash
# Clone repository
git clone https://github.com/One-Ledger-Limited/openclaw-team-installer.git
cd openclaw-team-installer

# 建立設定目錄
mkdir -p ~/.openclaw/setup

# 複製範例配置
cp examples/team-config.yaml ~/.openclaw/setup/team-config.yaml
```

### 編輯配置檔

```bash
nano ~/.openclaw/setup/team-config.yaml
```

需要修改的部分：

```yaml
# 1. Discord 設定
discord:
  guild_id: "*"              # 或指定伺服器 ID
  require_mention: true      # 是否需要 @ 才回應
  allowed_users:
    - "你的 Discord User ID"  # 限制使用者（選填）
    - "*"

# 2. Main Agent Token
main_agent:
  discord_token: "貼上你的 Main Bot Token"

# 3. 團隊 Agent Tokens
agents:
  - id: "solidity-engineer"
    discord_token: "貼上 Solidity Bot Token"
  
  - id: "security-auditor"
    discord_token: "貼上 Security Bot Token"
  
  # ... 其他 agents
```

### 取得 Discord User ID

1. 開啟 Discord 設定
2. 進入 **進階** > 啟用 **開發者模式**
3. 右鍵點擊你的名字 > **複製 ID**

---

## 執行安裝

```bash
# 賦予執行權限
chmod +x install-team.sh

# 執行安裝
./install-team.sh
```

安裝過程會：

1. 檢查依賴（openclaw, yq, git）
2. 下載 agency-agents-zh 角色定義
3. 建立目錄結構
4. 建立 .env 檔案（存放 tokens）
5. 建立所有 Agents
6. 更新 OpenClaw 配置
7. 產生團隊摘要
8. 重啟 Gateway

---

## 驗證安裝

### 檢查 Agents 列表

```bash
openclaw agents list --bindings
```

預期輸出：
```
- main (Boss Assistant) -> discord:main
- solidity-engineer (Solidity Smart Contract Engineer) -> discord:solidity
- security-auditor (Blockchain Security Auditor) -> discord:security
...
```

### 檢查 Channel 狀態

```bash
openclaw channels status --probe
```

所有 bot 應顯示為 `connected`。

### 測試 Bot

在 Discord 中 @ 任一 bot：
```
@Mary 請幫我檢查這個 Solidity 合約有沒有問題
```

---

## 常用操作

### 重啟 Gateway

```bash
openclaw gateway restart
```

### 查看日誌

```bash
openclaw logs
```

### 新增 Agent 到現有團隊

```bash
./add-agent.sh --id "new-agent" --name "New Agent" \
  --token "BOT_TOKEN" --role "engineering-backend-architect"
```

### 查看團隊摘要

```bash
cat ~/.openclaw/TEAM.md
```

---

## 下一步

- [進階配置](advanced-configuration.md)
- [疑難排解](troubleshooting.md)
- [自定義角色](custom-roles.md)
