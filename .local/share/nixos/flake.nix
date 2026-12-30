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
      lib = nixpkgs.lib;
      user = import ./user.nix;
      palette = import ./palette.nix;
      paletteQml = import ./palette-qml.nix;
      hostSystems = {
        box = "x86_64-linux";
        mac = "aarch64-linux";
      };
      localPackagesOverlay = import ./pkgs/overlay.nix {
        iyakkiSrc = self.inputs.iyakki-src;
        procheiroSrc = self.inputs.procheiro-src;
      };
      mkHost =
        {
          name,
          hostLib,
          homeManagerModule,
          extraModules ? [ ],
          overlays ? [ ],
        }:
        hostLib.nixosSystem {
          system = hostSystems.${name};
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
        hostLib = nixpkgs.lib;
        homeManagerModule = home-manager.nixosModules.home-manager;
      };

      nixosConfigurations.mac = mkHost {
        name = "mac";
        hostLib = aurora.inputs.nixpkgs.lib;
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
              hm = host.config.home-manager.users.${user.name};
              theme = host.config.desktop.theme;
              hyprText = hm.xdg.configFile."hypr/host.lua".text;
              paletteText = hm.xdg.configFile."hypr/palette.lua".text;
              ghosttyTheme = hm.programs.ghostty.themes."catppuccin-mocha";
              ghosttyBackground = ghosttyTheme.background or null;
              ghosttyExpectedPalette = [
                "0=#${palette.surface1}"
                "1=#${palette.red}"
                "2=#${palette.green}"
                "3=#${palette.yellow}"
                "4=#${palette.blue}"
                "5=#${palette.pink}"
                "6=#${palette.teal}"
                "7=#${palette.subtext1}"
                "8=#${palette.surface2}"
                "9=#${palette.red}"
                "10=#${palette.green}"
                "11=#${palette.yellow}"
                "12=#${palette.blue}"
                "13=#${palette.pink}"
                "14=#${palette.teal}"
                "15=#${palette.subtext}"
              ];
              colorValueMatches = expected: actual: actual == expected || (builtins.isList actual && actual == [ expected ]);
              updaterFragment =
                if name == "mac" then
                  builtins.match ".*#([A-Za-z0-9_-]+)" host.config.aurora.update.flake
                else
                  null;
              updaterOk =
                name == "mac"
                && lib.hasPrefix "${host.config.my.user.home}/.local/share/nixos#" host.config.aurora.update.flake
                && updaterFragment != null
                && builtins.hasAttr (builtins.head updaterFragment) self.nixosConfigurations
                && builtins.head updaterFragment == name;
              themeOk =
                lib.all
                  (
                    key:
                    (hm.home.sessionVariables.${key} or null) == theme.sessionVariables.${key}
                    && (host.config.environment.sessionVariables.${key} or null) == theme.sessionVariables.${key}
                    && lib.hasInfix "[\"${key}\"] = \"${theme.sessionVariables.${key}}\"" hyprText
                  )
                  (builtins.attrNames theme.sessionVariables)
                && hm.gtk.theme.name == theme.gtkTheme
                && hm.gtk.cursorTheme.name == theme.cursor.name
                && hm.home.pointerCursor.name == theme.cursor.name
                && hm.dconf.settings."org/gnome/desktop/interface"."gtk-theme" == theme.gtkTheme
                && hm.dconf.settings."org/gnome/desktop/interface"."cursor-theme" == theme.cursor.name
                && lib.hasInfix "[\"slots\"] = ${toString hm.desktop.workspaces.slots}" hyprText;
              happOk =
                !host.config.programs.happ.enable
                || lib.all
                  (dep: builtins.elem dep host.config.systemd.services.happd.path)
                  host.config.programs.happ.package.passthru.runtimeDeps;
              firewallOk =
                !host.config.my.opencode.openFirewall
                || builtins.elem host.config.my.opencode.port host.config.networking.firewall.allowedTCPPorts;
              paletteOk =
                lib.all
                  (key: lib.hasInfix "[\"${key}\"] = \"${palette.${key}}\"" paletteText)
                  (builtins.attrNames palette)
                && colorValueMatches palette.base ghosttyBackground
                && ghosttyTheme.palette == ghosttyExpectedPalette
                && colorValueMatches palette.text ghosttyTheme.foreground
                && colorValueMatches palette.rosewater ghosttyTheme."cursor-color"
                && colorValueMatches palette.selection ghosttyTheme."selection-background"
                && colorValueMatches palette.text ghosttyTheme."selection-foreground"
                && hm.programs.fuzzel.settings.colors.background == "${palette.base}f2"
                && hm.programs.fuzzel.settings.colors.text == "${palette.text}ff"
                && hm.programs.fuzzel.settings.colors.match == "${palette.blue}ff"
                && hm.programs.fuzzel.settings.colors.selection == "${palette.surface1}ff"
                && hm.programs.fuzzel.settings.colors."selection-text" == "${palette.text}ff"
                && hm.programs.fuzzel.settings.colors."selection-match" == "${palette.lavender}ff"
                && hm.programs.fuzzel.settings.colors.counter == "${palette.subtext}ff"
                && hm.programs.fuzzel.settings.colors.border == "${palette.blue}ff"
                && hm.services.mako.settings."background-color" == "#${palette.base}"
                && hm.services.mako.settings."text-color" == "#${palette.text}"
                && hm.services.mako.settings."border-color" == "#${palette.blue}"
                && hm.services.mako.settings."progress-color" == "#${palette.blue}";
              checked =
                label: ok: message:
                if ok then
                  pkgs.runCommand "check-${name}-${label}" { } ''
                    echo ok > $out
                  ''
                else
                  throw "check-${name}-${label} failed: ${message}";
            in
            {
              "${name}-theme" = checked "theme" themeOk "desktop environment values diverged";
              "${name}-happ" = checked "happ" happOk "happd path does not match package runtimeDeps";
              "${name}-firewall" = checked "firewall" firewallOk "OpenCode firewall port mismatch";
              "${name}-palette" = checked "palette" paletteOk "desktop palette sources diverged";
              "${name}-eval" = pkgs.writeText "check-${name}-eval" (
                builtins.seq host.config.system.build.toplevel.drvPath "ok\n"
              );
            }
            // lib.optionalAttrs (name == "mac") {
              "${name}-updater" = checked "updater" updaterOk "updater flake reference must resolve to an existing host attribute";
            }
            // lib.optionalAttrs (system == hostSystems.${name}) {
              "${name}-geist-mono-nerdfont" = host.pkgs.localPackages.geist-mono-nerdfont;
              "${name}-rata" = host.pkgs.localPackages.rata;
            };
          mkWorkspaceChecks =
            system: name:
            let
              pkgs = nixpkgs.legacyPackages.${system};
              host = self.nixosConfigurations.${name};
              hm = host.config.home-manager.users.${user.name};
              lua = lib.getExe pkgs.lua5_4;
              hostLua = builtins.unsafeDiscardStringContext hm.xdg.configFile."hypr/host.lua".text;
              slots = hm.desktop.workspaces.slots;
              visibleSlots = hm.desktop.workspaces.visibleSlots;
              quickshellConfig = hm.programs.quickshell.configs.desktop;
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
            // lib.optionalAttrs (system == hostSystems.${name}) {
              "${name}-workspace-config" = pkgs.runCommand "check-${name}-workspace-config" { } ''
                grep -F 'readonly property int workspaceSlots: ${toString slots};' ${quickshellConfig}/HostConfig.qml
                grep -F 'readonly property int workspaceVisibleSlots: ${toString visibleSlots};' ${quickshellConfig}/HostConfig.qml
                grep -F '["slots"] = ${toString slots}' ${pkgs.writeText "host.lua" hostLua}
                ${lib.concatStringsSep "\n" (
                  lib.mapAttrsToList (
                    key: value: "grep -F 'readonly property color ${key}: \"#${value}\";' ${quickshellConfig}/HostConfig.qml >/dev/null"
                  ) paletteQml
                )}
                echo ok > $out
              '';
            };
        in
        lib.genAttrs (builtins.attrValues hostSystems) (
          system:
          lib.foldl'
            (acc: name: acc // mkHostChecks system name // mkWorkspaceChecks system name)
            { }
            (builtins.attrNames hostSystems)
        );
    };
}
