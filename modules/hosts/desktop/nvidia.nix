{ ... }: {
  flake.modules.nixos.nvidia = { config, pkgs, ... }: {
    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement = {
        enable = true;
        finegrained = false;
      };
      open = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.latest;
    };
    services = {
      xserver.videoDrivers = [ "nvidia" ];
      lact.enable = true;
    };
    programs = {
      obs-studio.package = pkgs.obs-studio.override { cudaSupport = true; };
    };
  };
}
