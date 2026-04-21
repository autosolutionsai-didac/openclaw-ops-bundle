---
name: openclaw-security-pro
description: >
  Advanced OpenClaw security operations — deep security audits, hardening workflows,
  SecretRef management, permission auditing, group policy enforcement, and compliance
  checks. Use for security reviews, pre-production hardening, incident response, and
  ongoing security monitoring of OpenClaw installations.
---

# OpenClaw Security Pro

Advanced security operations for production OpenClaw deployments.

## When to Use

- **Security audits** — Comprehensive security review before going live
- **Hardening** — Apply production-grade security configurations
- **Incident response** — Investigate potential security issues
- **Compliance** — Document security posture for audits
- **Ongoing monitoring** — Weekly/monthly security checks

## Quick Start

```bash
# Full security audit
openclaw security audit --deep

# Apply safe fixes
openclaw security audit --fix

# JSON output for CI/CD
openclaw security audit --deep --json | jq '.summary'
```

## Security Audit Checklist

### 1. Authentication & AuthZ

```bash
# Check gateway auth mode
openclaw config get gateway.auth.mode
openclaw config get gateway.auth.token

# Verify SecretRef usage
openclaw security audit --json | jq '.secretDiagnostics'

# Check for plaintext credentials
grep -r "password" ~/.openclaw/*.json 2>/dev/null | grep -v SecretRef
```

**Secure Configuration:**
```json
{
  "gateway.auth.mode": "token",
  "gateway.auth.token": {"$secretRef": "gateway-token"}
}
```

### 2. Channel Security

```bash
# Check group policies (should be allowlist, not open)
openclaw config get channels.telegram.groupPolicy
openclaw config get channels.whatsapp.groupPolicy

# Verify allowFrom lists
openclaw config get channels.telegram.allowFrom
openclaw config get channels.whatsapp.allowFrom

# Check for wildcard permissions
openclaw security audit --json | jq '.findings[] | select(.checkId | contains("groupPolicy"))'
```

**Secure Configuration:**
```json
{
  "channels.telegram.groupPolicy": "allowlist",
  "channels.whatsapp.groupPolicy": "allowlist",
  "session.dmScope": "per-channel-peer"
}
```

### 3. Sandbox & Execution

```bash
# Check sandbox mode
openclaw config get agents.defaults.sandbox.mode
openclaw config get agents.defaults.sandbox.docker

# Verify dangerous commands are blocked
openclaw config get gateway.nodes.denyCommands

# Check tool profiles
openclaw security audit --json | jq '.findings[] | select(.checkId | contains("sandbox"))'
```

**Secure Configuration:**
```json
{
  "agents.defaults.sandbox.mode": "on",
  "agents.defaults.sandbox.docker": true,
  "gateway.nodes.denyCommands": ["rm", "sudo", "curl", "wget"]
}
```

### 4. Logging & Redaction

```bash
# Check logging configuration
openclaw config get logging.level
openclaw config get logging.redactSensitive

# Verify no sensitive data in logs
grep -i "token\|password\|secret" ~/.openclaw/logs/*.log 2>/dev/null
```

**Secure Configuration:**
```json
{
  "logging.level": "info",
  "logging.redactSensitive": "tools"
}
```

### 5. Network & Exposure

```bash
# Check gateway bind mode
openclaw config get gateway.bind
openclaw gateway status

# Verify Tailscale exposure (if used)
openclaw config get gateway.tailscale

# Check for IP fallback risks
openclaw config get gateway.allowRealIpFallback
```

**Secure Configuration:**
```json
{
  "gateway.bind": "loopback",
  "gateway.allowRealIpFallback": false,
  "discovery.mdns.mode": "minimal"
}
```

### 6. Plugin & Skill Security

```bash
# List installed plugins
openclaw plugins list
clawhub list

# Check for unsigned plugins
openclaw security audit --json | jq '.findings[] | select(.checkId | contains("plugin"))'

# Verify skill sources
clawhub inspect <skill-slug> | jq '.owner'
```

## Hardening Workflow

### Phase 1: Baseline Audit

```bash
# Run comprehensive audit
openclaw security audit --deep --json > ~/security-baseline.json

# Review findings
jq '.summary' ~/security-baseline.json
jq '.findings[] | select(.severity=="critical")' ~/security-baseline.json
```

### Phase 2: Apply Fixes

```bash
# Apply safe fixes (review first!)
openclaw security audit --fix --json

# Verify changes
openclaw security audit --deep
```

### Phase 3: Tighten Configuration

