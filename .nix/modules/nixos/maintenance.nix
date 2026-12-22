{ config, lib, ... }:
let
  repo = "eyouga/.dotfiles";
in
{
  system.autoUpgrade = {
    enable = true;
    dates = "02:00";
    randomizedDelaySec = "45min";
  };
  # Builds the exact commit the default branch is on. Given an unpinned github:
  # flake, Nix falls back to its cached copy when GitHub can't be reached: it
  # rebuilds the running config, and the unit succeeds having deployed nothing.
  # A pinned commit it never fetched has no cached copy, so the unit fails. The
  # deployed commit is left in the runtime directory, for what follows the upgrade.
  systemd.services.nixos-upgrade = {
    serviceConfig = {
      RuntimeDirectory = "nixos-upgrade";
      RuntimeDirectoryPreserve = true;
    };
    script = lib.mkForce ''
      set -o pipefail
      rev=$(git ls-remote --exit-code https://github.com/${repo}.git HEAD | cut -f1) || {
        echo "GitHub unreachable, nothing deployed; the next run tries again" >&2
        exit 1
      }
      ${config.system.build.nixos-rebuild}/bin/nixos-rebuild switch --print-build-logs \
        --flake "github:${repo}/$rev?dir=.nix"
      echo "$rev" >"$RUNTIME_DIRECTORY/rev"
    '';
  };
  # Garbage collection: programs.nh.clean in ../configuration.nix, for every host.
  nix.optimise = {
    automatic = true;
    dates = [ "03:45" ];
  };
}
