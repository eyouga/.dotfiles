{ config, ... }:
let
  client = config.services.netbird.clients.home;
in
{
  # def-jam is NetBird's routing peer: a peer away from home reaches the LAN
  # through it. The server runs in the cluster (home-ops, apps/netbird); NixOS
  # knows only this client. Which network it routes is set in NetBird.
  services.netbird = {
    # IP forwarding, for the LAN route (k3s turns it on too).
    useRoutingFeatures = "server";
    clients.home = {
      port = 51820;
      # Closed: the stateful firewall lets hole punching's replies in, and
      # def-jam's public IPv6 address stays closed (network.nix). A peer that
      # can't punch through goes through the relay, on the same server.
      openFirewall = false;
      environment.NB_MANAGEMENT_URL = "https://netbird.eyouga.fr";
      config = {
        # def-jam is on the LAN it routes: it takes no routes from NetBird,
        # and keeps its own DNS (network.nix: not blocky).
        DisableClientRoutes = true;
        DisableDNS = true;
      };
      # A one-off setup key: once used, the peer's identity lives in its state
      # directory, persisted below, and the key is spent.
      login = {
        enable = true;
        setupKeyFile = config.sops.secrets.netbird-setup-key.path;
      };
    };
  };
  sops.secrets.netbird-setup-key = { };

  # Management at Traefik on the LAN, not out through the router. STUN is on
  # another address (UDP, which Traefik doesn't carry), so def-jam learns no
  # public address of its own: peers punch through to it or use the relay.
  networking.hosts."192.168.1.201" = [ "netbird.eyouga.fr" ];

  environment.persistence."/persist".directories = [ client.dir.state ];
}
