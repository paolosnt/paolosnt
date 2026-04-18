#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="$HOME/.claude/skills/ads"
AGENT_DIR="$HOME/.claude/agents"
REPO_URL="https://github.com/AgriciDaniel/claude-ads"

echo "=================================="
echo "   Claude Ads - Installer"
echo "   Claude Code Paid Ads Skill"
echo "=================================="
echo ""

# Check prerequisites
if ! command -v git &>/dev/null; then
    echo "X Git is required but not installed." >&2
    exit 1
fi
echo "OK Git detected"

# Create directories
mkdir -p "$SKILL_DIR/references"
mkdir -p "$AGENT_DIR"

# Clone to temp directory
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Downloading Claude Ads..."
git clone --depth 1 "$REPO_URL" "$TMP_DIR/claude-ads" --quiet

# Copy main skill + references
echo "Installing skill files..."
cp "$TMP_DIR/claude-ads/ads/SKILL.md" "$SKILL_DIR/SKILL.md"
cp "$TMP_DIR/claude-ads/ads/references/"*.md "$SKILL_DIR/references/"

# Copy sub-skills
echo "Installing sub-skills..."
for skill_path in "$TMP_DIR/claude-ads/skills"/*/; do
    skill_name="$(basename "$skill_path")"
    target_dir="$HOME/.claude/skills/$skill_name"
    mkdir -p "$target_dir"
    cp "$skill_path/SKILL.md" "$target_dir/SKILL.md"

    # Copy assets (industry templates) if they exist
    if [ -d "$skill_path/assets" ]; then
        mkdir -p "$target_dir/assets"
        cp "$skill_path/assets/"*.md "$target_dir/assets/"
    fi
done

# Copy agents
echo "Installing subagents..."
cp "$TMP_DIR/claude-ads/agents/"*.md "$AGENT_DIR/"

# Copy scripts (optional Python tools)
if [ -d "$TMP_DIR/claude-ads/scripts" ]; then
    echo "Installing Python scripts..."
    SCRIPTS_DIR="$SKILL_DIR/scripts"
    mkdir -p "$SCRIPTS_DIR"
    cp "$TMP_DIR/claude-ads/scripts/"*.py "$SCRIPTS_DIR/"
    cp "$TMP_DIR/claude-ads/requirements.txt" "$SKILL_DIR/requirements.txt"
fi

# Install Python dependencies (landing page analysis, image validation)
echo ""
echo "Installing Python dependencies..."
if pip install -q -r "$SKILL_DIR/requirements.txt" 2>/dev/null; then
    echo "  OK Python dependencies installed"
else
    echo "  Warning: pip install failed. Run manually: pip install -r $SKILL_DIR/requirements.txt"
fi

# Check for banana-claude (image generation provider)
echo ""
BANANA_PATH="$HOME/.claude/skills/banana/SKILL.md"
if [ -f "$BANANA_PATH" ]; then
    echo "  OK banana-claude detected (image generation ready)"
else
    echo "  Warning: banana-claude not installed. Image generation requires it."
    echo "    Install: https://github.com/AgriciDaniel/banana-claude"
    echo "    Then run: /banana setup (to configure API key)"
fi

echo ""
echo "Claude Ads installed successfully!"
echo ""
echo "  Installed:"
echo "    - 1 main skill (ads orchestrator)"
echo "    - 19 sub-skills (platform + functional + creative)"
echo "    - 10 agents (6 audit + 4 creative)"
echo "    - 25 reference files"
echo "    - 12 industry templates"
echo ""
echo "Usage:"
echo "  1. Start Claude Code:  claude"
echo "  2. Run commands:       /ads audit"
echo "                         /ads plan saas"
echo "                         /ads google"
