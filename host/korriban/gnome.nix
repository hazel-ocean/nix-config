# GNOME as the physical session. ./gnome-stream.nix and ./niri.nix stream beside it.
{ pkgs, ... }:
let
  # GNOME has no tray of its own.
  tray = pkgs.gnomeExtensions.appindicator;
in
{
  imports = [ ./gnome-stream.nix ];

  services.desktopManager.gnome = {
    enable = true;
    # Defaults, so pins and extensions changed in the shell persist.
    favoriteAppsOverride = ''
      [org.gnome.shell]
      favorite-apps=[ 'org.gnome.Nautilus.desktop', 'firefox.desktop', 'com.mitchellh.ghostty.desktop' ]
    '';
    extraGSettingsOverrides = ''
      [org.gnome.shell]
      enabled-extensions=[ '${tray.extensionUuid}' ]
    '';
  };

  services.displayManager.defaultSession = "gnome";
  services.displayManager.gdm = {
    enable = true;
    # The host serves SSH, Jellyfin and Moonshine from the login screen.
    autoSuspend = false;
  };

  # The apps come from ./apps.nix.
  services.gnome.core-apps.enable = false;
  services.gnome.gnome-initial-setup.enable = false;
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-user-docs
  ];

  environment.systemPackages = [ tray ];

  # The TV, for GDM and the session. ~/.config/monitors.xml, which the Settings
  # app writes, overrides this.
  environment.etc."xdg/monitors.xml".text = ''
    <monitors version="2">
      <configuration>
        <logicalmonitor>
          <x>0</x>
          <y>0</y>
          <scale>2</scale>
          <primary>yes</primary>
          <monitor>
            <monitorspec>
              <connector>HDMI-1</connector>
              <vendor>GSM</vendor>
              <product>LG TV SSCR2</product>
              <serial>0x01010101</serial>
            </monitorspec>
            <mode>
              <width>3840</width>
              <height>2160</height>
              <rate>120.000</rate>
            </mode>
          </monitor>
        </logicalmonitor>
      </configuration>
    </monitors>
  '';

  home-manager.users.hazel =
    { lib, ... }:
    let
      inherit (lib.hm.gvariant) mkUint32;
    in
    {
      dconf.settings = {
        "org/gnome/desktop/wm/keybindings" = {
          close = [
            "<Alt>F4"
            "<Control><Alt>w"
          ];
          toggle-fullscreen = [ "<Super><Shift>f" ];
          move-to-center = [ "<Super><Shift>c" ];
        };

        # The screen still turns off when idle.
        "org/gnome/desktop/screensaver".lock-enabled = false;
        "org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-type = "nothing";

        "org/gnome/mutter".dynamic-workspaces = false;
        "org/gnome/desktop/wm/preferences" = {
          num-workspaces = 2;
          button-layout = "appmenu:minimize,maximize,close";
        };

        "org/gnome/desktop/privacy" = {
          remove-old-trash-files = true;
          old-files-age = mkUint32 7;
        };
        "org/gtk/gtk4/settings/file-chooser".show-hidden = true;

        # Plasma writes its own theme, fonts and scale into these keys.
        "org/gnome/desktop/interface" = {
          cursor-theme = "Adwaita";
          icon-theme = "Adwaita";
          font-name = "Adwaita Sans 11";
          document-font-name = "Adwaita Sans 12";
          monospace-font-name = "Adwaita Mono 11";
          scaling-factor = mkUint32 0;
          toolbar-style = "both-horiz";
        };
        "org/gnome/desktop/sound".theme-name = "freedesktop";
      };
    };
}
