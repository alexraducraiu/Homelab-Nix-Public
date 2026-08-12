{
  networking.hostName = "tailscale";

  services.tailscale = {
    enable = true;
    openFirewall = true;

    # Enable kernel routing support
    useRoutingFeatures = "server";

    extraSetFlags = [
      "--advertise-routes=10.42.0.0/24"
      "--advertise-exit-node"
    ];

    extraDaemonFlags = [
      "--no-logs-no-support"
    ];
  };
}
