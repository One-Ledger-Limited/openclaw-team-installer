# 疑難排解

本文檔列出常見問題及解決方案。

---

## Discord Bot 相關

### Bot 無法連線

**症狀**：`openclaw channels status --probe` 顯示 bot 為 `disconnected`

**可能原因與解決方案**：

1. **Token 錯誤**
   ```bash
   # 檢查 .env 檔案
   cat ~/.openclaw/.env | grep DISCORD_TOKEN
   
   # 確認 token 格式正確（應為長字串，無空格）
   ```

2. **Token 未正確載入**
   ```bash
   # 重啟 gateway
   openclaw gateway restart
   
   # 等待 10 秒後再檢查
   openclaw channels status --probe
   ```

3. **Bot 缺少 Intents**
   - 前往 Discord Developer Portal
   - 啟用 MESSAGE CONTENT INTENT 和 SERVER MEMBERS INTENT

### Bot 不回應訊息

**症狀**：Bot 顯示在線，但 @ 後沒有回應

**可能原因與解決方案**：

1. **Guild ID 設定錯誤**
   ```yaml
   # 在 team-config.yaml 中設為 "*" 允許所有伺服器
   discord:
     guild_id: "*"
   ```

2. **Require Mention 設定**
   ```yaml
   # 確保設定正確
   discord:
     require_mention: true  # 需要 @ 才回應
   ```

3. **Agent 未正確綁定**
   ```bash
   # 檢查綁定
   openclaw agents list --bindings
   
   # 重新綁定
   openclaw agents bind --agent <agent-id> --bind discord:<account>
   ```

### Bot 只回應部分用戶

**症狀**：Bot 只回應特定用戶，忽略其他人

**解決方案**：
```yaml
# 在 team-config.yaml 中設定 allowed_users
discord:
  allowed_users:
    - "*"  # 允許所有人
```

---

## 安裝腳本相關

### yq 找不到

**症狀**：`yq: command not found`

**解決方案**：
```bash
# Ubuntu/Debian
sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64
sudo chmod +x /usr/local/bin/yq

# macOS
brew install yq
```

### jq 找不到

**症狀**：`jq: command not found`

**解決方案**：
```bash
# Ubuntu/Debian
sudo apt-get install -y jq

# macOS
brew install jq
```

### 權限錯誤

**症狀**：`Permission denied` 執行腳本時

**解決方案**：
```bash
chmod +x install-team.sh
chmod +x add-agent.sh
```

### 配置檔解析錯誤

**症狀**：`yq: Error: Invalid yaml`

**可能原因**：
- YAML 格式錯誤（縮排問題）
- 特殊字元未正確跳脫

**解決方案**：
```bash
# 驗證 YAML 格式
yq eval . ~/.openclaw/setup/team-config.yaml

# 使用線上 YAML 驗證器
# https://www.yamllint.com/
```

---

## OpenClaw 相關

### Gateway 無法啟動

**症狀**：`openclaw gateway restart` 失敗

**解決方案**：
```bash
# 查看詳細錯誤
openclaw logs

# 檢查配置檔語法
cat ~/.openclaw/openclaw.json | jq .

# 重新安裝
./install-team.sh
```

### Agent 找不到

**症狀**：`Agent 'xxx' not found`

**解決方案**：
```bash
# 列出所有 agents
openclaw agents list

# 手動建立 agent
openclaw agents add <agent-id> --workspace ~/.openclaw/workspaces/<agent-id>
```

### Token 洩露保護

**症狀**：擔心 token 安全

**最佳實踐**：
1. `.env` 檔案權限設為 600
   ```bash
   chmod 600 ~/.openclaw/.env
   ```

2. 不要將含有真實 token 的檔案提交到 Git
   ```bash
   # 檢查 .gitignore
   echo ".env" >> .gitignore
   echo "*-team.yaml" >> .gitignore
   ```

3. 定期更換 token
   - Discord Developer Portal > Bot > Regenerate Token

---

## 角色定義相關

### Agency Role 找不到

**症狀**：`角色不存在: engineering-xxx`

**可能原因**：
- agency-agents-zh 未正確下載
- 角色名稱拼寫錯誤

**解決方案**：
```bash
# 重新下載
rm -rf /tmp/agency-agents-zh
git clone https://github.com/aispec-org/agency-agents-zh.git /tmp/agency-agents-zh
cd /tmp/agency-agents-zh
./convert.sh --tool openclaw

# 列出可用角色
ls /tmp/agency-agents-zh/integrations/openclaw/
```

### 自定義角色未生效

**症狀**：Bot 沒有按照自定義角色行為

**解決方案**：
```bash
# 檢查 workspace 中的角色檔案
cat ~/.openclaw/workspaces/<agent-id>/IDENTITY.md
cat ~/.openclaw/workspaces/<agent-id>/SOUL.md

# 手動更新角色檔案後重啟
openclaw gateway restart
```

---

## 取得更多幫助

- [OpenClaw 官方文檔](https://openclaw.ai/docs)
- [Discord Developer 文檔](https://discord.com/developers/docs)
- [提交 Issue](https://github.com/One-Ledger-Limited/openclaw-team-installer/issues)
