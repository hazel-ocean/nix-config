{ pkgs }:
let
  inherit (pkgs.lib) attrValues filter isDerivation;
in
(with pkgs; [
  google-fonts
  inter
  maple-mono.NF-unhinted
  monocraft
  victor-mono
])
# nerd-fonts also carries override/overrideDerivation/recurseForDerivations.
# The two names are aliases of renamed fonts, and each one prints a warning.
++ filter isDerivation (
  attrValues (
    removeAttrs pkgs.nerd-fonts [
      "monaspace"
      "open-dyslexic"
    ]
  )
)
