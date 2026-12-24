{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./configuration.nix
  ];
  environment.systemPackages = with pkgs; [
    android-tools
    # nixpkgs turns its self-updater off: it moves with the flake lock.
    claude-code
    inputs.fjordlauncher.packages."${pkgs.stdenv.hostPlatform.system}".fjordlauncher
    inputs.zen-browser.packages."${stdenv.hostPlatform.system}".beta
    localsend
    qbittorrent
    scrcpy
    yt-dlp
  ];

  # NetBird's server (home-ops' apps/netbird). `netbird up` reads it; without it a
  # new machine enrols with NetBird's own cloud. The tray app doesn't read it. The
  # client is in nixos/desktop.nix, and a cask on the Mac (darwin/brew.nix).
  environment.variables.NB_MANAGEMENT_URL = "https://netbird.eyouga.fr";
}
