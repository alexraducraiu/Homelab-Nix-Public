{ config, pkgs, lib, ... }:

{
  networking.hostName = "sftpgo";

  # Force sftpgo UID/GID to match OMV (1000)
  users.groups.sftpgo = {
    gid = 1000;
  };

  users.users.sftpgo = {
    uid = 1000;
    group = "sftpgo";
    isSystemUser = true;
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

  services.sftpgo = {
    enable = true;

    dataDir = "/var/lib/sftpgo";

    user = "sftpgo";
    group = "sftpgo";

    extraReadWriteDirs = [
      "/mnt/storage"
    ];

    settings = {
      ftpd.bindings = [ ];
      sftpd.bindings = [ ];

      # Web UI (LAN only by convention, not enforced)
      httpd.bindings = [
        {
          address = "0.0.0.0";
          port = 8080;

          enable_web_admin = true;
          enable_web_client = true;
        }
      ];

      # WebDAV (public via Traefik)
      webdavd.bindings = [
        {
          address = "0.0.0.0";
          port = 8081;
        }
      ];
    };
  };

}
