# Sleep on pac: suspend when the lid closes, then hibernate into the swapfile
# (disko-config.nix) if it stays shut. logind's settings below act at the login
# screen and on a console; while a Plasma session runs, Plasma holds the lid and
# acts on its own settings, set below to match. Both reach the sleep states that
# systemd's settings shape.
#
# Resume: when it hibernates, systemd writes where the image is into an EFI
# variable (HibernateLocation), and stage 1 reads it back. impermanence.nix
# waits for that resume before it wipes the root.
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

  # With the image's location from that EFI variable, stage 1 waits only 2
  # minutes for the disk that holds it: a passphrase typed later, or retyped,
  # boots fresh and the hibernated session is lost. That disk holds / too, so
  # boot waits for it regardless.
  boot.kernelParams = [ "resumeflags=x-systemd.device-timeout=infinity" ];

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend-then-hibernate";
    HandleLidSwitchDocked = "ignore"; # an external screen in use
  };

  # Plasma's sleep, for each of its power profiles: SleepMode 3 is suspend then
  # hibernate (PowerDevil's SleepMode enum); its default, 1, suspends with no
  # end. In /etc/xdg, a default that System Settings (~/.config/powerdevilrc)
  # can still override.
  environment.etc."xdg/powerdevilrc".text = ''
    [AC][SuspendAndShutdown]
    SleepMode=3

    [Battery][SuspendAndShutdown]
    SleepMode=3

    [LowBattery][SuspendAndShutdown]
    SleepMode=3
  '';
}
