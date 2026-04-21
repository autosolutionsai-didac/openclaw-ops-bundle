#!/bin/bash
# OpenClaw Operations Bundle - Install Script
# Installs all skills and sets up release tracking

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE_DIR="$(dirname "$SCRIPT_DIR")"
OPENCLAW_SKILLS_DIR="$HOME/.openclaw/workspace/skills"

echo "🦞 OpenClaw Operations Bundle Installer"
echo "======================================="
echo ""

# Create skills directory if needed
mkdir -p "$OPENCLAW_SKILLS_DIR"

# Copy skills
echo "📦 Installing skills..."

for skill_dir in "$BUNDLE_DIR/skills"/*/; do
    skill_name=$(basename "$skill_dir")
    echo "  Installing: $skill_name"
    cp -r "$skill_dir" "$OPENCLAW_SKILLS_DIR/"
done

# Copy scripts
echo "📦 Installing scripts..."
mkdir -p "$OPENCLAW_SKILLS_DIR/openclaw-master-ops/scripts"
cp "$BUNDLE_DIR/scripts/"*.py "$OPENCLAW_SKILLS_DIR/openclaw-master-ops/scripts/" 2>/dev/null || true

# Initialize release tracker database
echo "🗄️  Initializing release tracker database..."
cd "$OPENCLAW_SKILLS_DIR/openclaw-master-ops"
python3 scripts/release-tracker.py sync

# Setup cron jobs
echo "⏰ Setting up cron jobs..."
openclaw cron add --name "release-tracker-sync" --cron "0 3 * * 0" \
  --message "python3 $OPENCLAW_SKILLS_DIR/openclaw-master-ops/scripts/release-tracker.py sync" 2>/dev/null || echo "  (cron job may already exist)"

openclaw cron add --name "release-tracker-check" --cron "0 8 * * *" \
  --message "python3 $OPENCLAW_SKILLS_DIR/openclaw-master-ops/scripts/release-tracker.py skill-update" 2>/dev/null || echo "  (cron job may already exist)"

echo ""
echo "✅ Installation complete!"
echo ""
echo "Installed skills:"
echo "  - openclaw-master-ops (main operations guide)"
echo "  - openclaw-security-pro (security hardening)"
echo "  - openclaw-channel-ops (channel management)"
echo "  - openclaw-release-tracker (release tracking)"
echo ""
echo "Next steps:"
echo "  1. Restart OpenClaw: openclaw gateway restart"
echo "  2. Check cron jobs: openclaw cron list"
echo "  3. View release history: python3 $OPENCLAW_SKILLS_DIR/openclaw-master-ops/scripts/release-tracker.py history"
echo ""