```bash
# Enable sandbox
openclaw config set agents.defaults.sandbox.mode on
openclaw config set agents.defaults.sandbox.docker true

# Set secure DM scope
openclaw config set session.dmScope per-channel-peer

# Tighten group policies
openclaw config set channels.telegram.groupPolicy allowlist
openclaw config set channels.whatsapp.groupPolicy allowlist

# Enable logging redaction
openclaw config set logging.redactSensitive tools

# Disable IP fallback
openclaw config set gateway.allowRealIpFallback false

# Minimize mDNS exposure
openclaw config set discovery.mdns.mode minimal
```

### Phase 4: SecretRef Migration

```bash
# Migrate gateway token to SecretRef
openclaw secrets set gateway-token "<current-token>"
openclaw config set gateway.auth.token '{"$secretRef": "gateway-token"}'

# Migrate channel tokens
openclaw secrets set telegram-token "<telegram-bot-token>"
openclaw config set channels.telegram.token '{"$secretRef": "telegram-token"}'
```

### Phase 5: Verify & Document

```bash
# Final audit
openclaw security audit --deep --json > ~/security-final.json

# Compare before/after
diff <(jq '.summary' ~/security-baseline.json) <(jq '.summary' ~/security-final.json)

# Export security posture
jq '{
  version: .summary.version,
  critical: .summary.critical,
  high: .summary.high,
  medium: .summary.medium,
  low: .summary.low
}' ~/security-final.json
```

## Security Monitoring (Cron)

```bash
# Daily security check
openclaw cron add --name "security-daily" --cron "0 6 * * *" \
  --message "openclaw security audit --json > ~/security-daily.json"

# Weekly deep audit
openclaw cron add --name "security-weekly" --cron "0 3 * * 0" \
  --message "openclaw security audit --deep --json > ~/security-weekly.json"

# Alert on critical findings
openclaw cron add --name "security-alert" --cron "0 */6 * * *" \
  --message "openclaw security audit --json | jq -e '.summary.critical > 0' && echo 'CRITICAL SECURITY FINDINGS' | openclaw message --to last"
```

## Incident Response

### Suspected Compromise

```bash
# 1. Stop gateway immediately
openclaw gateway stop

# 2. Backup current state
cp -r ~/.openclaw ~/.openclaw.backup.$(date +%Y%m%d-%H%M%S)

# 3. Rotate all credentials
openclaw secrets list  # Document what needs rotation
openclaw secrets delete <compromised-secret>
openclaw secrets set <secret> <new-value>

# 4. Review recent sessions
openclaw sessions list --active-minutes 1440
openclaw sessions history <suspicious-session-key>

# 5. Check logs for anomalies
openclaw logs --recent 500 | grep -i "error\|fail\|unauthorized"

# 6. Restart with minimal config
openclaw config set gateway.auth.mode token
openclaw gateway start
```

### Credential Leak

```bash
# 1. Identify leaked credential
openclaw security audit --json | jq '.secretDiagnostics'

# 2. Rotate immediately
openclaw secrets delete <leaked-secret>
openclaw secrets set <leaked-secret> <new-secure-value>

# 3. Update config references
openclaw config set <path> '{"$secretRef": "<secret-name>"}'

# 4. Restart gateway
openclaw gateway restart

# 5. Audit access logs
openclaw logs gateway --recent 1000 | grep -i "auth\|token"
```

## Compliance Reporting

### Export Security Posture

```bash
# Generate compliance report
openclaw security audit --deep --json | jq '{
  timestamp: now,
  version: .summary.version,
  findings: {
    critical: .summary.critical,
    high: .summary.high,
    medium: .summary.medium,
    low: .summary.low
  },
  hardening: {
    sandbox_enabled: (.findings[] | select(.checkId | contains("sandbox")) | length == 0),
    group_policy_secure: (.findings[] | select(.checkId | contains("groupPolicy")) | length == 0),
    secrets_managed: (.secretDiagnostics | length == 0),
    logging_redacted: (.findings[] | select(.checkId | contains("redact")) | length == 0)
  }
}' > ~/security-compliance-report.json
```

## Security Best Practices

### DO ✅

- Use SecretRef for all sensitive values
- Enable sandbox mode with Docker
- Set group policies to allowlist
- Enable logging redaction
- Run weekly security audits
- Rotate credentials quarterly
- Use per-channel-peer DM scope
- Minimize mDNS exposure

### DON'T ❌

- Store plaintext tokens in config
- Use `groupPolicy="open"` in production
- Run without sandbox for untrusted agents
- Enable `allowRealIpFallback` behind proxies
- Use `gateway.auth.mode="none"` with network exposure
- Allow unrestricted tool access
- Skip security audits before deployments

## Related Skills

- `openclaw-master-ops` — Complete operations guide
- `openclaw-release-tracker` — Track breaking security changes
- `openclaw-channel-ops` — Channel-specific security
