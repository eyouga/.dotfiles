{
  inputs,
  lib,
  ...
}:

{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.nixos-hardware.nixosModules.framework-11th-gen-intel
    ./disko-config.nix
    ./secure-boot.nix
    ./sleep.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/games.nix
    ../../modules/nixos/impermanence.nix
    ../../modules/nixos/maintenance.nix
    ../../modules/nixos/virtualisation.nix
    ../../modules/nixos/waydroid.nix
    ../../modules/wm/plasma.nix
  ];

  networking.hostName = "pac";
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  system.stateVersion = "27.05";

  boot = {
    initrd.availableKernelModules = [
      "xhci_pci"
      "thunderbolt"
      "nvme"
      "usb_storage"
      "sd_mod"
    ];
    kernelModules = {
      kvm-intel = true;
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  networking = {
    useDHCP = false;
    networkmanager.enable = true;
  };

  users.users.eyouga.extraGroups = [ "networkmanager" ];

  # What the root wipe would otherwise take, beyond what impermanence.nix keeps
  # on every host. /home is its own subvolume (disko-config.nix), so nothing of
  # eyouga's is listed here.
  environment.persistence."/persist".directories = [
    "/etc/NetworkManager/system-connections" # Wi-Fi networks and their passwords
    "/var/lib/NetworkManager" # leases, and the secret behind stable IPv6 addresses
    "/var/lib/bluetooth" # pairings
    "/var/lib/fprint" # enrolled fingerprints
    "/var/lib/sbctl" # the Secure Boot keys: lose them and no new generation boots
    "/var/lib/fwupd" # a firmware update staged for the next boot, and its result
    "/var/lib/upower" # battery history
    "/var/lib/power-profiles-daemon" # the chosen power profile
    "/var/lib/AccountsService" # the user's picture on the login screen
    "/var/lib/cups" # printers (desktop.nix)
    "/var/lib/netbird" # its identity as a peer (desktop.nix)
    "/var/lib/flatpak" # system-wide Flatpaks (desktop.nix)
    "/etc/coolercontrol" # its settings (desktop.nix)
    "/var/lib/libvirt" # VMs, their disks and TPM state (virtualisation.nix)
    "/var/lib/containers" # podman's images and volumes (virtualisation.nix)
    "/var/lib/waydroid" # the Android image and its data (waydroid.nix)
  ];
}
