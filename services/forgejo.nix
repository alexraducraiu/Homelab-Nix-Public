{ config, pkgs, lib, ... }:

{
  networking.hostName = "forgejo";

  services.postgresql = {
    enable = true;
    ensureDatabases = [ "forgejo" ];
    ensureUsers = [
      {
        name = "forgejo";
        ensureDBOwnership = true;
      }
    ];
  };

  services.forgejo = {
    enable = true;

    database = {
      type = "postgres";
      name = "forgejo";
      user = "forgejo";
    };

    lfs.enable = true;

    settings = {
      server = {
        DOMAIN = "forgejo";
        HTTP_PORT = 3000;
        ROOT_URL = "http://forgejo:3000/";
      };

      service = {
        DISABLE_REGISTRATION = true;
      };

      "repository.upload" = {
        ENABLED = true;
        FILE_MAX_SIZE = 5120; # 5 GB
        MAX_FILES = 500;
      };
    };
  };

}
