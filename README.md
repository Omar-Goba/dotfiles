<!-- ░▒▓█ BANNER █▓▒░ -->
<p align="center">
  <a href="https://github.com/Omar-Goba/dotfiles">
    <img src="https://capsule-render.vercel.app/api?type=waving&color=0:0f0c29,50:302b63,100:24243e&height=220&section=header&text=dotfiles&fontSize=90&fontColor=ffffff&fontAlignY=38&desc=minimal%20config%20•%20maximum%20velocity&descSize=18&descAlignY=62&animation=fadeIn" alt="banner"/>
  </a>
</p>

<!-- ░▒▓█ TYPING HERO █▓▒░ -->
<p align="center">
  <a href="https://git.io/typing-svg">
    <img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=700&size=22&duration=2800&pause=700&color=8B5CF6&center=true&vCenter=true&multiline=true&width=720&height=80&lines=%3E+cd+~%2Fdotfiles+%26%26+source+shell%2Fcore.zsh;%3E+startup+0.08s+%E2%80%A2+zero+ceremony+%E2%80%A2+pure+muscle+memory" alt="typing" />
  </a>
</p>

<!-- ░▒▓█ BADGE WALL █▓▒░ -->
<p align="center">
  <img src="https://img.shields.io/badge/shell-zsh-0b0f14?style=for-the-badge&logo=gnu-bash&logoColor=F7DF1E" />
  <img src="https://img.shields.io/badge/editor-neovim-0b0f14?style=for-the-badge&logo=neovim&logoColor=57A143" />
  <img src="https://img.shields.io/badge/multiplexer-tmux-0b0f14?style=for-the-badge&logo=tmux&logoColor=1BB91F" />
  <img src="https://img.shields.io/badge/vcs-git-0b0f14?style=for-the-badge&logo=git&logoColor=F05032" />
  <img src="https://img.shields.io/badge/cli-gh-0b0f14?style=for-the-badge&logo=github&logoColor=ffffff" />
  <img src="https://img.shields.io/badge/python-uv-0b0f14?style=for-the-badge&logo=python&logoColor=3776AB" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS-0b0f14?style=flat-square&logo=apple&logoColor=white" />
  <img src="https://img.shields.io/badge/platform-Linux-0b0f14?style=flat-square&logo=linux&logoColor=FCC624" />
  <img src="https://img.shields.io/badge/license-MIT-8B5CF6?style=flat-square" />
  <img src="https://img.shields.io/badge/startup-0.08s-22c55e?style=flat-square" />
  <img src="https://img.shields.io/badge/public--safe-yes-22c55e?style=flat-square" />
  <img src="https://img.shields.io/github/last-commit/Omar-Goba/dotfiles?style=flat-square&color=8B5CF6" />
  <img src="https://img.shields.io/github/stars/Omar-Goba/dotfiles?style=flat-square&color=f5a623" />
</p>

<p align="center">
  <sub><em>terminals are a feeling. this repo is the feeling.</em></sub>
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/catppuccin/catppuccin/main/assets/palette/macchiato.png" width="520" alt="palette"/>
</p>

---

## ◆ the arsenal

<table align="center">
  <tr>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/bash/bash-original.svg" width="46"/><br/><sub><b>zsh</b></sub></td>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/neovim/neovim-original.svg" width="46"/><br/><sub><b>neovim</b></sub></td>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/tmux/tmux-original.svg" width="46"/><br/><sub><b>tmux</b></sub></td>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/git/git-original.svg" width="46"/><br/><sub><b>git</b></sub></td>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/github/github-original.svg" width="46"/><br/><sub><b>gh</b></sub></td>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/python/python-original.svg" width="46"/><br/><sub><b>uv</b></sub></td>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/linux/linux-original.svg" width="46"/><br/><sub><b>btop</b></sub></td>
    <td align="center" width="110"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/apple/apple-original.svg" width="46"/><br/><sub><b>fastfetch</b></sub></td>
  </tr>
</table>

---

## ◆ neon map

```text
┌─ shell/   ── aliases · functions · prompt · startup flow
├─ config/  ── neovim · tmux · git · gh · btop · fastfetch · uv
├─ arcade/  ── optional Phosphor Arcade submodule
├─ vendors/ ── external helper scripts (fzf-git, …)
└─ notes/   ── personal ops notes & playbooks
```

<details>
<summary><b>◇ full tree</b></summary>

