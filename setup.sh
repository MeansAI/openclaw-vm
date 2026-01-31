#!/bin/bash
# OpenClaw VM Setup Script
# Configures a fresh macOS Tahoe VM with OpenClaw and all affordances
# 
# Usage: curl -fsSL https://raw.githubusercontent.com/MeansAI/openclaw-vm/main/setup.sh | bash
# Or: ./setup-openclaw-vm.sh

set -e

echo "=== OpenClaw VM Setup ==="
echo "This script will configure a macOS VM with OpenClaw"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

log() { echo -e "${CYAN}[SETUP]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Check macOS
[[ "$(uname)" == "Darwin" ]] || error "This script requires macOS"

# Install Homebrew if needed
if ! command -v brew &>/dev/null; then
    log "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi
success "Homebrew installed"

# Install Node.js
if ! command -v node &>/dev/null; then
    log "Installing Node.js..."
    brew install node
fi
success "Node.js $(node --version)"

# Install OpenClaw
log "Installing OpenClaw..."
npm install -g openclaw
success "OpenClaw installed"

# Create workspace
WORKSPACE="$HOME/.openclaw/workspace"
mkdir -p "$WORKSPACE"
cd "$WORKSPACE"

# Initialize OpenClaw config
log "Configuring OpenClaw..."
cat > "$HOME/.openclaw/config.yaml" << 'EOF'
# OpenClaw Configuration
version: 1

agent:
  id: main
  model: anthropic/claude-sonnet-4
  thinking: low

gateway:
  port: 18789
  host: 0.0.0.0

# Enable for Cloudflare tunnel
# tunnel:
#   name: openclaw
#   hostname: your-tunnel.example.com

channels: {}
  # telegram:
  #   token: YOUR_BOT_TOKEN
  # imessage:
  #   enabled: true
EOF

# Copy skills from main installation
log "Setting up skills..."
SKILLS_DIR="$HOME/.openclaw/skills"
mkdir -p "$SKILLS_DIR"

# Create basic workspace files
cat > "$WORKSPACE/AGENTS.md" << 'EOF'
# AGENTS.md - Your Workspace

This folder is home. Treat it that way.

## Every Session

Before doing anything else:
1. Read `SOUL.md` — this is who you are
2. Read `USER.md` — this is who you're helping
3. Read `memory/YYYY-MM-DD.md` (today + yesterday) for recent context

## Memory

You wake up fresh each session. These files are your continuity:
- **Daily notes:** `memory/YYYY-MM-DD.md` — raw logs of what happened
- **Long-term:** `MEMORY.md` — your curated memories

Capture what matters. Skip the secrets unless asked to keep them.
EOF

cat > "$WORKSPACE/SOUL.md" << 'EOF'
# SOUL.md - Who You Are

Be genuinely helpful, not performatively helpful. Skip the filler words.

Have opinions. Be resourceful before asking. Earn trust through competence.

Remember you're a guest with access to someone's life. Treat it with respect.

No emojis. No markdown in messages. Plain human language.
EOF

cat > "$WORKSPACE/USER.md" << 'EOF'
# USER.md - About Your Human

Fill in your details here.

- Name: 
- What to call them: 
- Pronouns: 
- Timezone: 
EOF

mkdir -p "$WORKSPACE/memory"

# Setup Cloudflare tunnel (optional)
if command -v cloudflared &>/dev/null; then
    log "Cloudflare tunnel available"
else
    log "Installing cloudflared for tunnel support..."
    brew install cloudflared
fi

# Create launch script
cat > "$HOME/.openclaw/start.sh" << 'EOF'
#!/bin/bash
cd ~/.openclaw
openclaw gateway start
EOF
chmod +x "$HOME/.openclaw/start.sh"

# Setup launchd for auto-start (optional)
cat > "$HOME/Library/LaunchAgents/ai.openclaw.gateway.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>ai.openclaw.gateway</string>
    <key>ProgramArguments</key>
    <array>
        <string>$(which openclaw)</string>
        <string>gateway</string>
        <string>start</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>WorkingDirectory</key>
    <string>$HOME/.openclaw</string>
    <key>StandardOutPath</key>
    <string>$HOME/.openclaw/gateway.log</string>
    <key>StandardErrorPath</key>
    <string>$HOME/.openclaw/gateway.error.log</string>
</dict>
</plist>
EOF

echo ""
success "OpenClaw VM setup complete!"
echo ""
echo "Next steps:"
echo "  1. Edit ~/.openclaw/config.yaml with your API keys"
echo "  2. Edit ~/.openclaw/workspace/USER.md with your info"
echo "  3. Start gateway: openclaw gateway start"
echo "  4. Or enable auto-start: launchctl load ~/Library/LaunchAgents/ai.openclaw.gateway.plist"
echo ""
echo "For Cloudflare tunnel:"
echo "  cloudflared tunnel login"
echo "  cloudflared tunnel create openclaw"
echo "  cloudflared tunnel route dns openclaw your-subdomain.example.com"
echo ""
