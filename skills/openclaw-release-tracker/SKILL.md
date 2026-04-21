---
name: openclaw-release-tracker
description: >
  Automated OpenClaw release tracking with SQLite database, GitHub sync, breaking change
  detection, and skill update workflows. Tracks version history, detects breaking changes
  in changelogs, and alerts when skills need updates. Use after OpenClaw updates or for
  ongoing release monitoring.
---

# OpenClaw Release Tracker

Automated release tracking to stay current with OpenClaw's rapid release cycle.

## What It Does

- **Syncs releases** from GitHub API (last 10 versions)
- **Detects breaking changes** via changelog analysis
- **Tracks skill knowledge** verification status
- **Exports JSON** for skill context loading
- **Automated cron** sync and update checks

## Database

Location: `skills/openclaw-release-tracker/release-history.db`

### Tables

**releases**
- `version` — OpenClaw version (e.g., `2026.4.14`)
- `release_date` — ISO 8601 timestamp
- `changelog` — Full changelog text
- `is_breaking` — Boolean flag
- `breaking_changes` — JSON array of detected issues
- `synced_at` — When synced

**breaking_changes**
- `version` — OpenClaw version
- `category` — Type (feature_removal, deprecation, config_change, etc.)
- `description` — What changed
- `migration_action` — How to adapt

**skill_knowledge**
- `topic` — Skill topic being tracked
- `last_verified_version` — Last verified OpenClaw version
- `needs_update` — Boolean flag

## Commands

```bash
cd /path/to/openclaw-release-tracker

# Sync latest releases
python3 scripts/release-tracker.py sync

# View release history
python3 scripts/release-tracker.py history
python3 scripts/release-tracker.py history --limit 20

# Check breaking changes
python3 scripts/release-tracker.py breaking

# Check if skills need updates
python3 scripts/release-tracker.py skill-update

# Export for skill context
python3 scripts/release-tracker.py export

# Check current version
python3 scripts/release-tracker.py version
```

## Breaking Change Detection

Auto-detects these patterns in changelogs:

| Pattern | Category | Action |
|---------|----------|--------|
| "removed" | feature_removal | Check skill references |
| "deprecated" | deprecation | Add deprecation notice |
| "breaking" | breaking_change | High priority review |
| "migration" | migration_required | Follow migration guide |
| "changed default" | default_change | Update examples |
| "config schema" | config_change | Verify config commands |
| "command removed" | command_removal | Remove from reference |
| "flag removed" | flag_removal | Update command examples |

## Automated Sync (Cron)

```bash
# Weekly sync (Sundays 3 AM)
openclaw cron add --name "release-sync" --cron "0 3 * * 0" \
  --message "python3 /path/to/scripts/release-tracker.py sync"

# Daily update check
openclaw cron add --name "release-check" --cron "0 8 * * *" \
  --message "python3 /path/to/scripts/release-tracker.py skill-update"
```

## Workflow After OpenClaw Update

```bash
# 1. Update OpenClaw
openclaw update

# 2. Sync releases
python3 scripts/release-tracker.py sync

# 3. Check breaking changes
python3 scripts/release-tracker.py breaking

# 4. Check skill updates needed
python3 scripts/release-tracker.py skill-update

# 5. Review and update skills if needed
# Edit SKILL.md based on breaking changes

# 6. Republish updated skills
clawhub publish <skill-path> --slug <slug> --version 1.X.0 --changelog "Updated for OpenClaw <version>"
```

## Query Examples (SQLite)

```sql
-- Find all breaking changes in a version
SELECT * FROM breaking_changes WHERE version = '2026.4.14';

-- Find topics needing updates
SELECT * FROM skill_knowledge WHERE needs_update = TRUE;

-- Find releases with breaking changes
SELECT version, release_date, breaking_changes 
FROM releases 
WHERE is_breaking = TRUE 
ORDER BY release_date DESC;

-- Check when a topic was last verified
SELECT topic, last_verified_version, last_verified_at 
FROM skill_knowledge 
ORDER BY last_verified_at DESC;
```

## Integration with Other Skills

This skill is designed to work alongside:

- `openclaw-master-ops` — Main operations skill (includes release tracking section)
- `openclaw-security-pro` — Security operations (tracks security-related changes)
- `openclaw-channel-ops` — Channel management (tracks channel config changes)

## Export Format

```json
{
  "exported_at": "2026-04-21T13:00:00Z",
  "releases": [
    {
      "version": "2026.4.14",
      "release_date": "2026-04-14T00:00:00Z",
      "is_breaking": true,
      "breaking_changes": [
        {"category": "config_change", "description": "..."}
      ]
    }
  ],
  "breaking_changes": [...]
}
```

## Key Topics to Track

- `gateway commands` — start/stop/status/query
- `security audit` — audit flags, --fix behavior
- `channel config` — channel-specific settings
- `agent config` — agent defaults, sandbox settings
- `cron commands` — cron job management
- `session management` — session commands, history
- `plugin system` — plugin install/update APIs
- `cli flags` — global flags, output options

## Related Skills

- `openclaw-master-ops` — Complete operations guide
- `openclaw-security-pro` — Security hardening
- `openclaw-channel-ops` — Channel management