```text
.
├─ shell/
│  ├─ aliases.zsh
│  ├─ core.zsh
│  ├─ functions.zsh
│  ├─ git.zsh
│  ├─ prompt.zsh
│  └─ local.zsh        # untracked, machine-local
├─ config/
│  ├─ git/
│  ├─ gh/
│  ├─ neovim/
│  ├─ tmux/
│  ├─ btop/
│  ├─ fastfetch/
│  └─ uv/
├─ arcade/
├─ vendors/
│  └─ fzf-git/
└─ notes/
   ├─ new-tool-playbook.md
   ├─ git-MU-auth.md
   └─ …
```
</details>

---

## ◆ launch sequence

<table>
<tr><td>

```bash
git clone https://github.com/Omar-Goba/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh
```

</td></tr>
</table>

The installer supports macOS with Homebrew and Debian-family Linux with `apt`. It
shows the selected profiles and packages before making changes, backs up existing
files under `~/.dotfiles-backups/`, and only manages its marked block in `.zshrc`.

```bash
# inspect the complete plan without changing anything
./install.sh --dry-run

# install only selected bundles
./install.sh --profile core,editor

# configuration links only
./install.sh --no-packages

# verify or restore a recorded backup
./install.sh --doctor
./install.sh --restore ~/.dotfiles-backups/<timestamp>

# install the pinned editor and restore the locked plugin versions
./install.sh --profile editor --setup-editor
```

