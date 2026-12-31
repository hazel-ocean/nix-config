{
  inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixos-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    nixos-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    room.url = "github:rvcas/room";
    nix-darwin = {
      url = "github:lnl7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager-nixos-unstable = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixos-unstable";
    };
    home-manager-master = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    helix.url = "github:helix-editor/helix";
    mitos.url = "github:mitos-editor/mitos";
    mcp-servers.url = "path:./packages/mcp-servers";
    nu-scripts = {
      url = "github:nushell/nu_scripts";
      flake = false;
    };
    nu-autoload.url = "github:hazel-ocean/nu-autoload";
    clawd-back = {
      url = "github:hazel-ocean/clawd-back?ref=feat/home-manager-module";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    # Work layer: `local.*` options and the sms-commons nushell module. The
    # flake still evaluates for a host that never imports it.
    onesignal-private = {
      url = "git+ssh://git@github.com/hazel-ocean/onesignal";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.flake-utils.follows = "flake-utils";
    };
    moonshine = {
      url = "github:hgaiser/moonshine";
      inputs.nixpkgs.follows = "nixos-unstable";
    };
    # Upstream tags a release before CI commits its hashes, so a tag never builds.
    # Pin the "update hashes" commit of the latest release.
    sidra = {
      url = "github:wimpysworld/sidra/9f56d7479b3641219a3becca68e0440be66f93f9";
      inputs.nixpkgs.follows = "nixos-unstable";
    };
    # Upstream main, for macOS natural scrolling (feschber/lan-mouse#498). Both
    # peers need it, since it changes the sign a macOS sender puts on the wire.
    lan-mouse = {
      url = "github:feschber/lan-mouse";
      inputs.nixpkgs.follows = "nixos-unstable";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixos-unstable";
      inputs.home-manager.follows = "home-manager-nixos-unstable";
    };
    # Private: theme assets, some with no known license. Only korriban reads it.
    plasma-themes = {
      url = "git+ssh://git@github.com/hazel-ocean/plasma-themes";
      flake = false;
    };
    moonlight-qt-src = {
      url = "git+https://github.com/moonlight-stream/moonlight-qt.git?ref=master&submodules=1";
      flake = false;
    };
  };

  outputs =
    inputs@{
      determinate,
      home-manager-master,
      home-manager-nixos-unstable,
      nixpkgs-unstable,
      nixos-unstable,
      nixos-stable,
      nix-darwin,
      flake-utils,
      room,
      helix,
      mcp-servers,
      ...
    }:
    let
      baseOverlays = [
        (final: prev: {
          room = room.packages.${prev.stdenv.hostPlatform.system}.default;
          helix-latest = helix.packages.${prev.stdenv.hostPlatform.system}.default.override {
            # upstream: none filed; drop when the lua-format-string grammar builds.
            includeGrammarIf = grammar: grammar.name != "lua-format-string";
          };
          mitos = inputs.mitos.packages.${prev.stdenv.hostPlatform.system}.default;
          nu-scripts = inputs.nu-scripts;
          clawd-back = inputs.clawd-back.packages.${prev.stdenv.hostPlatform.system}.default;
          sidra = inputs.sidra.packages.${prev.stdenv.hostPlatform.system}.default;
          lan-mouse =
            prev.lib.warnIf (prev.lib.versionAtLeast prev.lan-mouse.version "0.12.0")
              ''
                nixpkgs has lan-mouse ${prev.lan-mouse.version}, which includes
                feschber/lan-mouse#498. When every host has it, remove the
                lan-mouse flake input and its overlay line from flake.nix. Check
                that overlay/lan-mouse-persist-capture.patch still applies.
              ''
              inputs.lan-mouse.packages.${prev.stdenv.hostPlatform.system}.default;
        })
        mcp-servers.overlays.default
        (import ./overlay/patches.nix)
        (import ./overlay/vimPlugins.nix)
        (import ./overlay/moonlight-qt.nix {
          src = inputs.moonlight-qt-src;
        })
      ];
      config = {
        allowUnfree = true;
        allowUnfreePredicate = _: true;
      };

      mkDarwinHost =
        {
          hostname,
          username,
          stateVersion,
          system ? "aarch64-darwin",
          extraImports ? [ ],
          extraModules ? [ ],
          extraSpecialArgs ? { },
        }:
        let
          homeDirectory = "/Users/${username}";
          overlays = baseOverlays ++ [
            (import ./overlay/theme { source = ./host/${hostname}/theme.nix; })
          ];
        in
        nix-darwin.lib.darwinSystem {
          pkgs = import nixpkgs-unstable { inherit system config overlays; };
          specialArgs = {
            inherit inputs;
          }
          // extraSpecialArgs;
          modules = [
            ./host/${hostname}/configuration.nix
            home-manager-master.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                sharedModules = [
                  inputs.clawd-back.homeManagerModules.default
                  inputs.nu-autoload.homeModules.default
                ];
                users.${username} = import ./home/desktop-user.nix {
                  inherit
                    hostname
                    username
                    homeDirectory
                    stateVersion
                    ;
                  imports = [
                    ./programs/zed
                    ./host/${hostname}/home-configuration.nix
                  ]
                  ++ extraImports;
                };
              };
            }
          ]
          ++ extraModules;
        };

      mkNixosHost =
        {
          hostname,
          username,
          stateVersion,
          system,
          nixpkgs ? nixos-unstable,
          home-manager ? home-manager-nixos-unstable,
          extraImports ? [ ],
          extraSpecialArgs ? { },
          extraModules ? [ ],
        }:
        let
          homeDirectory = "/home/${username}";
          overlays = baseOverlays ++ [
            (import ./overlay/theme { source = ./host/${hostname}/theme.nix; })
          ];
        in
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs;
          }
          // extraSpecialArgs;
          modules = [
            ./host/${hostname}/configuration.nix
            home-manager.nixosModules.home-manager
            {
              nixpkgs = {
                inherit config overlays;
              };
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                sharedModules = [ inputs.nu-autoload.homeModules.default ];
                users.${username} = import ./home/desktop-user.nix {
                  inherit
                    hostname
                    username
                    homeDirectory
                    stateVersion
                    ;
                  imports = [
                    ./programs/zed
                    ./host/${hostname}/home-configuration.nix
                  ]
                  ++ extraImports;
                };
              };
            }
          ]
          ++ extraModules;
        };
    in
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        overlays = baseOverlays;
        isDarwin = builtins.elem system [
          "aarch64-darwin"
          "x86_64-darwin"
        ];
        nixpkgs = if isDarwin then nixpkgs-unstable else nixos-stable;
      in
      {
        devShells.default = import ./shell.nix {
          inherit nix-darwin;
          pkgs = import nixpkgs { inherit overlays system config; };
        };
      }
    )
    // {
      nixosConfigurations.korriban = mkNixosHost {
        hostname = "korriban";
        username = "hazel";
        stateVersion = "25.11";
        system = "x86_64-linux";
        nixpkgs = nixos-unstable;
        home-manager = home-manager-nixos-unstable;
        extraModules = [
          determinate.nixosModules.default
        ];
      };

      darwinConfigurations.pigeon = mkDarwinHost {
        hostname = "pigeon";
        username = "hazel";
        stateVersion = "24.11";
        extraModules = [ determinate.darwinModules.default ];
        extraSpecialArgs = {
          rosetta-pkgs = import nixpkgs-unstable {
            inherit config;
            overlays = baseOverlays ++ [
              (import ./overlay/theme { source = ./host/pigeon/theme.nix; })
            ];
            system = "x86_64-darwin";
          };
        };
      };

      darwinConfigurations.espeon = mkDarwinHost {
        hostname = "espeon";
        username = "hazel";
        stateVersion = "25.05";
        extraImports = [ inputs.onesignal-private.homeModules.espeon ];
      };
    };
}
