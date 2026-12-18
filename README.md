# dotfiles

Personal configuration for **Arch Linux** and **CachyOS** (KDE Plasma), managed with [GNU Stow](https://www.gnu.org/software/stow/).

The easiest way to install everything (packages, flatpaks, dotfiles, tmux plugins) is with the companion repo [supplement-arch](<!-- TODO: link to supplement-arch repo -->), which clones this repo and links it for you.

<!-- TODO: add a screenshot of the desktop / terminal here -->
![Desktop with ghostty, tmux and Neovim](docs/images/desktop.png)

## What's inside  

Each top-level folder is a Stow package. Its contents mirror the layout of your home directory.

| Package | Links to | Description |
|---------|----------|-------------|
| `fish` | `~/.config/fish/` | fish shell config and custom functions |
| `starship` | `~/.config/starship.toml` | starship prompt |
| `ghostty` | `~/.config/ghostty/config.ghostty` | ghostty terminal |
| `tmux` | `~/.tmux.conf` | tmux config, plugins managed by [TPM](https://github.com/tmux-plugins/tpm) |
| `nvim` | `~/.config/nvim/` | Neovim config using [lazy.nvim](https://github.com/folke/lazy.nvim); plugin versions pinned in `lazy-lock.json` |
| `yazi` | `~/.config/yazi/` | yazi file manager |
| `git` | `~/.gitconfig` | git settings |
| `gnupg` | `~/.gnupg/` | `gpg.conf` and `gpg-agent.conf` (no keys) |
| `fontconfig` | `~/.config/fonts.conf` | font fallback and rendering settings |
| `alacritty` | `~/.config/alacritty/` | alacritty terminal and themes |
| `asciinema` | `~/.config/asciinema/` | asciinema recorder settings |

Other files at the repo root:

- `.githooks/pre-commit`: runs [gitleaks](https://github.com/gitleaks/gitleaks) before each commit to block accidentally committed secrets
- `.stow-local-ignore`: files Stow should never link (such as the README)

<!-- TODO: add short notes on your main setup: theme, font (JetBrains Mono Nerd Font), keybindings you rely on -->

## Installation

### Recommended: with supplement-arch

```bash
git clone <supplement-arch-url> ~/supplement-arch
cd ~/supplement-arch
./run.sh 2>&1 | tee ~/install.log
./dotfiles-setup.sh
./install-tpm.sh
```

### Manual

Requirements: `git` and `stow`. For the tools these configs expect, see the package list in supplement-arch (`packages.conf`).

```bash
git clone https://github.com/frankenfr/dotfiles ~/dotfiles
cd ~/dotfiles

# gpg complains if ~/.gnupg is not 700, so create it first
mkdir -p ~/.gnupg && chmod 700 ~/.gnupg

# link the packages you want
stow --no-folding -v fish git nvim tmux gnupg fontconfig ghostty starship yazi

# activate the pre-commit hook
git config core.hooksPath .githooks
```

Always use `--no-folding`. Stow then links individual files and leaves directories as real directories, so programs that write into `~/.config/<app>/` (caches, state, plugin data) don't end up writing into this repo.

To remove a package again:

```bash
cd ~/dotfiles
stow -D fish
```

### Existing files and conflicts

Stow refuses to overwrite real files. A common case is on **CachyOS**, which ships its own `~/.config/fish/config.fish`. Move the file away and stow again:

```bash
mkdir -p ~/fish-backup
mv ~/.config/fish/config.fish ~/fish-backup/config.fish.stub
cd ~/dotfiles
stow --no-folding -v fish
```

`supplement-arch/dotfiles-setup.sh` does this backup automatically.

## First start

**fish:** open a new session with `exec fish`. The config loads the CachyOS-specific file only when it exists, so the same config works on plain Arch.

**tmux:** install the plugins with TPM, either through `supplement-arch/install-tpm.sh` or manually:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins
```

See the [tmux cheatsheet](https://github.com/frankenfr/dotfiles/tree/main/docs/tmux-cheatsheet.md).

**Neovim:** start `nvim` once and wait until Lazy and Mason finish installing plugins and language servers. Quit and start it again. Then verify:

```bash
nvim --headless "+checkhealth" "+w! /tmp/checkhealth.txt" +qa
grep -nE 'ERROR|WARNING' /tmp/checkhealth.txt
```

No output means no errors or warnings.


## Secrets and safety

- A gitleaks pre-commit hook lives in `.githooks/`. It only runs once you activate it with `git config core.hooksPath .githooks` (the setup script does this).
- The `gnupg` package contains only configuration. **No private keys are stored in this repo**, and none should ever be added.
- Hooks are not shared by `git clone` automatically, so re-run the `core.hooksPath` command on each new machine.

## Updating

```bash
cd ~/dotfiles
git pull
stow --no-folding -R -v fish nvim tmux    # restow what changed
```

New files in an already stowed package need a restow (`-R`) to get linked.

## Tested on

- Arch Linux (KDE )
- CachyOS (KDE Plasma)

## License

<!--  MIT -->
