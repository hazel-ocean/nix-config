# Plasma as code. `local.plasma.theme` picks the look; ./behavior.nix holds the
# settings that every theme shares. A theme change resets Plasma, see ./reset.nix.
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
      lock, login and logout screens. `null` is Plasma with its own
      defaults. A change needs a reboot.
    '';
  };

  config = lib.mkMerge [
    {
      home-manager.users.hazel.imports = [
        inputs.plasma-manager.homeModules.plasma-manager
        ./behavior.nix
        (import ./reset.nix { theme = if cfg.theme == null then "none" else cfg.theme; })
      ];
    }
    (lib.mkIf (cfg.theme != null) {
      environment.systemPackages = [ theme.package ];
      # The module's `settings` escapes the brackets of nested KConfig groups.
      environment.etc."plasmalogin.conf.d/50-theme.conf".text = theme.loginConfig;
      home-manager.users.hazel = lib.mkMerge [
        { programs.plasma.enable = true; }
        theme.home
      ];
    })
  ];
}
