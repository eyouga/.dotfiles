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
    inputs.fjordlauncher.packages."${pkgs.stdenv.hostPlatform.system}".fjordlauncher
    inputs.zen-browser.packages."${stdenv.hostPlatform.system}".beta
    localsend
    qbittorrent
    scrcpy
    yt-dlp
  ];
}
