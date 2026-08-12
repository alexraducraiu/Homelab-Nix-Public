{ config, pkgs, lib, ... }:

{
  networking.hostName = "zoneminder";

  # Zoneminder service
  services.zoneminder = {
    enable = true;
    storageDir = "/media/ZONEMINDER"; # DB + metadata
    webserver = "nginx";
    port = 8095;
    database.username = "zoneminder";
    database.createLocally = true;
  };

  # Zoneminder NFS share
  fileSystems."/media/ZONEMINDER" = {
    device = "10.42.0.10:/ZONEMINDER";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };


}
