{ pkgs, ... }:
{
  imports = [
    ./configuration.nix
    ../desktop.nix
  ];

  environment.systemPackages = with pkgs; [
    android-studio
    anki-bin
    discord
    iina
    intellij-idea
    libreoffice-bin
    protonmail-desktop
    trilium-desktop
    # maccy
    # obsidian
  ];
}
