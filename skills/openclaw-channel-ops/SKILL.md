---
name: openclaw-channel-ops
description: >
  OpenClaw channel operations — setup, configure, troubleshoot, and manage messaging
  channels (Telegram, WhatsApp, Discord, Slack, Signal). Includes QR code management,
  auth flows, group policies, allowlist management, and channel-specific troubleshooting
  playbooks. Use for channel onboarding, debugging disconnects, and ongoing channel health.
---

# OpenClaw Channel Operations

Complete channel management for OpenClaw messaging platforms.

## Supported Channels

| Channel | Status | Auth Method | Group Support |
|---------|--------|-------------|---------------|
| Telegram | ✅ Stable | Bot token | Yes (allowlist) |
| WhatsApp | ✅ Stable | QR code | Yes (allowlist) |
| Discord | ✅ Stable | Bot token | Yes (role-based) |
| Slack | ✅ Stable | Bot token | Yes (channel-based) |
| Signal | ⚠️ Beta | Device link | Limited |

## Quick Reference

```bash
# List all channels
openclaw channels list
openclaw channels list --json

# Channel status
openclaw channels status telegram
openclaw channels status whatsapp

# Show QR code (WhatsApp/Telegram)
openclaw qr show whatsapp
openclaw qr show telegram

# Channel repair
openclaw channels repair telegram
openclaw channels repair whatsapp
```

## Channel Setup

### Telegram Bot

```bash
# 1. Create bot via @BotFather on Telegram
# 2. Get bot token
# 3. Configure in OpenClaw

openclaw config set channels.telegram.enabled true
openclaw config set channels.telegram.token "<bot-token>"
openclaw config set channels.telegram.groupPolicy "allowlist"

# 4. Test connection
openclaw channels status telegram

# 5. Restart gateway
openclaw gateway restart
```

**Secure Configuration:**
```json
{
  "channels.telegram.enabled": true,
  "channels.telegram.token": {"$secretRef": "telegram-bot-token"},
  "channels.telegram.groupPolicy": "allowlist",
  "channels.telegram.allowFrom": ["<your-telegram-user-id>"]
}
```

### WhatsApp

```bash
# 1. Enable WhatsApp channel
openclaw config set channels.whatsapp.enabled true
openclaw config set channels.whatsapp.groupPolicy "allowlist"

# 2. Show QR code
openclaw qr show whatsapp

# 3. Scan QR with WhatsApp mobile app
# 4. Wait for connection confirmation
openclaw channels status whatsapp

# 5. Restart gateway
openclaw gateway restart
```

**Secure Configuration:**
```json
{
  "channels.whatsapp.enabled": true,
  "channels.whatsapp.groupPolicy": "allowlist",
  "channels.whatsapp.allowFrom": ["<your-whatsapp-number>"],
  "session.dmScope": "per-channel-peer"
}
```

### Discord Bot

```bash
# 1. Create Discord app at https://discord.com/developers
# 2. Create bot user
# 3. Get bot token
# 4. Invite bot to server with permissions

openclaw config set channels.discord.enabled true
openclaw config set channels.discord.token "<bot-token>"
openclaw config set channels.discord.guildId "<server-id>"

# 5. Test connection
openclaw channels status discord
```

### Slack Bot

```bash
# 1. Create Slack app at https://api.slack.com/apps
# 2. Add bot permissions
# 3. Install to workspace
# 4. Get bot token

openclaw config set channels.slack.enabled true
openclaw config set channels.slack.token "xoxb-<bot-token>"
openclaw config set channels.slack.channelId "<channel-id>"

# 5. Test connection
openclaw channels status slack
```

## Troubleshooting Playbooks

### Channel Won't Connect

```bash
# 1. Check channel status
openclaw channels status <channel>

# 2. Verify credentials exist
ls -la ~/.openclaw/credentials/

# 3. Check gateway logs
openclaw logs gateway --recent 100 | grep -i "<channel>"

# 4. Test auth
openclaw channels auth <channel>

# 5. Restart channel
openclaw channels restart <channel>
```

### Telegram: "Bot was kicked from group"

```bash
# 1. Re-add bot to group
# 2. Make bot an admin (required for group messages)
# 3. Update allowFrom with group ID

openclaw config set channels.telegram.allowFrom '["<group-id>"]'
openclaw gateway restart
```

### WhatsApp: QR Code Expired

```bash
# 1. Clear existing session
rm -rf ~/.openclaw/whatsapp/session-*

# 2. Generate new QR
openclaw qr show whatsapp

# 3. Scan within 30 seconds
# 4. Verify connection
openclaw channels status whatsapp
```

### WhatsApp: "Connection lost"

```bash
# 1. Check WhatsApp status
openclaw channels status whatsapp

# 2. Refresh connection
openclaw channels repair whatsapp

# 3. If still failing, re-authenticate
rm -rf ~/.openclaw/whatsapp/*
openclaw qr show whatsapp
```

### Discord: "Invalid token"

```bash
# 1. Verify token in Discord developer portal
# 2. Check token format (should start with bot prefix)
openclaw config get channels.discord.token

# 3. Reset token
openclaw config set channels.discord.token "<new-token>"
openclaw gateway restart
```

### Slack: "Not in channel"

```bash
# 1. Invite bot to channel
# In Slack: /invite @your-bot-name

# 2. Verify channel ID
openclaw config get channels.slack.channelId

# 3. Update if needed
openclaw config set channels.slack.channelId "<correct-channel-id>"
```

