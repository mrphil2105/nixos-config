{ ... }: {
  flake.modules.nixos.gaming = { config, pkgs, ... }: {
    programs = {
      steam = {
        enable = true;
        protontricks.enable = true;
        extraPackages = [ pkgs.hidapi ];
        extraCompatPackages = [
          pkgs.proton-ge-bin
          pkgs.nur.repos.vladexa.proton-cachyos
        ];
      };
      gamescope = {
        enable = true;
        enableWsi = true;
      };
      gamemode.enable = true;
    };
    environment.systemPackages = with pkgs; [
      wineWow64Packages.stable
      winetricks
    ];
    users.users.${config.my.username}.extraGroups = [ "gamemode" ];
    services.udev.extraRules = ''
      # LAMZU Maya X - USB and HIDRAW Access (Dongle & Wired)
      SUBSYSTEM=="usb", ATTRS{idVendor}=="373e", ATTRS{idProduct}=="001e", MODE="0666", GROUP="input", TAG+="uaccess"
      SUBSYSTEM=="usb", ATTRS{idVendor}=="373e", ATTRS{idProduct}=="001c", MODE="0666", GROUP="input", TAG+="uaccess"
      KERNEL=="hidraw*", ATTRS{idVendor}=="373e", ATTRS{idProduct}=="001e", MODE="0666", GROUP="input", TAG+="uaccess"
      KERNEL=="hidraw*", ATTRS{idVendor}=="373e", ATTRS{idProduct}=="001c", MODE="0666", GROUP="input", TAG+="uaccess"
    '';
    programs.gamescope.package = pkgs.gamescope.overrideAttrs (old: {
      # Fix blurry output
      NIX_CFLAGS_COMPILE = [ "-fno-fast-math" ];
      # Remove this patch for HDR ITM when gamescope issue #899 is fixed
      patches = old.patches ++ [ ./gamescope.patch ];
    });
  };
  flake.modules.homeManager.gaming = { pkgs, ... }: {
    home.packages = with pkgs; [
      prismlauncher
      satisfactorymodmanager
      wootility
    ];
    home.file.".local/lib/libgamemode.so".source = "${pkgs.gamemode.lib}/lib/libgamemode.so";
    programs.mangohud = {
      enable = true;
      settings = {
        preset = "1,-1,4";
        font_size = 18;
        hud_no_margin = true;
        alpha = 0.6;
        background_alpha = 0;
      };
    };
  };
}
