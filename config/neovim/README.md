# NeoVim Config

This repository contains my NeoVim configuration files.

On the welcome screen, press `Enter` or `e` for an empty buffer, `i` to start
typing, or `Space f f` to find files. See [keymaps.lua](lua/core/keymaps.lua)
or run `:Telescope keymaps` for more.

## Phosphor

The default [colorscheme](colors/phosphor.lua) uses Terminal.app's Homebrew
green on black. Each palette entry pairs an RGB value with a 256-color
fallback. Neovim detects which to use. Run `:colorscheme onedark_dark` to
compare, then `:colorscheme phosphor` to switch back.

## Setup

1. Run `./install.sh --profile editor` from the dotfiles repository.
2. Start `nvim`. Lazy.nvim installs the pinned plugins on first launch.

The shell bootstrap sets `NVIM_APPNAME=neovim`, so this configuration is linked
at `~/.config/neovim` rather than Neovim's default `~/.config/nvim` path.
