{
  inputs,
  config,
  lib,
  ...
}:

let
  inherit (lib)
    elemAt
    filter
    length
    listToAttrs
    nameValuePair
    splitString
    unique
    ;

  # The only place a tap is spelled out by hand.
  #
  # Key is the Homebrew tap name, i.e. the "owner/tap" you write inside a
  # fully-qualified package such as "magnuspladsen/tap/proton-ish".
  # The git repo nix-homebrew actually clones is "owner/homebrew-tap".
  #
  # Adding a tap = one flake input + one line here. Everything below is derived.
  tapSources = {
    "homebrew/core" = inputs.homebrew-core;
    "homebrew/cask" = inputs.homebrew-cask;
    "magnuspladsen/tap" = inputs.magnuspladsen-tap;
    "deskflow/tap" = inputs.deskflow-tap;
  };

  # Homebrew trusts these out of the box and rejects `brew trust` on them.
  # They also stay tapped unconditionally: dropping homebrew/core would make
  # nix-homebrew fall back to the Homebrew API instead of the pinned checkout.
  officialTaps = [
    "homebrew/core"
    "homebrew/cask"
  ];

  # The module system coerces bare strings into submodules, so every entry
  # of homebrew.{brews,casks} has a `.name`, whatever spelling was used.
  brewNames = map (b: b.name) config.homebrew.brews;
  caskNames = map (c: c.name) config.homebrew.casks;

  # "owner/tap/pkg" comes from a third-party tap; a bare "pkg" comes from core/cask.
  isQualified = name: length (splitString "/" name) == 3;
  tapOf =
    name:
    let
      p = splitString "/" name;
    in
    "${elemAt p 0}/${elemAt p 1}";

  qualifiedBrews = filter isQualified brewNames;
  qualifiedCasks = filter isQualified caskNames;

  # Exactly the taps the current package lists need — add a cask, the tap
  # appears; drop the last cask from a tap and the tap disappears with it.
  usedTaps = unique (officialTaps ++ map tapOf (qualifiedBrews ++ qualifiedCasks));

  unknownTaps = filter (t: !(tapSources ? ${t})) usedTaps;

  # "owner/tap" -> "owner/homebrew-tap", the key nix-homebrew.taps expects.
  repoKey =
    tap:
    let
      p = splitString "/" tap;
    in
    "${elemAt p 0}/homebrew-${elemAt p 1}";
in

{
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  assertions = [
    {
      assertion = unknownTaps == [ ];
      message = ''
        These taps are referenced by homebrew.brews/casks but are not in
        `tapSources` in modules/darwin/brew.nix:
          ${lib.concatStringsSep "\n  " unknownTaps}
        For each one, add a flake input pointing at github:<owner>/homebrew-<tap>
        with `flake = false;`, then map it in `tapSources`.
      '';
    }
  ];

  nix-homebrew = {
    enable = true;
    autoMigrate = true;
    enableRosetta = false;
    user = "eyouga";
    taps = listToAttrs (map (t: nameValuePair (repoKey t) tapSources.${t}) usedTaps);
    mutableTaps = false;
  };

  homebrew = {
    enable = true;
    user = "eyouga";
    onActivation.autoUpdate = false;
    onActivation.upgrade = true;
    onActivation.cleanup = "zap";
    brews = [
      {
        name = "syncthing";
        restart_service = true;
      }
      "mas"
    ];
    taps = usedTaps;
    casks = [
      "activitywatch"
      "amethyst"
      # Updates itself, with no setting to stop it: a cask lets it, the Nix
      # store doesn't.
      "beeper"
      # On Homebrew like keepassxc below: its AutoFill credential provider, and
      # the app group it shares with its extensions, are entitlements Apple
      # grants only to Bitwarden's own team (LTZ2PFU5D6). It is also the SSH
      # agent: ~/.ssh/config points ssh at its socket.
      "bitwarden"
      "claude"
      "deezer"
      # Deskflow's own tap: its releases are signed and notarized, so the
      # Accessibility grant survives updates. nixpkgs' macOS build is neither,
      # and needed an overlay to run at all.
      "deskflow/tap/deskflow"
      "eclipse-ide"
      "ente-auth"
      "equinox"
      "gimp"
      "hermes-desktop"
      "highball"
      "karabiner-elements"
      "kdenlive"
      # On Homebrew because nixpkgs signs macOS apps ad hoc, with no team or
      # entitlements: Touch ID unlock needs keychain group
      # G2S7P7J672.org.keepassxc.keepassxc, honoured only for that team's
      # signature (NixOS/nixpkgs#241103). Nix can't fix it: it would need
      # KeePassXC's key.
      "keepassxc"
      # On Homebrew for its menu bar app: nix-darwin's module only runs the daemon
      # and CLI. The cask brings its own of both, so services.netbird stays off here.
      "netbird-app"
      "nextcloud"
      "magnuspladsen/tap/proton-ish"
      # On Homebrew for keepassxc's reason: it ships a system extension.
      "protonvpn"
      "rstudio"
      "steam"
      "steamcmd"
      # On Homebrew because macOS's Local Network permission goes by the main
      # executable's UUID and signing identifier. nixpkgs signs it ad hoc as
      # `trilium`, and with that build the grant never applied: it couldn't
      # reach its sync server on the LAN (home-ops' apps/trilium). Upstream's
      # release is signed and notarized as com.electron.trilium-notes. If sync
      # fails with ERR_ADDRESS_UNREACHABLE after an update, turn Trilium off
      # and on under Privacy & Security > Local Network: macOS then looks its
      # executable up again.
      "trilium-notes"
      "vorssaint"
    ];
    masApps = {
      "Canal+" = 694580816;
      Whatsapp = 310633997;
    };
  };
}
