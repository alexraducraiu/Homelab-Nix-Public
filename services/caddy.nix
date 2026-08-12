{ config, pkgs, lib, ... }:

{
  networking.hostName = "caddy";

  environment.systemPackages = with pkgs; [
    util-linux
    ddclient
    socat
  ];

  services.caddy = {
      enable = true;
      package = pkgs.caddy;
    
      configFile = pkgs.writeText "Caddyfile" ''
        {
          email admin@example.com
          log {
            output file /var/log/caddy/access.log
            format json
          }
        }
    
        import sites/*
      '';
   };

  services.ddclient = {
    enable = true;
    package = pkgs.ddclient;

    extraConfig = ''
      use=web
      web=https://api.ipify.org
      cache=/var/lib/ddclient/ddclient.cache

      protocol=cloudflare
      zone=example.com
      login=token
      password=REPLACE_WITH_CLOUDFLARE_TOKEN
      watch.example.com
      music.example.com
      audiobooks.example.com
    '';
  };


  systemd.services.socat-minecraft = {
  description = "Socat TCP Relay to Minecraft VM";
  after = [ "network.target" ];
  wantedBy = [ "multi-user.target" ];
  serviceConfig = {
      ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:25565,reuseaddr,fork TCP:10.42.0.105:25565";
      Restart = "always";
      RestartSec = 2;
      User = "nobody";
      };
  };

  systemd.services."socat-wireguard" = {
  description = "Socat UDP Relay to WireGuard VM";
  after = [ "network.target" ];
  wantedBy = [ "multi-user.target" ];
  serviceConfig = {
    ExecStart = "${pkgs.socat}/bin/socat UDP-LISTEN:52921,reuseaddr,fork UDP:10.42.0.198:52921";
    Restart = "always";
    RestartSec = 2;
    User = "nobody";
    };
  };


  environment.etc."caddy/sites/jellyfin.caddy".text = ''
    watch.example.com {
        reverse_proxy http://10.42.0.104:8096

        log {
            output file /var/log/caddy/watch.log
            format json
        }
    }
  '';

  environment.etc."caddy/sites/searxng.caddy".text = ''
    search.example.com {
        reverse_proxy http://10.42.0.106:8888
        encode gzip
        header {
          Referrer-Policy "no-referrer"
          X-Content-Type-Options "nosniff"
          X-Frame-Options "DENY"
          X-Robots-Tag "noindex, nofollow"
        }
        log {
          output file /var/log/caddy/search.log
          format json
        }
      }
  '';

  environment.etc."caddy/sites/wiki.caddy".text = ''                                                                               
    wiki.example.com {
        reverse_proxy http://10.42.0.102:3000
        log {
          output file /var/log/caddy/wiki.log
          format json
        }
      }
  '';

  environment.etc."caddy/sites/music.caddy".text = ''                                                                               
    music.example.com {
        reverse_proxy http://10.42.0.107:4533
        log {
          output file /var/log/caddy/music.log
          format json
        }
      }
  '';

  environment.etc."caddy/sites/audiobooks.caddy".text = ''                                                                               
    audiobooks.example.com {
        reverse_proxy http://10.42.0.107:13378
        log {
          output file /var/log/caddy/audiobooks.log
          format json
        }
      }
  '';


}
