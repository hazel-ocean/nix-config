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

  home.packages = with pkgs; [
    libreoffice
    obsidian
    # nixpkgs 4.22.0 fails pythonMetadataCheckPhase: no metadata under pname.
    (proton-vpn.overrideAttrs { dontCheckPythonMetadata = true; })
    sidra
  ];

  # The whole default-application set, since home-manager replaces mimeapps.list
  # wholesale rather than merging into it.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "application/x-extension-htm" = "firefox.desktop";
      "application/x-extension-html" = "firefox.desktop";
      "application/x-extension-shtml" = "firefox.desktop";
      "application/x-extension-xht" = "firefox.desktop";
      "application/x-extension-xhtml" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/chrome" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";
      "x-scheme-handler/itms" = "sidra.desktop";
      "x-scheme-handler/discord" = "vesktop.desktop";
      "x-scheme-handler/heroic" = "com.heroicgameslauncher.hgl.desktop";
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
  };

  # Apps replace this file, and a leftover backup of it then blocks activation.
  xdg.configFile."mimeapps.list".force = true;

  home.sessionVariables.BROWSER = "firefox";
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
