# LocalToolFinder (`name`) v1.0.0

A fast, zero-dependency CLI tool to discover all tools installed on your system by **name** or **description**, with automatic OS detection and a single-script installer.

- **Command:** `name`
- **Version:** `1.0.0`
- **Owner:** [Prekarshamaxx123](https://github.com/Prekarshamaxx123)

---

## Features

- **Auto OS & Package Manager Detection** — Automatically detects your OS and queries the native package database.
- **Unified Multi-Source Search** — Searches across:
  - Installed OS packages (`pacman`, `dpkg`, `rpm`, `apk`, `brew`)
  - Manual pages (`apropos` / `man-db`)
  - `$PATH` executables & local scripts
- **Smart Deduplication & Highlighting** — Merges duplicate entries across sources and highlights matched keywords in both names and descriptions.
- **Full Tool Inspection (`-f` / `--full`)** — Displays full descriptions, versions, categories/groups, project URLs, binary paths, and provided commands.
- **System Tools Mode (`-s` / `--system`)** — Includes system-level utilities, daemons, libraries, and admin man sections.
- **Interactive Fuzzy Search (`-i` / `--interactive`)** — Live-filter results using `fzf`.
- **Script-Friendly (`--json`)** — Clean JSON output for automation and piping.
- **Single-Script Auto Installer** — Installs `name`, auto-installs missing helpers (`python3`, `man-db`, `fzf`), and adds `~/.local/bin` to your shell `PATH`.

---

## Supported Platforms

| OS / Distribution | Package Manager |
| :--- | :--- |
| Arch, Omarchy, BlackArch, Manjaro, EndeavourOS | `pacman` |
| Debian, Ubuntu, Kali, Parrot, Linux Mint, Pop!_OS | `dpkg` / `apt` |
| Fedora, RHEL, Rocky, Alma, openSUSE | `rpm` / `dnf` / `zypper` |
| Alpine Linux | `apk` |
| macOS | `brew` |

---

## Installation

### Option 1: One-Line Install via `pip` / `pipx`
```bash
pip install git+https://github.com/Prekarshamaxx123/LocalToolFinder.git
```
*(Or with `pipx` on Arch/Ubuntu/Debian:)*
```bash
pipx install git+https://github.com/Prekarshamaxx123/LocalToolFinder.git
```

### Option 2: One-Line Auto-OS Installer (`curl`)
Automatically detects your OS, installs helper dependencies (`python3`, `man-db`, `fzf`), installs `name`, and configures your shell `PATH`:
```bash
curl -fsSL https://raw.githubusercontent.com/Prekarshamaxx123/LocalToolFinder/main/install.sh | bash
```

### Option 3: Manual Clone
```bash
git clone https://github.com/Prekarshamaxx123/LocalToolFinder.git
cd LocalToolFinder
chmod +x install.sh
./install.sh
```

---

## Usage

```bash
name [OPTIONS] <query...>
```

### Options

| Flag | Long Flag | Description |
| :--- | :--- | :--- |
| `-f` | `--full` | Show full description, version, category, URL, path & commands |
| `-s` | `--system` | Include system-level tools, daemons & libraries |
| `-p` | `--pkg` | Search OS package manager tools only |
| `-m` | `--man` | Search `man` pages (`apropos`) only |
| `-b` | `--bin` | Search executables in `$PATH` only |
| `-e` | `--exact` | Exact tool name match (case-insensitive) |
| `-i` | `--interactive` | Open interactive fuzzy search with `fzf` |
| `-n` | `--limit <N>` | Limit maximum number of results |
| | `--json` | Output results as JSON |
| | `--no-color` | Disable colored output |
| `-v` | `--version` | Show version and owner info |
| `-h` | `--help` | Show help message |

### Examples

```bash
# Search tools by name or description
name xss

# Show full details (version, URL, commands, full description)
name -f xss

# Include system tools & daemons
name -s network

# Multi-word search
name web scanner

# Interactive fuzzy finder
name -i scanner

# JSON output (limit 5)
name --json -n 5 xss
```
