# pac

The laptop: a Plasma desktop like biggie, with a root wiped at every boot like
def-jam's, encrypted, and able to hibernate.

## Hardware

- Framework Laptop 13, 11th Gen Intel (i7-1165G7, Iris Xe), 64 GB of RAM, Crucial
  P3 1 TB NVMe. nixos-hardware's `framework-11th-gen-intel` module covers the
  fingerprint reader (Goodix `27c6:609c`), the brightness keys, the NVMe's power
  and the headphone jack.
- Intel AX210 for Wi-Fi and Bluetooth.
- TPM 2.0 on its own chip (Nuvoton `NPCT`), not inside the CPU.

## Disk

`disko-config.nix` defines it: LUKS, then btrfs with a root wiped at every boot,
`/home`, `/nix`, `/persist`, and a 64 G swapfile for hibernation. What survives the
wipe is listed in `../../modules/nixos/impermanence.nix` and in
`configuration.nix`.

## Boot

UEFI, systemd-boot. `sleep.nix` sets what the lid and the sleep states do.
TEMPORARY: until lanzaboote and a TPM + PIN unlock are set up: Secure Boot is off,
and the LUKS passphrase typed at every boot is the only key.

## Install

From the eyouga live ISO, logged in as eyouga (passwordless sudo), on mains power.
TEMPORARY: until it has been run once: this procedure is not yet rehearsed.

1. Erase the whole NVMe, the blocks a previous, unencrypted system left behind
   included (block-erase sanitize; nothing on it survives):

   ```sh
   sudo nvme sanitize /dev/nvme0 --sanact=2
   sudo nvme sanitize-log /dev/nvme0   # repeat until it reports completion
   ```

2. Fetch this flake, then partition, encrypt and mount at `/mnt`. disko asks for
   the LUKS passphrase, which belongs in the password manager:

   ```sh
   git clone https://github.com/eyouga/.dotfiles /tmp/dotfiles
   sudo disko --mode destroy,format,mount --flake /tmp/dotfiles/.nix#pac
   ```

3. The login password, hashed, where `impermanence.nix` reads it:

   ```sh
   sudo install -d -m 0700 /mnt/persist/passwords
   mkpasswd -m yescrypt | sudo tee /mnt/persist/passwords/eyouga > /dev/null
   ```

4. The flake where nh looks for it, then the system:

   ```sh
   sudo git clone https://github.com/eyouga/.dotfiles /mnt/home/eyouga/.dotfiles
   sudo chown -R 1000:100 /mnt/home/eyouga
   sudo nixos-install --flake /mnt/home/eyouga/.dotfiles/.nix#pac --no-root-passwd
   ```

5. Reboot without the stick. Before the first Plasma login, from a console, link
   the dotfiles. `--no-folding`, because with no `~/.config` yet stow would link
   the whole folder into the repository:

   ```sh
   cd ~/.dotfiles && stow --no-folding .
   ```

## Updates

Every night at 02:00 the system upgrades itself from this repository on GitHub
(`../../modules/nixos/maintenance.nix`), or at the next wake if it was asleep. A
change that isn't pushed is undone.
