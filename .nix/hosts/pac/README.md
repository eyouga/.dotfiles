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

UEFI. lanzaboote (`secure-boot.nix`) installs systemd-boot signed with pac's own
keys, and boots each generation through a signed stub that checks its kernel and
initrd by hash; `sudo sbctl verify` lists what is signed. The keys were made on
2026-12-18 with `sudo sbctl create-keys`, into `/var/lib/sbctl` (persisted).
TEMPORARY: until the keys are enrolled in the firmware and a TPM + PIN unlock is
set up: Secure Boot is off, and the LUKS passphrase typed at every boot is the
only key.

Checked on 2026-12-18:

- The root is wiped at boot: a file left in `/var/tmp` was gone, one in `~` kept.
- Booted through the stub: `bootctl status` shows `lanzastub` as Current Stub.
- With no TPM enrolment, the passphrase is asked for as before.

## Sleep

`sleep.nix` sets what the lid and the sleep states do. Checked on 2026-12-18, in
a Plasma session:

- Closing the lid suspends (deep), as suspend-then-hibernate.
- Hibernate, then resume after a wrong passphrase: the session came back, 7.5
  minutes after it went down. How long the prompt itself waited isn't logged:
  stage 1's journal is lost when the image loads.
- Not yet seen: the switch from suspend to hibernate an hour after the lid
  closes.

## Install

From the eyouga live ISO, logged in as eyouga (passwordless sudo), on mains power.
Run as written on 2026-12-07: about 35 minutes for `nixos-install`, most of it
downloading.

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

5. Reboot without the stick, then link the dotfiles. Before or after the first
   Plasma login: none of the files Plasma writes then is in the repository
   (checked 2026-12-07). `--no-folding`, or stow links whole folders such as
   `~/.config/nvim` into the repository, and whatever an app writes there next
   lands in git's working tree:

   ```sh
   cd ~/.dotfiles && stow --no-folding .
   ```

## Changing the LUKS passphrase

No reinstall needed: add the new passphrase in a free keyslot, check it, then
remove the old one's slot (`sudo cryptsetup luksDump "$P"` lists them). Run on
2026-12-07 from the live ISO, slot 0 to slot 1, after a rehearsal on a throwaway
image; not yet run from pac itself, where the volume is open while it changes.

```sh
P=/dev/disk/by-partlabel/disk-nvme-luks
sudo cryptsetup luksAddKey --new-key-slot 1 "$P"   # the old passphrase, then the new one twice
sudo cryptsetup open --test-passphrase --key-slot 1 "$P" && echo new passphrase works
sudo cryptsetup luksKillSlot "$P" 0                # asks for a remaining passphrase
```

## Updates

Every night at 02:00 the system upgrades itself from this repository on GitHub
(`../../modules/nixos/maintenance.nix`), or at the next wake if it was asleep. A
change that isn't pushed is undone.
