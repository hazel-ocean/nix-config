set shell := ["nu", "-c"]

z_session := "nix-config"

_default:
    @clear; just --list --unsorted

# Start a Zellij session to make quick edits
edit: && _cleanup
    @zellij \
          --config-dir=($"($env.HOME)/.config/zellij") \
          --layout=zellij-layout.kdl \
        attach {{ z_session }} \
          --force-run-commands \
          --create

alias switch := apply

# Applies the host's config
apply:
    @just $"_switch_(hostname)"

# Creates a new boot entry for the host's config
boot:
    @just $"_boot_(hostname)"

dev *recipe:
    nix develop --command just {{ recipe }}

# Update flake.lock
update:
    @with-env { NIX_CONFIG: $"access-tokens = github.com=(gh auth token | str trim)" } { nix flake update }

# Download and start a NixOS builder container
darwin-builder:
    nix run nixpkgs#darwin.builder

# Upgrade installed Homebrew formulas
brew-upgrade:
    brew update --force
    brew upgrade --greedy-latest

_theme host=`hostname`:
    @hx --config ./programs/helix/basic-config.toml \
        --hsplit \
        ./host/{{ host }}/configuration.nix \
        ./host/{{ host }}/theme.nix:3:14

# Rebuilds on file changes, debouncing bursts and restarting on interrupting edits
watch:
    @sudo --validate
    @watchexec \
        --postpone \
        --restart \
        --debounce=500ms \
        --clear \
        --ignore='programs/zed/config/**' \
        --ignore='host/*/scripts/**' \
        --ignore='justfile' \
      -- 'sudo --reset-timestamp; just apply; echo Done'

_cleanup:
    zellij delete-session {{ z_session }}

# launchd caps root at 256 open files, too few for the tarball cache to fetch a
# full update. darwin-rebuild resolves before sudo, so shell.sh's copy works on
# a fresh install.
_switch_pigeon:
    sudo sh -c $"ulimit -n 65536 && '((which darwin-rebuild).0.path)' switch --flake .#pigeon"

_switch_espeon:
    sudo sh -c $"ulimit -n 65536 && '((which darwin-rebuild).0.path)' switch --flake .#espeon"

# Builds as the user, so private inputs fetch with the user's SSH agent.
_switch_korriban:
    @sudo --validate
    nixos-rebuild switch --sudo --flake .#korriban

_boot_korriban:
    @sudo --validate
    nixos-rebuild boot --sudo --flake .#korriban
