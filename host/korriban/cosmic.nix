# COSMIC as a login session, selectable at the greeter. ./kde.nix sets the
# login manager and the default session.
{
  services.desktopManager.cosmic.enable = true;

  # The COSMIC module sets these for every session, Plasma and niri included.
  qt.platformTheme = null;
  services.system76-scheduler.enable = false;
  services.acpid.enable = false;
  services.switcherooControl.enable = false;
  hardware.system76.power-daemon.enable = true;
}
