_: {
  system.autoUpgrade = {
    enable = true;
    flake = "github:eyouga/.dotfiles?dir=.nix";
    flags = [
      "--print-build-logs"
    ];
    dates = "02:00";
    randomizedDelaySec = "45min";
  };
  # Garbage collection: programs.nh.clean in ../configuration.nix, for every host.
  nix.optimise = {
    automatic = true;
    dates = [ "03:45" ];
  };
}
