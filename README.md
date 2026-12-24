# dotfiles

Personal configuration for **Arch Linux** and **CachyOS** (KDE Plasma), managed with [GNU Stow](https://www.gnu.org/software/stow/). The goal is the same setup on every machine: change something once, `git pull` everywhere else.

The easiest way to install everything (packages, flatpaks, dotfiles, tmux plugins) is the companion repo [supplement-arch](https://github.com/frankenfr/supplement-arch), which clones this repo and links it for you.

## What's inside

Each top-level folder is a Stow package. Its contents mirror the layout of your home directory.

| Package | Links to | Description |
|---------|----------|-------------|
| `fish` | `~/.config/fish/` | fish shell config and custom functions |
| `starship` | `~/.config/starship.toml` | starship prompt |
| `ghostty` | `~/.config/ghostty/config.ghostty` | ghostty terminal |
| `alacritty` | `~/.config/alacritty.toml`, `~/.config/alacritty/themes/` | alacritty terminal and its Catppuccin Mocha theme |
| `tmux` | `~/.tmux.conf` | tmux config; plugins managed by [TPM](https://github.com/tmux-plugins/tpm) |
| `nvim` | `~/.config/nvim/` | Neovim config using [lazy.nvim](https://github.com/folke/lazy.nvim); plugin versions pinned in `lazy-lock.json` |
| `yazi` | `~/.config/yazi/` | yazi file manager |
| `git` | `~/.gitconfig` | git settings (GitHub noreply address) |
| `gnupg` | `~/.gnupg/` | `gpg.conf` and `gpg-agent.conf`, no keys |
| `fontconfig` | `~/.config/fontconfig/fonts.conf` | font fallback and rendering |
| `asciinema` | `~/.config/asciinema/config.toml` | asciinema recorder settings |

Other files:

- `docs/tmux-cheatsheet.md`: key bindings of the tmux setup
- `.githooks/pre-commit`: runs [gitleaks](https://github.com/gitleaks/gitleaks) before each commit to block accidentally committed secrets
- `fish/.stow-local-ignore`: files in the `fish` package that Stow never links

Neovim 0.11 or newer is expected, because the config uses `vim.diagnostic.jump`.

## Installation

### Recommended: with supplement-arch

```bash
git clone https://github.com/frankenfr/supplement-arch.git ~/supplement-arch
cd ~/supplement-arch
./run.sh 2>&1 | tee ~/install.log
./dotfiles-setup.sh
./install-tpm.sh
```

### Manual

Requirements: `git` and `stow`. For the tools these configs expect, see `packages.conf` in supplement-arch.

```bash
git clone https://github.com/frankenfr/dotfiles ~/dotfiles
cd ~/dotfiles

# gpg complains if ~/.gnupg is not mode 700, so create it first
mkdir -p ~/.gnupg && chmod 700 ~/.gnupg

# link the packages you want
stow --no-folding -v fish git nvim tmux gnupg fontconfig ghostty alacritty starship yazi asciinema

# activate the pre-commit hook
git config core.hooksPath .githooks
```

Always use `--no-folding`. Stow then links individual files and leaves directories as real directories, so programs that write into `~/.config/<app>/` (caches, state, plugin data) don't end up writing into this repo.

To unlink a package again:

```bash
cd ~/dotfiles
stow -D fish
```

### Existing files and conflicts

Stow refuses to overwrite real files. A common case is **CachyOS**, which ships its own `~/.config/fish/config.fish`. Move the file away and stow again:

```bash
mkdir -p ~/fish-backup
mv ~/.config/fish/config.fish ~/fish-backup/config.fish.stub
cd ~/dotfiles
stow --no-folding -v fish
```

`supplement-arch/dotfiles-setup.sh` does this backup automatically.

### Using these dotfiles yourself

Change the name, email and signing key in `git/.gitconfig` before you link the `git` package, or leave that package out. Otherwise your commits carry my name, and they fail because they are signed with a key you don't have.

## First start

[![First start of fish, Neovim and tmux](docs/demo/dotfiles-first-start.gif)](https://asciinema.org/a/1WYjYH5I8gYMI2OX)

*Click the animation to open the interactive player.*

**fish:** open a new session with `exec fish`. The config loads the CachyOS-specific file only when it exists, so the same config works on plain Arch.

**tmux:** install the plugins with TPM, either through `supplement-arch/install-tpm.sh` or manually:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins
```

The prefix key is defined in `tmux/.tmux.conf` and documented at the top of the [tmux cheatsheet](docs/tmux-cheatsheet.md). It is written in only these two places, so changing it later stays a small edit.

**Neovim:** start `nvim` once and wait until Lazy finishes installing plugins. Quit and start it again. Then verify:

```bash
nvim --headless "+checkhealth" "+w! /tmp/checkhealth.txt" +qa
grep -nE 'ERROR|WARNING' /tmp/checkhealth.txt
```

Optional tools such as `luarocks` or `pynvim` can show up as warnings. Errors need a closer look.

The config enables the `yamlls`, `ansiblels` and `marksman` language servers but does not install them. Install `yaml-language-server`, `ansible-language-server` (AUR) and `marksman` if you want them.

## Personal and per-machine files (not in this repo)

Some settings stay out of version control. The configs load these files when they exist and skip them silently otherwise:

| File | Used for |
|------|----------|
| `~/.config/fish/secrets.fish` | tokens and other secrets; also a good place for `ASCIINEMA_SERVER_URL` if you run your own asciinema server, and for `local_dns` and `vpn_dns`, the DNS servers offered by `mydig2` |
| `~/.tmux.local.conf` | extra tmux bindings or a different prefix on one machine (read at the end of `tmux.conf`) |
| `~/.config/nvim/lua/local.lua` | extra Neovim settings (loaded with `pcall(require, "local")` at the end of `init.lua`) |

Create them by hand. They are listed in `.gitignore`.

## Keeping machines in sync

Because Stow links files instead of copying them, an update is:

```bash
cd ~/dotfiles
git pull
tmux source-file ~/.tmux.conf        # reload tmux (or prefix + r)
```

Restow only when files were added or moved: `stow --no-folding -R -v <package>`.

**Upgrading from the old nvim layout.** Earlier versions of this repo linked Neovim to `~/.config/init.lua` and `~/.config/lua`, which Neovim never reads. If those two links exist on a machine, remove them and restow:

```bash
rm ~/.config/init.lua ~/.config/lua
cd ~/dotfiles && git pull
stow --no-folding -R -v nvim
```

## Secrets and safety

- A gitleaks pre-commit hook lives in `.githooks/`. It only runs once activated with `git config core.hooksPath .githooks` (the setup script does this). Git does not share hooks through `git clone`, so activate it on each new machine.
- The `gnupg` package contains configuration only. **No private keys are stored in this repo**, and none should ever be added.
- Commits use the GitHub noreply address, so no personal email address appears in the history.

## Notes

- **vim-tpipeline is disabled.** It hard-codes a fill character that Neovim 0.13 rejects (`Invalid 'fillchar'`), which floods Neovim with errors inside tmux. lualine and the tmux status bar work independently.
- Third-party files keep their own licenses:
  - `starship.toml`: adapted from [Omarchy](https://github.com/basecamp/omarchy), MIT, see [THIRD-PARTY-LICENSES.md](THIRD-PARTY-LICENSES.md)
  - yazi plugins (`compress`, `git`, `mount`) and the `catppuccin-mocha` flavor: MIT, see the `LICENSE` files next to them
  - `catppuccin_mocha.toml` for alacritty: from [alacritty-theme](https://github.com/alacritty/alacritty-theme), Apache-2.0, see the `LICENSE` file next to it
  - the `rg` and `copilot` fish completions: generated by those tools

## Tested on

- Arch Linux (KDE Plasma)
- CachyOS (KDE Plasma)

## License

[MIT](LICENSE), except for the third-party files listed under [Notes](#notes).
