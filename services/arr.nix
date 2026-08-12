{ config, pkgs, lib, ... }:

{
  networking.hostName = "arr";

  #### NFS mount from OMV ####
  # MEDIA SSD
  fileSystems."/media/MEDIA" = {
    device = "10.42.0.10:/MEDIA";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };

  # TORRENT SSD
  fileSystems."/media/TORRENT" = {
    device = "10.42.0.10:/TORRENT";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };
  
  #### qBittorrent ####
  services.qbittorrent = {
    enable = true;
    user = "qbittorrent";
    group = "users";
    webuiPort = 8080;
    torrentingPort = 51413;
    openFirewall = true;
  };


  #### Prowlarr ####
  services.prowlarr = {
    enable = true;
    dataDir = "/var/lib/prowlarr";
    openFirewall = true;
    settings.server.port = 9696;
    settings.log.analyticsEnabled = false;
  };


  #### Sonarr ####
  services.sonarr = {
    enable = true;
    dataDir = "/var/lib/sonarr";
    openFirewall = true;
    group = "users";
    settings.server.port = 8989;
    settings.log.analyticsEnabled = false;
  };


  #### Radarr ####
  services.radarr = {
    enable = true;
    dataDir = "/var/lib/radarr";
    openFirewall = true;
    group = "users";
    settings.server.port = 7878;
    settings.log.analyticsEnabled = false;
  };


  #### Jellyseer ####
  services.jellyseerr = {
    enable = true;
    port = 5055;
    openFirewall = true;
    configDir = "/var/lib/jellyseerr";
  };
}
