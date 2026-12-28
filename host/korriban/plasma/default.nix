# Plasma as code. `local.plasma.theme` picks the look; ./behavior.nix holds the
# settings that stay the same under every theme.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.local.plasma;

  themes = {
    commonality-sol = ./commonality-sol.nix;
  };

  theme = import themes.${cfg.theme} { inherit inputs lib pkgs; };
in
{
  options.local.plasma.theme = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum (builtins.attrNames themes));
    default = null;
    description = ''
      Desktop look: panel, wallpapers, colors, fonts, icons, and the splash,
      lock, login and logout screens. `null` leaves the look unmanaged.
    '';
  };

  config = lib.mkMerge [
    {
      home-manager.users.hazel.imports = [
        inputs.plasma-manager.homeModules.plasma-manager
        ./behavior.nix
      ];
    }
    (lib.mkIf (cfg.theme != null) {
      environment.systemPackages = [ theme.package ];
      # The module's `settings` escapes the brackets of nested KConfig groups.
      environment.etc."plasmalogin.conf.d/50-theme.conf".text = theme.loginConfig;
      home-manager.users.hazel = theme.home;
    })
  ];
}
