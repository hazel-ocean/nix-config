{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../programs/claude
    ../../programs/claude/shared
    ../../programs/claude/darwin.nix
    ../../programs/rust-dev.nix
    ../../programs/mise.nix
  ];

  home.packages = with pkgs; [
    moonlight-qt-latest
    # mcp-nixos # TODO: use flake from github repo
  ];

  # ruby@3.4 is keg-only, so Homebrew does not link it into /opt/homebrew/bin.
  home.sessionPath = [
    "/opt/homebrew/opt/ruby@3.4/bin"
    "/opt/homebrew/lib/ruby/gems/3.4.0/bin"
  ];

  programs.claude-code.enable = true;
  local.claude.persona = "girlboss";
  local.claude.beadsFromHomebrew = true;

  # pueued daemon (launchd agent) backing the nushell `task` overlay.
  services.pueue.enable = true;

  home.activation.makeSymbolicLinks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ln -fsn $VERBOSE_ARG \
      ~/.config/nix-config/host/espeon/scripts \
      ~/.local/scripts

    run ln -fsn $VERBOSE_ARG \
      ~/.config/nix-config/programs/ghostty/config \
      ~/.config/ghostty
  '';

  # Ghostty's Cmd+, hands the config to LaunchServices as text. Zed declares
  # only these three text UTIs, so duti rejects anything broader.
  home.activation.setDefaultEditor = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.duti}/bin/duti -s dev.zed.Zed public.plain-text all
    run ${pkgs.duti}/bin/duti -s dev.zed.Zed public.text all
    run ${pkgs.duti}/bin/duti -s dev.zed.Zed public.utf8-plain-text all
  '';

  local.nushell.workspaceExtraDirs = [ "${config.home.homeDirectory}/.config/nix-config" ];
}
