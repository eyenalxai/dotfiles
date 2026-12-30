{
  description = "box and mac NixOS and Home Manager configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-unstable = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";

    iyakki-src = {
      url = "github:eyenalxai/iyakki/ede7675f4550b092f03f6b312be85a6632b630b0";
      flake = false;
    };

    procheiro-src = {
      url = "github:eyenalxai/procheiro/19c59581d763c89814a849901f23103e96305e62";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      home-manager-unstable,
      aurora,
      ...
    }:
    let
      user = import ./user.nix;
      localPackagesOverlay = import ./pkgs/overlay.nix {
        iyakkiSrc = self.inputs.iyakki-src;
        procheiroSrc = self.inputs.procheiro-src;
      };
      mkHost =
        {
          name,
          lib,
          system,
          homeManagerModule,
          extraModules ? [ ],
          overlays ? [ ],
        }:
        lib.nixosSystem {
          system = system;
          specialArgs = {
            hostName = name;
            inherit user;
          };
          modules =
            extraModules
            ++ [
              ./modules/common.nix
              ./modules/desktop.nix
              ./modules/apps.nix
              ./hosts/${name}/configuration.nix
              homeManagerModule
              (
                { config, ... }:
                {
                  nixpkgs.overlays = overlays ++ [ localPackagesOverlay ];
                  home-manager.useGlobalPkgs = true;
                  home-manager.useUserPackages = true;
                  home-manager.backupFileExtension = "backup";
                  home-manager.users.${user.name} = import ./home/${name}.nix;
                  assertions = [
                    {
                      assertion = config.networking.hostName == name;
                      message = "networking.hostName must match the flake host attribute ${name}.";
                    }
                  ];
                }
              )
            ];
        };
    in
    {
      nixosConfigurations.box = mkHost {
        name = "box";
        lib = nixpkgs.lib;
        system = "x86_64-linux";
        homeManagerModule = home-manager.nixosModules.home-manager;
      };

      nixosConfigurations.mac = mkHost {
        name = "mac";
        lib = aurora.inputs.nixpkgs.lib;
        system = "aarch64-linux";
        homeManagerModule = home-manager-unstable.nixosModules.home-manager;
        extraModules = [
          aurora.inputs.apple-silicon.nixosModules.default
          aurora.nixosModules.default
          aurora.nixosModules.image
          aurora.nixosModules.installed
          {
            nix.registry.nixpkgs.flake = aurora.inputs.nixpkgs.lib.mkDefault aurora.inputs.nixpkgs;
          }
        ];
        overlays = [
          aurora.inputs.apple-silicon.overlays.default
          aurora.overlays.default
        ];
      };

      checks =
        let
          mkHostChecks =
            system: name:
            let
              pkgs = nixpkgs.legacyPackages.${system};
              host = self.nixosConfigurations.${name};
            in
            {
              "${name}-hostname" = pkgs.runCommand "check-${name}-hostname" { } ''
                test "${host.config.networking.hostName}" = "${name}"
                echo ok > $out
              '';
              "${name}-eval" = pkgs.writeText "check-${name}-eval" (
                builtins.seq host.config.system.build.toplevel.drvPath "ok\n"
              );
            };
          mkWorkspaceChecks =
            system:
            let
              pkgs = nixpkgs.legacyPackages.${system};
              lua = nixpkgs.lib.getExe pkgs.lua5_4;
            in
            {
              workspace-state-test = pkgs.runCommand "check-workspace-state" { } ''
                mkdir -p home
                cp -r ${./home/workspaces.lua} home/workspaces.lua
                cp -r ${./home/tests} home/tests
                XDG_STATE_HOME="$TMPDIR/state" ${lua} home/tests/workspaces-state.test.lua home/workspaces.lua
                mkdir -p $out
              '';
            };
        in
        {
          x86_64-linux = mkHostChecks "x86_64-linux" "box" // mkHostChecks "x86_64-linux" "mac" // mkWorkspaceChecks "x86_64-linux";
          aarch64-linux = mkHostChecks "aarch64-linux" "mac" // mkHostChecks "aarch64-linux" "box" // mkWorkspaceChecks "aarch64-linux";
        };
    };
}
