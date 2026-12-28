# D-Bus service directory entry that runs the stock logout greeter with a
# wallpaper behind it. Only the greeter sees the patched shell package, so a
# bad patch cannot reach the desktop or the panels.
{
  lib,
  kdePackages,
  runCommand,
  writeShellScript,
  writeText,
  wallpaper,
  # Black drawn over the wallpaper, behind the white labels.
  dimOpacity ? 0.35,
}:
let
  shell = "share/plasma/shells/org.kde.plasma.desktop";

  # KPackage rejects files that resolve outside the package, so this is a copy
  # and not a symlink farm.
  patchedShell = runCommand "plasma-shell-logout-wallpaper" { } ''
    mkdir -p $out/${dirOf shell}
    cp -r --no-preserve=mode ${kdePackages.plasma-desktop}/${shell} $out/${shell}
    substituteInPlace $out/${shell}/contents/logout/Logout.qml \
      --replace-fail '    Rectangle {
            id: backgroundRect' '    Image {
            anchors.fill: parent
            source: "file://${wallpaper}"
            fillMode: Image.PreserveAspectCrop
        }
        Rectangle {
            id: backgroundRect' \
      --replace-fail 'opacity: 0.85' 'opacity: ${toString dimOpacity}'
    # Each of these files resets the palette, whose text can be dark.
    for file in Logout LogoutButton LogoutControls; do
      substituteInPlace $out/${shell}/contents/logout/$file.qml \
        --replace-fail 'Kirigami.Theme.colorSet: Kirigami.Theme.Complementary' \
          'Kirigami.Theme.colorSet: Kirigami.Theme.Complementary; Kirigami.Theme.textColor: "white"'
    done
  '';

  greeter = writeShellScript "logout-greeter" ''
    export XDG_DATA_DIRS="${patchedShell}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
    exec ${kdePackages.plasma-workspace}/libexec/ksmserver-logout-greeter "$@"
  '';
in
writeText "org.kde.LogoutPrompt.service" ''
  [D-BUS Service]
  Name=org.kde.LogoutPrompt
  Exec=${greeter}
''
