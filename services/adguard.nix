{ config, pkgs, lib, ... }:

{
  networking.hostName = "adguard";

  services.adguardhome = {
    enable = true;
    allowDHCP = false;
    openFirewall = true;
    mutableSettings = true;

    host = "10.42.0.53";   # VM LAN IP
    port = 3000;             # Admin UI port

    settings = {
      dns = {
        bind_host = "0.0.0.0";
        port = 53;

        upstream_dns = [
          # Forward unqualified hostnames (no dots) to the router
          "[//]10.42.0.1"

          # Forward reverse lookups for 10.42.0.x to router too
          "[/0.42.10.in-addr.arpa/]10.42.0.1"

          # Primary encrypted resolver
          "https://dns.quad9.net/dns-query"
        ];

        bootstrap_dns = [
          "10.42.0.1"
        ];

      };

      filters = [
        {
          name = "Hagezi Pro";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
          enabled = true;
        }

        {
          name = "Hagezi Threat Intelligence Feeds";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/tif.txt";
          enabled = true;
        }

        {
          name = "Hagezi Fake";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/fake.txt";
          enabled = true;
        }

        {
          name = "Hagezi Popup Ads";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/popupads.txt";
          enabled = true;
        }
      ];

      statistics = {
        enabled = true;
        interval = "2160h";  # 90 days
        ignored = [];
      };

    };
  };
}
