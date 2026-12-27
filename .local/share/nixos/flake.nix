{
  description = "liuchu and aurora NixOS and Home Manager configurations";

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

    blood-nix = {
      url = "github:grisetio/blood-nix/57c3a3ced87622d27cf8a864cbf43902edcd36b0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    iyakki-src = {
      url = "github:eyenalxai/iyakki/v0.1.0";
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
      blood-nix,
      ...
    }:
    let
      localPackagesOverlay = import ./pkgs/overlay.nix {
        iyakkiSrc = self.inputs.iyakki-src;
      };
    in
    {
      nixosConfigurations.liuchu = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/common.nix
          ./modules/desktop.nix
          ./modules/apps.nix
          ./hosts/liuchu/configuration.nix
          home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [
              blood-nix.overlays.default
              localPackagesOverlay
            ];
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.users.gec = import ./home/liuchu.nix;
          }
        ];
      };

      nixosConfigurations.aurora = aurora.inputs.nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          aurora.inputs.apple-silicon.nixosModules.default
          aurora.nixosModules.default
          aurora.nixosModules.image
          aurora.nixosModules.installed
          {
            nixpkgs.overlays = [
              aurora.inputs.apple-silicon.overlays.default
              aurora.overlays.default
              blood-nix.overlays.default
              localPackagesOverlay
            ];
            nix.registry.nixpkgs.flake = aurora.inputs.nixpkgs.lib.mkDefault aurora.inputs.nixpkgs;
          }
          ./modules/common.nix
          ./modules/desktop.nix
          ./modules/apps.nix
          ./hosts/aurora/configuration.nix
          home-manager-unstable.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.users.gec = import ./home/aurora.nix;
          }
        ];
      };
    };
}
