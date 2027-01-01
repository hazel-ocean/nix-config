# GNOME as a moonshine-streamed app, beside the physical session in ./gnome.nix.
{ lib, pkgs, ... }:
let
  waylandDisplay = "wayland-gnome";

  # The devkit viewer without its header bar, which takes 46 px of the stream.
  viewerLayout =
    pkgs.runCommand "mdk-main-window.ui"
      {
        inherit (pkgs.mutter) src;
      }
      ''
        tar -xOf $src --wildcards '*/mdk/mdk-main-window.ui' > original.ui
        sed '/<child type="titlebar">/,/^    <\/child>/c\    <property name="fullscreened">yes</property>' \
          original.ui > $out
        grep -q fullscreened $out
      '';

  # Runs beside the shell, and waits for its display.
  setup = pkgs.writeShellScript "gnome-stream-setup" ''
    for _ in $(${pkgs.coreutils}/bin/seq 60); do
      if ${pkgs.mutter}/bin/gdctl show 2>/dev/null \
        | ${pkgs.gnugrep}/bin/grep -q Meta-0; then
        ready=1
        break
      fi
      ${pkgs.coreutils}/bin/sleep 0.5
    done
    if [ -z "$ready" ]; then
      echo "gnome-stream: the shell has no monitor after 30 s" >&2
      exit 1
    fi

    if [ "''${MOONSHINE_CLIENT_HEIGHT:-0}" -ge 2160 ]; then
      # Not --persistent: monitors.xml belongs to the physical session.
      ${pkgs.mutter}/bin/gdctl set \
        --logical-monitor \
        --primary \
        --monitor Meta-0 \
        --scale 2
    fi

    # DISPLAY is moonshine's X server, not the shell's.
    systemctl=${pkgs.systemd}/bin/systemctl
    $systemctl --user unset-environment DISPLAY
    WAYLAND_DISPLAY=${waylandDisplay} $systemctl --user import-environment \
      WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
    $systemctl --user start gnome-nested.target
  '';

  # gnome-shell nests only as a devkit: a headless shell and a viewer window.
  session = pkgs.writeShellScript "gnome-stream" ''
    export XDG_CURRENT_DESKTOP=GNOME
    export XDG_SESSION_TYPE=wayland
    export XDG_MENU_PREFIX=gnome-
    export G_RESOURCE_OVERLAYS=/ui/mdk-main-window.ui=${viewerLayout}
    ${setup} &
    exec ${lib.getExe' pkgs.gnome-shell "gnome-shell"} \
      --devkit \
      --wayland-display=${waylandDisplay}
  '';
in
{
  # The portal needs graphical-session.target, which refuses a manual start.
  systemd.user.targets.gnome-nested = {
    description = "Nested GNOME session";
    bindsTo = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "MOONSHINE_CLIENT_WIDTH";
  };

  services.moonshine.settings.application = [
    {
      title = "GNOME Desktop";
      command = [ "${session}" ];
      stdout = "journal";
      stderr = "journal";
    }
  ];
}
