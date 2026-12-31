# The graphical apps, their file types, and the services they need. They are the
# same on every desktop: a desktop module turns off its own default apps.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Files and disks
    nautilus
    file-roller
    gnome-disk-utility

    # Documents and images
    papers
    loupe
    libreoffice
    obsidian
    gnome-font-viewer

    # Editors and terminals
    gnome-text-editor
    zed-editor
    lapce
    ghostty

    # Web and chat
    firefox
    brave # has codecs that Firefox lacks
    discord # main login
    vesktop # streaming login

    # Media
    showtime
    vlc
    sidra
    jellyfin-desktop
    audio-sharing

    # Games
    protonplus
    mangojuice
    (heroic.override {
      extraPkgs =
        pkgs: with pkgs; [
          gamescope
          gamemode
        ];
    })
    bottles

    # System
    resources
    gnome-logs
    dconf-editor
    gnome-tweaks

    # Utilities
    gnome-calculator
    gnome-decoder
    warp
    # nixpkgs 4.22.0 fails pythonMetadataCheckPhase: no metadata under pname.
    (proton-vpn.overrideAttrs { dontCheckPythonMetadata = true; })
  ];

  # nautilus needs gvfs for trash, mounts and network shares.
  services.gvfs.enable = true;
  services.orca.enable = true;

  home-manager.users.hazel = {
    # The whole default-application set, since home-manager replaces mimeapps.list
    # wholesale rather than merging into it.
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = "org.gnome.Nautilus.desktop";
        "application/pdf" = "org.gnome.Papers.desktop";
        "text/plain" = "org.gnome.TextEditor.desktop";
        "application/zip" = "org.gnome.FileRoller.desktop";
        "application/x-compressed-tar" = "org.gnome.FileRoller.desktop";
        "image/avif" = "org.gnome.Loupe.desktop";
        "image/gif" = "org.gnome.Loupe.desktop";
        "image/heic" = "org.gnome.Loupe.desktop";
        "image/jpeg" = "org.gnome.Loupe.desktop";
        "image/jxl" = "org.gnome.Loupe.desktop";
        "image/png" = "org.gnome.Loupe.desktop";
        "image/svg+xml" = "org.gnome.Loupe.desktop";
        "image/tiff" = "org.gnome.Loupe.desktop";
        "image/webp" = "org.gnome.Loupe.desktop";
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
        "x-scheme-handler/discord" = "discord.desktop";
        "x-scheme-handler/heroic" = "com.heroicgameslauncher.hgl.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
      };
    };

    # Apps replace this file, and a leftover backup of it then blocks activation.
    xdg.configFile."mimeapps.list".force = true;

    # The packaged entry has OnlyShowIn=GNOME, which hides it elsewhere.
    xdg.desktopEntries."org.gnome.tweaks" = {
      name = "Tweaks";
      exec = "gnome-tweaks";
      icon = "org.gnome.tweaks";
      categories = [
        "GNOME"
        "GTK"
        "Settings"
      ];
    };

    home.sessionVariables.BROWSER = "firefox";
  };
}
