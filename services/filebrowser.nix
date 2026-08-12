{ config, pkgs, lib, ... }:

{
  networking.hostName = "filebrowser";

  users.users.filebrowser = {
    extraGroups = [ "filebrowser" ];
  };

  # NFS mount from OMV
  fileSystems."/mnt/storage" = {
    device = "10.42.0.10:/STORAGE";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };

  # File Browser
  services.filebrowser = {
    enable = true;
    user = "filebrowser";
    group = "users";
    openFirewall = false;

    settings = {
      address = "0.0.0.0";
      port = 8080;

      root = "/mnt/storage";
      database = "/var/lib/filebrowser/filebrowser.db";
    };
  };
}
