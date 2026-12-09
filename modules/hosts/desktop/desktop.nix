{ inputs, self, ... }: {
  flake.nixosConfigurations.mrphil2105-NixDesktop = inputs.nixpkgs.lib.nixosSystem {
    modules = [ self.modules.nixos.desktop ];
  };
  flake.modules.nixos.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports =
        with self.modules.nixos;
        [
          general
          obsStudio
          gaming
          nvidia
        ]
        ++ [
          ./_hardware.nix
          inputs.lanzaboote.nixosModules.lanzaboote
        ];
      boot = {
        loader.systemd-boot = {
          enable = lib.mkForce false;
          consoleMode = "max";
        };
        lanzaboote = {
          enable = true;
          pkiBundle = "/var/lib/sbctl";
        };
      };
      hardware.i2c.enable = true;
      environment.systemPackages = with pkgs; [
        sbctl
        ddcutil
      ];
      services = {
        udev.packages = [ pkgs.wooting-udev-rules ];
        mullvad-vpn.enable = true;
      };
      networking.hostName = "mrphil2105-NixDesktop";
      users.users.${config.my.username}.extraGroups = [ "i2c" ];
      system.stateVersion = "25.05";
      home-manager.users.mrphil2105 = {
        imports = [ self.modules.homeManager.desktop ];
        home.stateVersion = "25.05";
      };
    };
  flake.modules.homeManager.desktop = { pkgs, ... }: {
    imports = with self.modules.homeManager; [
      general
      personalApps
      gaming
    ];
    home.packages = with pkgs; [
      nvtop
      stremio-linux-shell
    ];
    wayland.windowManager.hyprland.extraLuaFiles."10-host" = ./hyprland.lua;
    programs = {
      mullvad-vpn.enable = true;
      waybar.settings.main = {
        modules-left = [
          "tray"
          "clock"
          "cpu"
          "memory"
          "temperature"
          "hyprland/language"
        ];
        modules-right = [
          "pulseaudio"
          "network"
          "power-profiles-daemon"
          "custom/brightness"
          "custom/notification"
        ];
        temperature = {
          hwmon-path-abs = "/sys/devices/pci0000:00/0000:00:18.3/hwmon";
          input-filename = "temp1_input";
        };
        "custom/brightness" = {
          format = "{icon}  {percentage}%";
          format-icons = [
            "󰃞"
            "󰃝"
            "󰃠"
          ];
          exec = ''${pkgs.ddcutil}/bin/ddcutil getvcp 10 --terse | awk '{printf "{\"percentage\": %s}\n", $4}' '';
          return-type = "json";
          signal = 8;
          on-scroll-up = "${pkgs.ddcutil}/bin/ddcutil setvcp 10 + 5 && pkill -RTMIN+8 waybar";
          on-scroll-down = "${pkgs.ddcutil}/bin/ddcutil setvcp 10 - 5 && pkill -RTMIN+8 waybar";
          tooltip = false;
          interval = 60;
        };
      };
    };
  };
}
