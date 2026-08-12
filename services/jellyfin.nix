{ config, pkgs, lib, ... }:

{
  networking.hostName = "jellyfin";

  environment.systemPackages = with pkgs; [
    jellyfin
    jellyfin-ffmpeg
  ];

  services.jellyfin = {
    enable = true;
    openFirewall = true;
    user = "jellyfin";
    group = "jellyfin";
    dataDir   = "/var/lib/jellyfin";
    configDir = "/var/lib/jellyfin/config";
    cacheDir  = "/var/cache/jellyfin";
    logDir    = "/var/log/jellyfin";
  };

  # Media NFS share
  fileSystems."/media/MEDIA" = {
    device = "10.42.0.10:/MEDIA";
    fsType = "nfs";
    options = [
      "_netdev"
      "noatime"
      "x-systemd.automount"
    ];
  };

}