## Group Policy Management

### Telegram Groups

```bash
# View current policy
openclaw config get channels.telegram.groupPolicy

# Set to allowlist (recommended)
openclaw config set channels.telegram.groupPolicy allowlist

# Add group to allowlist
openclaw config set channels.telegram.allowFrom '["<group-id-1>", "<group-id-2>"]'

# Get group ID (send message to @RawDataBot)
# Or from logs after first message
openclaw logs gateway --recent 50 | grep "chat"
```

### WhatsApp Groups

```bash
# View current policy
openclaw config get channels.whatsapp.groupPolicy

# Set to allowlist (recommended)
openclaw config set channels.whatsapp.groupPolicy allowlist

# Add group to allowlist
# Group IDs end with @g.us
openclaw config set channels.whatsapp.allowFrom '["<group-id>@g.us"]'

# Get group ID from incoming messages
openclaw logs gateway --recent 50 | grep "from"
```

## Allowlist Management

### Get User/Group IDs

**Telegram:**
- Forward a message from the user/group to @RawDataBot
- Copy the `id` field from the response

**WhatsApp:**
- User IDs: Phone number with country code (e.g., `34612345678@s.whatsapp.net`)
- Group IDs: End with `@g.us` (e.g., `123456789-123456@g.us`)

**Discord:**
- Enable Developer Mode in Discord
- Right-click user/channel → Copy ID

**Slack:**
- Channel ID: In channel info or from URL
- User ID: In user profile or from message

### Update Allowlist

```bash
# Telegram
openclaw config set channels.telegram.allowFrom '["<user-id-1>", "<group-id-1>"]'

# WhatsApp
openclaw config set channels.whatsapp.allowFrom '["<number>@s.whatsapp.net", "<group>@g.us"]'

# Discord
openclaw config set channels.discord.allowFrom '["<user-id>", "<role-id>"]'

# Slack
openclaw config set channels.slack.allowFrom '["<user-id>", "<channel-id>"]'

# Restart gateway
openclaw gateway restart
```

## Channel Health Monitoring

### Daily Health Check Script

```bash
#!/bin/bash
# channel-health.sh

CHANNELS=("telegram" "whatsapp" "discord" "slack")

for channel in "${CHANNELS[@]}"; do
  status=$(openclaw channels status "$channel" --json 2>/dev/null | jq -r '.status')
  if [ "$status" != "connected" ]; then
    echo "⚠️  $channel: $status"
    # Attempt repair
    openclaw channels repair "$channel"
  else
    echo "✅ $channel: connected"
  fi
done
```

### Cron Job for Monitoring

```bash
# Check channels every 6 hours
openclaw cron add --name "channel-health" --cron "0 */6 * * *" \
  --message "bash /home/marius/.openclaw/workspace/scripts/channel-health.sh"

# Daily full repair if needed
openclaw cron add --name "channel-repair" --cron "0 4 * * *" \
  --message "openclaw channels repair telegram && openclaw channels repair whatsapp"
```

## Security Hardening

### DM Scope Configuration

For shared inboxes (multiple operators):

```bash
# Per-channel-peer (recommended for shared use)
openclaw config set session.dmScope per-channel-peer

# Per-account-channel-peer (multi-account channels)
openclaw config set session.dmScope per-account-channel-peer
```

### Group Policy Best Practices

```bash
# NEVER use open policy in production
openclaw config set channels.telegram.groupPolicy allowlist
openclaw config set channels.whatsapp.groupPolicy allowlist

# Always specify allowed senders
openclaw config set channels.telegram.allowFrom '["<trusted-users>"]'
openclaw config set channels.whatsapp.allowFrom '["<trusted-users>"]'
```

### Audit Channel Security

```bash
# Check group policies
openclaw security audit --json | jq '.findings[] | select(.checkId | contains("groupPolicy"))'

# Check allowlist configuration
openclaw security audit --json | jq '.findings[] | select(.checkId | contains("allowFrom"))'

# Check DM scope
openclaw security audit --json | jq '.findings[] | select(.checkId | contains("dmScope"))'
```

## Performance Tuning

### Rate Limiting

```bash
# Telegram (default: 30 msg/sec)
openclaw config set channels.telegram.rateLimit 30

# WhatsApp (default: 20 msg/sec)
openclaw config set channels.whatsapp.rateLimit 20

# Discord (default: 50 msg/sec)
openclaw config set channels.discord.rateLimit 50
```

### Message Queuing

```bash
# Enable message queuing for high-volume channels
openclaw config set channels.telegram.queueEnabled true
openclaw config set channels.telegram.queueSize 1000
```

## Channel-Specific Tips

### Telegram

- Use @BotFather to manage bot settings
- Enable Privacy Mode for group messages
- Bot must be admin for group messages
- Support for commands, inline queries, callbacks

### WhatsApp

- QR codes expire after 30 seconds
- Session persists across gateway restarts
- Business API requires separate setup
- Media messages have size limits

### Discord

- Requires server invite with permissions
- Support for threads, reactions, embeds
- Rate limits are per-channel
- Webhook support for announcements

### Slack

- Requires app installation to workspace
- Support for threads, reactions, blocks
- Channel vs DM routing
- Enterprise grid support

## Related Skills

- `openclaw-master-ops` — Complete operations guide
- `openclaw-security-pro` — Security hardening
- `openclaw-release-tracker` — Track channel-related changes
