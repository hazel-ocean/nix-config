{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../programs/claude
    ../../programs/claude/shared/github.nix
    ../../programs/claude/shared/personal-projects
    ../../programs/lan-mouse.nix
    ../../services/shairport-sync.nix
    ./home-niri.nix
  ];

  local.nushell.workspaceExtraDirs = [ "${config.home.homeDirectory}/.config/nix-config" ];

  services.shairport-sync = {
    enable = true;
    name = "Korriban";
    bufferLength = 10;
  };

  programs.claude-code.enable = true;

  local.claude.obsidianVault = "${config.home.homeDirectory}/Obsidian/Personal/";

  programs.lan-mouse.enable = true;

  home.activation.makeSymbolicLinks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ln -fsn $VERBOSE_ARG \
      ~/.config/nix-config/programs/ghostty/config \
      ~/.config/ghostty
    run ln -fsn $VERBOSE_ARG \
      ~/.config/nix-config/host/korriban/ghostty.local \
      ~/.config/ghostty.local
    run ln -fsn $VERBOSE_ARG \
      ~/.config/nix-config/host/korriban/ghostty.moonshine \
      ~/.config/ghostty.moonshine
  '';

}
