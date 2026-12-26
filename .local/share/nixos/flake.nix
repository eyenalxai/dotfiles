{
  description = "liuchu NixOS graphical workstation";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    blood-nix = {
      url = "github:grisetio/blood-nix/40f6e6e652f96ac43daf1692b8e2359e31df7a5c";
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
      blood-nix,
      ...
    }:
    {
      nixosConfigurations.liuchu = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [ blood-nix.overlays.default ];
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              iyakkiSrc = self.inputs.iyakki-src;
            };
            home-manager.users.gec = import ./home.nix;
          }
        ];
      };
    };
}
