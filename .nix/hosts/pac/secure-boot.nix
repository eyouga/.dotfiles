# Secure Boot on pac with keys of its own, and the disk's TPM unlock that leans
# on it. What can't be in git (the keys, the firmware settings, the TPM
# enrolment) is in README.md, with the way back when one of them breaks.
{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  # lanzaboote installs systemd-boot itself, signed, with each generation
  # behind a signed stub that checks its kernel and initrd by hash.
  boot.loader.systemd-boot.enable = lib.mkForce false;
  # No editing the kernel's command line at the boot menu (lanzaboote reads this
  # one): anyone at the keyboard could otherwise add init=/bin/sh, a root shell
  # once the disk is open, without the login password.
  boot.loader.systemd-boot.editor = false;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl"; # persisted (configuration.nix)
  };

  # The TPM hands over the disk's key with the PIN, and only after a boot that
  # Secure Boot checked against these keys (PCR 7). Otherwise, or with no TPM
  # enrolment yet, the passphrase is asked for as before.
  boot.initrd.luks.devices.crypted.crypttabExtraOpts = [ "tpm2-device=auto" ];

  environment.systemPackages = [ pkgs.sbctl ];
}
