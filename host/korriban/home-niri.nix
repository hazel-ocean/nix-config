# Home-manager side of the niri session. Actual niri config lives in
# ./niri-config.kdl, symlinked in (not store-built) so edits hot-reload.
{ config, lib, ... }:
{
  wayland.windowManager.niri = {
    enable = true;
  };

  home.activation.niriConfigSymlink = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p $VERBOSE_ARG ~/.config/niri
    run ln -fsn $VERBOSE_ARG \
      ~/.config/nix-config/host/korriban/niri-config.kdl \
      ~/.config/niri/config.kdl
  '';

  # The host session runs its own copy.
  systemd.user.services.lan-mouse.Unit.ConditionEnvironment =
    "!MOONSHINE_CLIENT_WIDTH";

  # systemd.enable left off; niri-config.kdl spawns it directly instead.
  programs.noctalia = {
    enable = true;

    # Changes made in the settings menu go to
    # ~/.local/state/noctalia/settings.toml, which overrides these.
    settings = {
      accessibility.ui_scale = 1.35;
      # "widgets" is the name of the bar.
      bar.widgets = {
        start = [
          "launcher"
          "wallpaper"
          "theme_mode"
          "workspaces"
        ];
        center = [ "cat" ];
        end = [
          "media"
          "tray"
          "volume"
          "notifications"
          "bluetooth"
          "brightness"
          "battery"
          "session"
        ];
      };
      calendar.enabled = true;
      location.auto_locate = true;
      plugins.enabled = [ "dotnetrob/cat" ];
      shell = {
        animation.speed = 0.8;
        corner_radius_scale = 1.45;
        font_family = "GohuFont 11 Nerd Font";
        launcher.pinned = [
          "firefox"
          "steam"
          "sidra"
          "com.mitchellh.ghostty"
        ];
        panel.launcher_placement = "attached";
        screen_corners.enabled = true;
      };
      theme = {
        mode = "auto";
        shell_mode = "auto";
        source = "community";
        community_palette = "Rosey AMOLED";
      };
      wallpaper = {
        directory = "${config.home.homeDirectory}/.local/share/wallpapers";
        automation.recursive = true;
      };
      weather.unit = "imperial";
      widget = {
        cat = {
          type = "dotnetrob/cat:cat";
          cat_size = 48;
          color = "primary";
        };
        media = {
          hide_album_art = true;
          hide_when_no_media = true;
          max_length = 300;
          title_scroll = "always";
        };
        notifications.hide_when_no_unread = true;
        theme_mode = {
          color = "secondary";
          scale = 0.9;
        };
      };
    };
  };
}
