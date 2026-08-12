{ config, pkgs, lib, ... }:

{
  networking.hostName = "trilium";

  services.trilium-server = {
    enable = true;
    
    dataDir = "/var/lib/trilium";
    host = "0.0.0.0";
    port = 8080;
  };

}
