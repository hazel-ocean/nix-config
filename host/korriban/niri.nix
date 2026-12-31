# Niri both as a login session and as a moonshine-streamed app.
# The desktop module sets the default session; niri is selectable at the greeter.
{
  config,
  pkgs,
  ...
}:
{
  programs.niri.enable = true;

  # System-wide, not home.packages: niri runs under moonshine's service PATH.
  environment.systemPackages = [
    pkgs.xwayland-satellite
    pkgs.gnome-font-viewer
    pkgs.gnome-themes-extra # Adwaita-dark for GTK3
  ];

  # The portal needs graphical-session.target, which refuses a manual start.
  # niri-config.kdl starts this one in the stream.
  systemd.user.targets.niri-nested = {
    description = "Nested niri session";
    bindsTo = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "MOONSHINE_CLIENT_WIDTH";
  };

  # The host session runs its own copy.
  systemd.user.services.kunifiedpush-distributor = {
    overrideStrategy = "asDropin";
    enableDefaultPath = false; # keep the unit's own PATH
    unitConfig.ConditionEnvironment = "!MOONSHINE_CLIENT_WIDTH";
  };

  services.moonshine.settings.application = [
    {
      title = "Niri Desktop";
      # niri-session forces --session (DRM backend); bare niri nests instead.
      command = [ "${config.programs.niri.package}/bin/niri" ];
      # Plasma writes gtk-xft-dpi as 96 x its 2.35 scale, so fonts scale
      # again on top of niri's.
      # Plasma rewrites the key at its next login.
      pre_command = [
        [
          "${pkgs.bash}/bin/bash"
          "-c"
          ''
            for file in /home/hazel/.config/gtk-{3,4}.0/settings.ini; do
              if [ -e "$file" ]; then
                ${pkgs.gnused}/bin/sed -i '/^gtk-xft-dpi=/d' "$file"
              fi
            done
          ''
        ]
      ];
      stdout = "journal";
      stderr = "journal";
    }
  ];
}
