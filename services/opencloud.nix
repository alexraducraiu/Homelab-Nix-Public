{ config, pkgs, lib, ... }:

{
  networking.hostName = "opencloud";

  users.users.opencloud = {
    extraGroups = [ "opencloud" ];
  };


  # NFS mount
  fileSystems."/mnt/storage" = {
    device = "10.42.0.10:/CLOUD";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };

  # OpenCloud
  services.opencloud = {
    enable = true;
    user = "opencloud";
    group = "users";
    
    address = "0.0.0.0";
    port = 9200;
    url = "https://cloud.example.com";
    
    stateDir = "/var/lib/opencloud";
    environmentFile = "/run/secrets/opencloud.env";

    environment = {
      PROXY_TLS = "false";  # Disable TLS - Traefik handles SSL termination
      OCIS_BASE_DATA_PATH = "/mnt/storage";
    };

    settings = {

    };
  };
}
