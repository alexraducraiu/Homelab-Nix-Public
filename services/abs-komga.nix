{ config, pkgs, lib, ... }:

{
  networking.hostName = "abs-komga";

  # NFS mount from OMV
  fileSystems."/media/AUDIOBOOKSHELF" = {
    device = "10.42.0.10:/AUDIOBOOKSHELF";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };

  # NFS mount from OMV
  fileSystems."/media/KOMGA" = {
    device = "10.42.0.10:/KOMGA";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };

  # Audiobookshelf
  services.audiobookshelf = {
    enable = true;
    user = "audiobookshelf";
    group = "users";
    openFirewall = true;
    host = "0.0.0.0";
    port = 13378;
    dataDir = "audiobookshelf";   # metadata + DB
  };

  # Komga
  services.komga = {
    enable = true;
    user = "komga";
    group = "users";
    stateDir = "/var/lib/komga";
    openFirewall = true;
    settings = {
      server.port = 25600;
    };
  };
}