Profiles are `core` (zsh, Git, search/navigation), `editor` (Neovim), `terminal`
(tmux and terminal tools), `writing` (Pandoc and XeLaTeX), `agents` (Pi) and `arcade` (games). If
[Gum](https://github.com/charmbracelet/gum) is already installed, the profile
picker and confirmation use its interactive UI; otherwise the installer falls
back to a plain terminal prompt.

### pinned Neovim

The editor profile reads `config/neovim/.nvim-version` and verifies the official
Linux or macOS archive against `config/neovim/nvim.sha256`. Both x86_64 and
arm64 are supported. It reuses matching installations in `~/.local/opt` and
links `~/.local/bin/nvim` to the selected version. Existing system packages
stay installed. Use `--no-packages` to skip installing the binary.

After pulling a new pin or plugin lockfile, run the following in the repo.

```bash
./install.sh --profile editor --setup-editor
exec zsh
```

Run `./install.sh --doctor` in the new shell to check the active version,
executable path, config link and lockfile. The optional `--setup-editor` step
runs `:Lazy restore` against `config/neovim/lazy-lock.json`.

To upgrade, change `.nvim-version` and copy the four archive SHA-256 digests
from the matching [Neovim release](https://github.com/neovim/neovim/releases)
into `nvim.sha256`. Reinstall and check startup, LSP and `Space f f` before
committing both files with any intentional plugin lockfile changes. To roll
back, restore those files from a known working commit and rerun the same command.

### coding agents

[Omar-Goba/agents](https://github.com/Omar-Goba/agents) is an independent project pinned here as a submodule. With Git, Node.js 22.19+ and npm installed, run the following to set up Pi without changing your shell, editor or terminal.

```sh
./install.sh --profile agents --dry-run
./install.sh --profile agents
./install.sh --profile agents --doctor
```

The installer initializes the submodule if missing and leaves an existing checkout on its current revision. Standard profiles skip Pi unless you select `agents` or `all`. Use `--no-packages` to skip npm. A dry run never downloads the submodule.

Pi keeps its real home directory. See the [standalone guide](https://github.com/Omar-Goba/agents#readme) for existing Git checkouts, local settings and backups. Undo an agent installation with `./agents/install.sh --restore ~/.agents-backups/pi-XXXXXX`.

To develop extensions, work on a branch inside `agents/`. Push the child commit first. When ready to update the pinned version, stage `agents` and commit in dotfiles. To return a clean checkout to the recorded revision, run `git submodule update --init -- agents`.

### optional arcade

[Phosphor Arcade](https://github.com/Omar-Goba/phosphor-arcade) is pinned at
`arcade/`. Default and terminal installs skip it. Even a recursive clone leaves
the shortcut disabled. Select `arcade` or `all` to opt in.

```bash
./install.sh --profile arcade
./install.sh --profile arcade --doctor
```

The standalone profile needs Git and Python 3.8+ with curses. It initializes a
missing checkout and creates one local link without changing shell or editor
settings. Use `--profile core,terminal,arcade` on a new machine to install the
tmux configuration too. Reload tmux with `Alt-Space r`, then use `Alt-Space A`.
For standalone play, run `python3 -B -m phosphor` inside `arcade/`.

To disable the shortcut, remove only the opt-in link and reload tmux. This
keeps the submodule and any local game development intact.

```bash
unlink "${XDG_DATA_HOME:-$HOME/.local/share}/tmux/phosphor-arcade"
```

### workspaces

Run `mux [query]` or press `Alt-Space P` in tmux. Live sessions show their
branch, pane count and starting directory. `*` marks the current session,
`+` another session and `-` a directory from zoxide or common project roots.
Press Enter to switch or create, Ctrl-N for a fresh session in the highlighted
directory, or Ctrl-W to pick one of its Git worktrees. Esc cancels.
Use `Alt-Space p` for the previous window and `Alt-Space n` for the next.

### tmux popups

Press `Alt-Space`, then a key. Popups start in the active pane's directory.

| Key | Popup |
| --- | --- |
| `H` | Search live tmux bindings by key, table or description. Enter or Esc closes the list without executing anything. |
| `P` | Workspaces |
| `A` | [Phosphor Arcade](#optional-arcade) when enabled |
| `g` | LazyGit |
| `d` | LazyDocker if installed, otherwise pick a container with fzf. Enter follows logs, Ctrl-E opens a shell. |
| `b` | btop |
| `f` | Find and preview files, then open the selection in Neovim |
| `N` | Shared scratchpad. Save with `:wq` to `$XDG_DATA_HOME/tmux/scratch.md` (defaults to `~/.local/share/tmux/scratch.md`). |

Use uppercase `D` to detach, `F` to find a window and
`B` to send the prefix. Reload the bindings with `Alt-Space r`.

### shell prompt

The two-line prompt shows local time, the last two path components and the
branch. Mint `↑` and amber `↓` count commits ahead of and behind the locally
known upstream. Zero counts disappear. The prompt never fetches or scans
changed files. SSH sessions show the host, Python environments appear in
violet, and commands taking at least two seconds show elapsed time.
The arrow turns red on failure. Run `zsh tests/prompt.zsh` to check Git states.

### copy the last command

At the next Zsh prompt, press the keys in sequence. Your current draft stays intact.

| Keys | Clipboard contents |
| --- | --- |
| `Ctrl-X` then `Ctrl-Y` | Previous command and its output |
| `Ctrl-X` then `Ctrl-O` | Output only |
| `Ctrl-X` then `c` | Command only, including outside tmux |

Output comes from the current tmux pane between two timestamped prompts. It includes stdout and stderr together as displayed. If the command has scrolled out of history, the clipboard stays unchanged. Nothing is rerun. Use `pbcopy` on macOS, `wl-copy` on Wayland or `xclip` on X11.

Run `./tests/copy-last.sh` to test the shortcuts with a temporary clipboard.

### verification

The repository includes an isolated-home smoke test for linking, repeat runs,
preserving an existing `.zshrc`, and restoring a collision backup:

```bash
./tests/install-smoke.sh
./tests/arcade-smoke.sh
./tests/nvim-install.sh
```

Run it on a clean macOS host and a clean Debian/Ubuntu host before a release;
then manually run `./install.sh`, `exec zsh`, `nvim`, and `tmux` for the
profiles you intend to publish.

> <sub>keep machine-specific bits in `shell/local.zsh` — already ignored, stays off the public record.</sub>

---

## ◆ design contract

<table align="center">
  <tr>
    <td align="center" width="180">
      <h3>⚡</h3>
      <b>speed</b><br/>
      <sub>over ceremony</sub>
    </td>
    <td align="center" width="180">
      <h3>◻</h3>
      <b>minimal</b><br/>
      <sub>over noisy</sub>
    </td>
    <td align="center" width="180">
      <h3>◎</h3>
      <b>legible</b><br/>
      <sub>over clever</sub>
    </td>
    <td align="center" width="180">
      <h3>✦</h3>
      <b>portable</b><br/>
      <sub>over host-locked</sub>
    </td>
  </tr>
</table>

---

## ◆ public-push safety

This repo is intended for public hosting. Secrets, keys, tokens and machine-private values never get committed.

```gitignore
.env
.env.*
*.pem
*.key
secrets*
shell/local.zsh
shell/secrets.env
```

<details>
<summary><b>◇ adding a new tool? follow the playbook</b></summary>

<br/>

See [`notes/new-tool-playbook.md`](notes/new-tool-playbook.md) — the canonical checklist for landing a new config into this repo cleanly (naming, placement, gitignore, wiring).
</details>

---

<p align="center">
  <img src="https://raw.githubusercontent.com/platane/snk/output/github-contribution-grid-snake-dark.svg" alt="snake" />
</p>

<p align="center">
  <sub>crafted with too much coffee ☕ &nbsp;·&nbsp; <b>MIT</b> licensed &nbsp;·&nbsp; © Omar Goba</sub>
</p>

<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:24243e,50:302b63,100:0f0c29&height=100&section=footer&animation=fadeIn" alt="footer"/>
</p>
