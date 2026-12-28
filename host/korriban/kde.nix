# Plasma 6 as the physical session. Niri streams over it, see ./niri.nix.
{ pkgs, ... }:
{
  imports = [ ./plasma ];

  services.desktopManager.plasma6.enable = true;
  local.plasma.theme = null;

  services.displayManager.defaultSession = "plasma";
  services.displayManager.plasma-login-manager = {
    enable = true;
    # Overrides the stateful /etc/plasmalogin.conf the Login Screen KCM writes.
    settings.Autologin = {
      User = "";
      Session = "";
    };
  };

  programs.chromium.enablePlasmaBrowserIntegration = true;

  environment.systemPackages = with pkgs.kdePackages; [
    discover
    kcalc
    ksystemlog
    sddm-kcm
    isoimagewriter
    partitionmanager
  ];
}
