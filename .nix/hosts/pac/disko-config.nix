# pac's one disk: LUKS, then btrfs. The root subvolume is wiped at every boot
# (../../modules/nixos/impermanence.nix); /home, /nix and /persist are kept, and
# /swap holds the swapfile hibernation writes to. README.md says how to install.
#
# The disk is named by-id, never /dev/nvme0n1: the installer's USB stick can
# take a name too. The installer lists them: ls -l /dev/disk/by-id
let
  btrfsOpts = [
    "compress=zstd"
    "noatime"
  ];
in
{
  disko.devices.disk.nvme = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-CT1000P3PSSD8_2239E66FCC06"; # Crucial P3 1 TB
    content = {
      type = "gpt";
      partitions = {
        # 1 G like def-jam's: every generation's kernel and initrd live here,
        # with systemd-boot and with lanzaboote alike.
        ESP = {
          label = "boot";
          name = "ESP";
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        luks = {
          size = "100%";
          content = {
            # LUKS2 (cryptsetup's default), which TPM enrolment needs. The
            # passphrase is asked for when disko runs.
            type = "luks";
            name = "crypted";
            settings = {
              allowDiscards = true;
              bypassWorkqueues = true;
            };
            content = {
              type = "btrfs";
              extraArgs = [
                "-L"
                "nixos"
                "-f"
              ];
              subvolumes = {
                "/root" = {
                  mountpoint = "/";
                  mountOptions = btrfsOpts;
                };
                # Kept, unlike def-jam's: Plasma and desktop apps keep their
                # state all over ~/.config and ~/.local, too much to list.
                "/home" = {
                  mountpoint = "/home";
                  mountOptions = btrfsOpts;
                };
                "/nix" = {
                  mountpoint = "/nix";
                  mountOptions = btrfsOpts;
                };
                "/persist" = {
                  mountpoint = "/persist";
                  mountOptions = btrfsOpts;
                };
                # As big as the RAM (62.6 GiB), so hibernation never runs out
                # of room whatever is in memory. Inside LUKS like the rest:
                # the hibernation image holds everything that was in RAM.
                "/swap" = {
                  mountpoint = "/.swapvol";
                  swap.swapfile.size = "64G";
                };
              };
            };
          };
        };
      };
    };
  };
}
