{ config, pkgs, ... }:

{
  networking.hostName = "rustdesk";

  services.rustdesk-server = {
    enable = true;
    signal.enable = true;
    relay.enable = true;
    openFirewall = false;

    signal.relayHosts = [
      "10.42.0.86"
    ];
  };

}
