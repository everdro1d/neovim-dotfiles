# Use bash with strict error handling for all recipes
set shell := ["bash", "-euo", "pipefail", "-c"]

[private]
default:
    @just --list --unsorted

# --- Development & Execution ---

[group('dev')]
run *args:
    XDG_CONFIG_HOME="/home/everdro1d/project" NVIM_APPNAME="neovim-dotfiles" nvim -- {{args}}
