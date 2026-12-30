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
      palette = import ./palette.nix;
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
                    {
                      assertion = config.my.user.name == user.name && config.my.user.home == user.home;
                      message = "my.user must match the identity in user.nix.";
                    }
                    {
                      assertion =
                        config.home-manager.users.${user.name}.home.username == config.my.user.name
                        && config.home-manager.users.${user.name}.home.homeDirectory == config.my.user.home;
                      message = "Home Manager identity must match the NixOS user identity.";
                    }
                    {
                      assertion =
                        config.home-manager.users.${user.name}.desktop.workspaces.visibleSlots
                        <= config.home-manager.users.${user.name}.desktop.workspaces.slots;
                      message = "desktop.workspaces.visibleSlots must not exceed desktop.workspaces.slots.";
                    }
                    {
                      assertion =
                        config.environment.sessionVariables.SSH_AUTH_SOCK
                        == "${config.my.user.home}/.1password/agent.sock";
                      message = "SSH_AUTH_SOCK must match the primary user's 1Password agent socket.";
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
              lib = nixpkgs.lib;
              host = self.nixosConfigurations.${name};
              hm = host.config.home-manager.users.${user.name};
              theme = host.config.desktop.theme;
              hyprText = hm.xdg.configFile."hypr/host.lua".text;
              identityOk =
                host.config.networking.hostName == name
                && host.config.my.user.name == user.name
                && host.config.my.user.home == user.home
                && hm.home.username == host.config.my.user.name
                && hm.home.homeDirectory == host.config.my.user.home
                && host.config.environment.sessionVariables.SSH_AUTH_SOCK == "${host.config.my.user.home}/.1password/agent.sock";
              updaterOk =
                name != "mac"
                || host.config.aurora.update.flake == "${host.config.my.user.home}/.local/share/nixos#${name}";
              themeOk =
                (lib.all
                  (key: hm.home.sessionVariables.${key} or null == theme.waylandEnvironment.${key})
                  (builtins.attrNames theme.waylandEnvironment))
                && host.config.environment.sessionVariables.XCURSOR_THEME == theme.cursor.name
                && host.config.environment.sessionVariables.XCURSOR_SIZE == toString theme.cursor.size
                && lib.hasInfix "XCURSOR_THEME" hyprText
                && lib.hasInfix "workspaces" hyprText;
              happOk = lib.all
                (dep: builtins.elem dep host.config.systemd.services.happd.path)
                host.pkgs.localPackages.happ-desktop.passthru.runtimeDeps;
              firewallOk =
                !host.config.my.opencode.openFirewall
                || builtins.elem host.config.my.opencode.port host.config.networking.firewall.allowedTCPPorts;
              paletteOk =
                lib.hasInfix palette.base (hm.xdg.configFile."hypr/palette.lua".text)
                && builtins.elem palette.base (hm.programs.ghostty.themes."catppuccin-mocha".background or [ ])
                && hm.programs.fuzzel.settings.colors.background == "${palette.base}f2"
                && hm.services.mako.settings."background-color" == "#${palette.base}";
              checked = label: ok: message:
                if ok then
                  pkgs.runCommand "check-${name}-${label}" { } ''
                    echo ok > $out
                  ''
                else
                  throw "check-${name}-${label} failed: ${message}";
              nativeSystem = if name == "box" then "x86_64-linux" else "aarch64-linux";
            in
            {
              "${name}-identity" = checked "identity" identityOk "host, user, or Home Manager identity mismatch";
              "${name}-updater" = checked "updater" updaterOk "updater flake reference does not match config";
              "${name}-theme" = checked "theme" themeOk "desktop environment values diverged";
              "${name}-happ" = checked "happ" happOk "happd path does not match package runtimeDeps";
              "${name}-firewall" = checked "firewall" firewallOk "OpenCode firewall port mismatch";
              "${name}-palette" = checked "palette" paletteOk "desktop palette sources diverged";
              "${name}-eval" = pkgs.writeText "check-${name}-eval" (
                builtins.seq host.config.system.build.toplevel.drvPath "ok\n"
              );
            }
            // lib.optionalAttrs (system == nativeSystem) {
              "${name}-geist-mono-nerdfont" = host.pkgs.localPackages.geist-mono-nerdfont;
              "${name}-rata" = host.pkgs.localPackages.rata;
            };
          mkWorkspaceChecks =
            system: name:
            let
              pkgs = nixpkgs.legacyPackages.${system};
              lib = nixpkgs.lib;
              host = self.nixosConfigurations.${name};
              hm = host.config.home-manager.users.${user.name};
              lua = lib.getExe pkgs.lua5_4;
              hostLua = builtins.unsafeDiscardStringContext hm.xdg.configFile."hypr/host.lua".text;
              slots = hm.desktop.workspaces.slots;
              visibleSlots = hm.desktop.workspaces.visibleSlots;
              quickshellConfig = hm.programs.quickshell.configs.desktop;
              nativeSystem = if name == "box" then "x86_64-linux" else "aarch64-linux";
            in
            {
              "${name}-workspace-state-test" = pkgs.runCommand "check-${name}-workspace-state" { } ''
                mkdir -p home
                cp -r ${./home/workspaces.lua} home/workspaces.lua
                cp -r ${./home/tests} home/tests
                cat > host.lua <<'HOST_LUA'
                ${hostLua}
                HOST_LUA
                XDG_STATE_HOME="$TMPDIR/state" ${lua} home/tests/workspaces-state.test.lua home/workspaces.lua
                mkdir -p $out
              '';
            }
            // lib.optionalAttrs (system == nativeSystem) {
              "${name}-workspace-config" = pkgs.runCommand "check-${name}-workspace-config" { } ''
                grep -F 'readonly property int workspaceSlots: ${toString slots};' ${quickshellConfig}/HostConfig.qml
                grep -F 'readonly property int workspaceVisibleSlots: ${toString visibleSlots};' ${quickshellConfig}/HostConfig.qml
                grep -F '["slots"] = ${toString slots}' ${pkgs.writeText "host.lua" hostLua}
                echo ok > $out
              '';
            };
        in
        {
          x86_64-linux =
            mkHostChecks "x86_64-linux" "box"
            // mkHostChecks "x86_64-linux" "mac"
            // mkWorkspaceChecks "x86_64-linux" "box"
            // mkWorkspaceChecks "x86_64-linux" "mac";
          aarch64-linux =
            mkHostChecks "aarch64-linux" "mac"
            // mkHostChecks "aarch64-linux" "box"
            // mkWorkspaceChecks "aarch64-linux" "mac"
            // mkWorkspaceChecks "aarch64-linux" "box";
        };
    };
}
