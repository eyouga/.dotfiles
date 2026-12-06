# Sleep on pac: suspend when the lid closes, then hibernate into the swapfile
# (disko-config.nix) if it stays shut. While a Plasma session runs, Plasma's
# own power settings decide what the lid does; logind's below apply at the
# login screen and on a console. Both reach the same sleep states, which
# systemd's settings below shape.
#
# Resume needs nothing here: when it hibernates, systemd writes where the image
# is into an EFI variable (HibernateLocation), and stage 1 reads it back.
# impermanence.nix waits for that resume before it wipes the root.
#
# The firmware offers two suspend modes (cat /sys/power/mem_sleep): s2idle,
# the kernel's default, and deep (S3), which powers down more of the machine.
# TEMPORARY: until both are measured on pac (battery lost over a night
# suspended): deep is a first guess.
_: {
  systemd.sleep.settings.Sleep = {
    # Suspended, the LUKS key stays in RAM; hibernated, the machine is off and
    # the disk locked. An hour, then, on mains too (HibernateOnACPower keeps
    # its default): waking from it asks for the disk's key again.
    HibernateDelaySec = "1h";
    MemorySleepMode = "deep";
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
    HandleLidSwitchDocked = "ignore"; # an external screen in use
  };
}
