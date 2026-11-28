# dotfiles

Personal shell/prompt config, applied via [chezmoi](https://www.chezmoi.io).

Consumed automatically by [Coder](https://coder.com)'s
[dotfiles integration](https://coder.com/docs/user-guides/workspace-dotfiles): on workspace
start, Coder clones this repo and runs `install.sh`, which points chezmoi's source straight at
the clone (`chezmoi --source="$PWD" init --apply`) — no separate clone step.

## Contents

- `dot_zshrc.tmpl` → `~/.zshrc` — history options, aliases, prompt/tool init hooks (starship,
  zoxide, atuin, fzf). The `zsh-autosuggestions`/`zsh-syntax-highlighting` plugin sources are
  conditional on `$ZSH_AUTOSUGGESTIONS_SH`/`$ZSH_SYNTAX_HIGHLIGHTING_SH` — set by the
  [Coder workspace image](https://github.com/davisschenk/nixos-homelab/blob/master/modules/nixos/coder/workspace-image.nix)
  when those plugins come from Nix; unset (and skipped) elsewhere.
- `dot_config/starship.toml` → `~/.config/starship.toml` — starship's official
  ["Pure" preset](https://starship.rs/presets/pure-preset), verbatim.
- `dot_claude/settings.json` → `~/.claude/settings.json` — sets
  `permissions.defaultMode: bypassPermissions` so Claude Code always runs with
  `--dangerously-skip-permissions` semantics, matching how the Coder Tasks template already
  invokes it. **On a machine with a hand-maintained `~/.claude/settings.json` (e.g. one with its
  own `enabledPlugins`/marketplace config), chezmoi owns the whole file — applying this
  overwrites it, not merges.** Manual `chezmoi apply` prompts on conflict; the Coder dotfiles
  module's `--force` bootstrap does not.
- `dot_claude/skills/` → `~/.claude/skills/` — empty (kept via `.chezmoikeep`), for personal
  skills to be added here directly so they sync across machines. Distinct from
  plugin/marketplace-installed skills, which aren't dotfiles-managed.
- `dot_config/{hypr,waybar,kitty,mako,fuzzel}/` — Hyprland desktop ("alpine" palette, taken from
  the wallpaper Nix installs at `/etc/wallpaper.jpg`) for the `cypress` workstation
  ([nixos-homelab `hosts/cypress`](https://github.com/davisschenk/nixos-homelab/tree/master/hosts/cypress)).
  `.chezmoiignore` skips it wherever Hyprland isn't installed, so Coder workspaces never receive it.

Deliberately does **not** manage `~/.gitconfig` — in the Coder workspace, git identity is set
dynamically per workspace owner by the template itself.

## Manual use

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply davisschenk/dotfiles
```
