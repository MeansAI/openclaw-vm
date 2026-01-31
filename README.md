# OpenClaw VM Setup

Quick setup script for macOS VMs running OpenClaw.

## Usage

```bash
curl -fsSL https://raw.githubusercontent.com/MeansAI/openclaw-vm/main/setup.sh | bash
```

Or download and run:

```bash
./setup.sh
```

## What it does

1. Installs Homebrew, Node.js
2. Installs OpenClaw globally
3. Creates workspace at ~/.openclaw/workspace
4. Sets up AGENTS.md, SOUL.md, USER.md templates
5. Installs cloudflared for tunnel support
6. Creates launchd plist for auto-start

## After Setup

1. Edit `~/.openclaw/config.yaml` with your API keys
2. Edit `~/.openclaw/workspace/USER.md` with your info
3. Start: `openclaw gateway start`

## Cloudflare Tunnel

```bash
cloudflared tunnel login
cloudflared tunnel create openclaw
cloudflared tunnel route dns openclaw your-subdomain.example.com
```
