# Claude Code Sandbox for Mac (Apple Container)

Run [Claude Code](https://claude.ai/download) with `--dangerously-skip-permissions` inside an isolated Apple Container micro-VM on Apple Silicon. No Docker daemon eating RAM, sub-second startup. Drops you straight into interactive Claude.

Your project files are bind-mounted into the container — Claude can read and write them, but everything else on your Mac is invisible.

## What this does

- Builds a lightweight Debian container image with Claude Code pre-installed
- Launches Claude Code in `--dangerously-skip-permissions` mode inside the container — no permission prompts (but note that claude might still ask for confirmation sometimes, so specify this in your prompt).
- The container is **persistent** — auth tokens, installed tools, and caches survive between sessions
- Your current directory is mounted at `/workspace` (read/write), so Claude works on your real files

### What Claude can access inside the sandbox

| Host path | Container path | Access |
|-----------|---------------|--------|
| Current directory (where you run the sandbox) | `/workspace` | read/write |
| `~/.claude` | `/home/node/.claude` | read/write |
| `~/Downloads` | `/home/node/Downloads` | read-only |
| Internet | — | full |

Everything else on your Mac is invisible to the container.

## Requirements

- **Apple Silicon Mac** (M1/M2/M3/M4)
- **macOS 26 (Tahoe)** or later
- [**Apple Container**](https://github.com/apple/container) — Apple's lightweight container runtime for macOS

## Setup

### 1. Install Apple Container

Download the latest `.pkg` from [github.com/apple/container/releases](https://github.com/apple/container/releases) and double-click to install. Then:

```bash
container system start
```

It will prompt to install the default kernel — say yes.

### 2. Clone this repo

```bash
git clone https://github.com/do-me/claude-sandbox-mac.git
cd claude-sandbox-mac
```

### 3. Build the image

```bash
./build.sh
```

This builds the `claude-sandbox` image (~1 min). Re-run whenever you want to update the Claude CLI inside the sandbox.

### 4. (Optional) Add a shell alias

Add this to your `~/.zshrc` for quick access:

```bash
alias dev='/path/to/claude-sandbox-mac/sandbox.sh'
```

Then from any project directory:

```bash
dev
```

## Usage

`cd` into any project, then run:

```bash
/path/to/claude-sandbox-mac/sandbox.sh
```

Or if you set up the alias:

```bash
dev
```

You land in interactive Claude with full permissions inside the sandbox.

### Resume a previous conversation

```bash
dev --resume
```

### How persistence works

The container is **persistent** — it keeps running (or stays stopped) between sessions:

- Auth tokens survive between sessions (no re-login)
- Tools you `apt install` inside the container persist
- Any in-container state (caches, temp files) stays

Your project files and Claude config live on bind mounts (your Mac's filesystem), so they're always in sync.

### Starting fresh

To nuke the container and start clean:

```bash
./reset.sh
```

Next run of `sandbox.sh` creates a fresh one. Your project files and `~/.claude` are untouched.

### After rebuilding the image

If you re-run `build.sh` to update the Claude CLI, reset the container to pick up the new image:

```bash
./build.sh
./reset.sh
dev
```

## Caveats

- **Apple Silicon only** — Apple Container does not run on Intel Macs.
- **macOS 26+ required** — Apple Container requires macOS Tahoe. It will not work on older macOS versions.
- **`--dangerously-skip-permissions` is on** — Claude can run arbitrary commands, install packages, make network requests, and modify any file in `/workspace` without asking. The container provides isolation from the rest of your Mac, but Claude has full control inside it.
- **Bind mount = real files** — Changes Claude makes in `/workspace` are changes to your actual project files on disk. The sandbox isolates the *system*, not your mounted directories.
- **Container resources are capped** — Default is 2 CPUs and 4 GB RAM. Edit `sandbox.sh` if you need more.
- **Single workspace per session** — The container mounts `$(pwd)` at creation time. To work on a different project, you either `reset.sh` and re-run, or `exec` into the running container pointing at a new directory.
- **No GUI/display** — The container is headless. Claude can't open browsers or GUI apps.
- **API key handling** — If you use an API key instead of a subscription, export it before running:
  ```bash
  export ANTHROPIC_API_KEY="sk-ant-..."
  dev
  ```

## Troubleshooting

**`container: command not found`** — Install Apple Container (step 1) or restart your terminal.

**`container system start` needed** — The Apple Container service must be running. It persists across reboots, but if you see connection errors, run `container system start` again. `sandbox.sh` does this automatically.

**Authentication** — If you use Claude with a subscription (not API key), your auth token lives in `~/.claude` which is mounted into the container. If auth fails, run `claude` on your host once to re-authenticate, then retry.

## License

MIT
