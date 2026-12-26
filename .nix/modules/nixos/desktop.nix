{ pkgs, ... }:
{
  imports = [
    ./configuration.nix
    ../desktop.nix
  ];

  environment.systemPackages = with pkgs; [
    anki
    beeper
    # The password manager, and the SSH agent: ~/.ssh/config points ssh at its socket.
    # By hand, once per machine: sign in, then turn on the SSH agent in its settings.
    bitwarden-desktop
    deezer-desktop
    deskflow # On the Mac it's a cask: brew.nix
    dnsmasq # For virtualisation
    hunspell
    hunspellDicts.en_US
    hunspellDicts.fr-moderne
    libreoffice-qt
    mtkclient # MediaTek phones in BROM mode: partition backups, bootloader unlock
    nextcloud-client
    obsidian
    proton-vpn
    thunderbird
    vesktop
  ];

  programs = {
    coolercontrol.enable = true;
    kdeconnect.enable = true;
    virt-manager.enable = true;
  };

  services.syncthing = {
    enable = true;
    group = "users";
    user = "eyouga";
    dataDir = "/home/eyouga/sync";
    configDir = "/home/eyouga/.config/syncthing";
  };

  # mtkclient without root: the logged-in user gets a MediaTek phone in BROM or
  # preloader mode (vendor 0e8d), as systemd already grants adb and fastboot. In
  # 70-, before systemd's 73-seat-late.rules turns the uaccess tag into an ACL
  # (services.udev.extraRules lands in 99-, too late). ModemManager would take the
  # phone's serial port for a modem and send it AT commands mid-handshake.
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/70-mediatek-download.rules" ''
      SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", TAG+="uaccess"
      ATTRS{idVendor}=="0e8d", ENV{ID_MM_DEVICE_IGNORE}="1"
    '')
  ];

  # The way to the house's network from away: the daemon, its CLI and tray app.
  services.netbird.enable = true;

  services.printing.enable = true;

  services.flatpak.enable = true;
}
