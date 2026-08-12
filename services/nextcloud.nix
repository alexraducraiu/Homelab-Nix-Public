{ config, pkgs, lib, ... }:
{
  networking.hostName = "nextcloud";

  # Storage (NFS from OMV)
  fileSystems."/mnt/storage" = {
    device = "10.42.0.10:/STORAGE";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };

  # Database (local MariaDB)
  services.mysql = {
    enable = true;
    package = pkgs.mariadb;
    ensureDatabases = [ "nextcloud" ];
    ensureUsers = [
      {
        name = "nextcloud";
        ensurePermissions = {
          "nextcloud.*" = "ALL PRIVILEGES";
        };
      }
    ];
  };

  services.redis.servers."" = {
    enable = true;
    bind = "127.0.0.1";
    port = 6379;
  };

  # Nextcloud
  services.nextcloud = {
    enable = true;
    package = pkgs.nextcloud32;   # increment major versions one at a time
    hostName = "nextcloud.example.internal";
    datadir = "/mnt/storage/nextcloud";
    https = false;                # Traefik handles TLS termination
    configureRedis = true;
    maxUploadSize = "2G";

    config = {
      adminuser    = "admin";
      adminpassFile = "/run/secrets/nextcloud-admin-pass";

      dbtype = "mysql";
      dbhost = "/run/mysqld/mysqld.sock";  # unix socket — no password required
      dbname = "nextcloud";
      dbuser = "nextcloud";
    };

    settings = {
      trusted_domains = [
        "nextcloud.example.internal"
      ];
      trusted_proxies = [
        "10.42.0.20"   # Traefik VM IP
      ];
      overwriteprotocol = "https";   # clients see HTTPS even though nginx speaks HTTP
      default_phone_region = "RO";
    };

    secretFile = "/run/secrets/nextcloud-secrets.json";
  };

  services.nginx = {
    enable = true;
    virtualHosts."nextcloud.example.internal" = {
      listen = [
        { addr = "127.0.0.1"; port = 8080; }
      ];
    };
  };
}
