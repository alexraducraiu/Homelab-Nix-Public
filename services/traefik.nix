{ config, pkgs, lib, ... }:

{
  networking.hostName = "traefik";

  security.sudo.wheelNeedsPassword = lib.mkForce true;

  environment.systemPackages = with pkgs; [
    util-linux
    ddclient
    socat
    cloudflared
    authelia
    goaccess
  ];

  # --------------------------
  # TRAEFIK CONFIG
  # --------------------------
  services.traefik = {
    enable = true;
  
    staticConfigOptions = {
      entryPoints = {
        web = {
          address = "127.0.0.1:80"; # Only accept from cloudflared
          http.redirections.entrypoint = {
            to = "websecure";
            scheme = "https";
          };
        };
  
        websecure = {
          address = "127.0.0.1:443"; # Only accept from cloudflared
          forwardedHeaders = {
            trustedIPs = [
              "127.0.0.1/32"  # Trust localhost (cloudflared)
              "173.245.48.0/20" "103.21.244.0/22" "103.22.200.0/22"
              "103.31.4.0/22" "141.101.64.0/18" "108.162.192.0/18"
              "190.93.240.0/20" "188.114.96.0/20" "197.234.240.0/22"
              "198.41.128.0/17" "162.158.0.0/15" "104.16.0.0/13"
              "104.24.0.0/14" "172.64.0.0/13" "131.0.72.0/22"
              # IPv6
              "2400:cb00::/32" "2606:4700::/32" "2803:f800::/32"
              "2405:b500::/32" "2405:8100::/32" "2a06:98c0::/29"
              "2c0f:f248::/32"
            ];
          };
        };
  
        traefik = {
          address = "127.0.0.1:8080";
        };
      };
  
      log = {
        level = "INFO";
      };
  
      api = {
        dashboard = true;
        insecure = true;
      };
  
      accessLog = {
        filePath = "/var/log/traefik/access.log";
        format = "common";
      };
  
      metrics = {
        prometheus = {
          entryPoint = "traefik";
        };
      };
  
      certificatesResolvers.cloudflareDns.acme = {
        email = "admin@example.com";
        storage = "${config.services.traefik.dataDir}/acme.json";
        dnsChallenge = {
          provider = "cloudflare";
          resolvers = [ "1.1.1.1:53" "1.0.0.1:53" ];
        };
      };
    };
  
    dynamicConfigOptions = {
      http = {
    
        # --------------------------
        # ROUTERS
        # --------------------------
        routers = {
    
          authelia = {
            rule = "Host(`auth.example.com`)";
            entryPoints = [ "websecure" ];
            service = "authelia";
            tls.certResolver = "cloudflareDns";
            middlewares = [ "securityHeaders" ];
          };
    
          jellyfin = {
            rule = "Host(`watch.example.com`)";
            entryPoints = [ "websecure" ];
            service = "jellyfin";
            tls.certResolver = "cloudflareDns";
            middlewares = [ "securityHeaders" ];
          };
    
          request = {
            rule = "Host(`request.example.com`)";
            entryPoints = [ "websecure" ];
            service = "request";
            tls.certResolver = "cloudflareDns";
            middlewares = [ "securityHeaders" ];
          };
        };
    
    
        # --------------------------
        # SERVICES
        # --------------------------
        services = {
          authelia.loadBalancer.servers = [
            { url = "http://127.0.0.1:9091"; }
          ];
          jellyfin.loadBalancer.servers = [
            { url = "http://10.42.0.103:8096"; }
          ];
          request.loadBalancer.servers = [
            { url = "http://10.42.0.107:5055"; }
          ];
        };
    
    
        # --------------------------
        # MIDDLEWARES
        # --------------------------
        middlewares = {
    
          # ---- SECURITY HEADERS ----
          securityHeaders.headers.customResponseHeaders = {
            "Referrer-Policy" = "no-referrer";
            "X-Content-Type-Options" = "nosniff";
            "X-Frame-Options" = "DENY";
            "X-Robots-Tag" = "noindex, nofollow";
            "Strict-Transport-Security" = "max-age=31536000; includeSubDomains; preload";
            "Permissions-Policy" = "geolocation=(), camera=(), microphone=()";
          };
    
          # ---- AUTHELIA AUTH ----
          authelia.forwardAuth = {
            address = "http://127.0.0.1:9091/api/verify?rd=https://auth.example.com";
            trustForwardHeader = true;
            authResponseHeaders = [
              "Remote-User"
              "Remote-Groups"
              "Remote-Name"
              "Remote-Email"
            ];
          };
    
          rateLimitAuth = {
            rateLimit = {
              average = 3;
              burst = 6;
            };
          };
    
          rateLimitGeneric = {
            rateLimit = {
              average = 20;
              burst = 50;
            };
          };
        };
      };
    };
  };

  systemd.services.traefik.serviceConfig.EnvironmentFile = "/run/secrets/traefik.env";

  # --------------------------
  # AUTHELIA
  # --------------------------
  
  services.authelia.instances.main = {
    enable = true;
    
    secrets = {
      jwtSecretFile = "/var/lib/authelia-secrets/jwt";
      storageEncryptionKeyFile = "/var/lib/authelia-secrets/storage-key";
    };
  
    settings = {
      theme = "dark";
      default_2fa_method = "totp";

      server.address = "tcp://127.0.0.1:9091";
      
      log = {
        level = "info";
        format = "json";
      };
      
      authentication_backend.file = {
        path = "/var/lib/authelia-main/users_database.yml";
        watch = true;
      };
      
      session = {
        cookies = [{
          domain = "example.com";
          authelia_url = "https://auth.example.com";
          default_redirection_url = "https://example.com";
        }];
      };
      
      storage.local.path = "/var/lib/authelia-main/db.sqlite3";
      
      notifier.filesystem.filename = "/var/lib/authelia-main/notification.txt";
      
      access_control = {
        default_policy = "deny";
        rules = [
          {
            domain = "auth.example.com";
            policy = "bypass";
          }
        ];
      };
    };
  };

  # --------------------------
  # CLOUDFLARED
  # --------------------------
  systemd.services.cloudflared-tunnel-homelab = {
    description = "Cloudflare Tunnel";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    
    serviceConfig = {
      Type = "simple";
      LoadCredential = "cloudflared-tunnel-token:/run/secrets/cloudflared-tunnel-token";
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel run --token %d/cloudflared-tunnel-token";
      Restart = "always";
      RestartSec = "5s";
      
      DynamicUser = true;
      StateDirectory = "cloudflared";
      CacheDirectory = "cloudflared";
      RuntimeDirectory = "cloudflared";
  
      NoNewPrivileges = true;
      PrivateTmp = true;
      PrivateDevices = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectControlGroups = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectKernelLogs = true;
      LockPersonality = true;
      MemoryDenyWriteExecute = true;
      RestrictNamespaces = true;
      RestrictSUIDSGID = true;
      SystemCallArchitectures = "native";
      RestrictAddressFamilies = [ "AF_UNIX" "AF_INET" "AF_INET6" ];
  
      StartLimitIntervalSec = "60s";
      StartLimitBurst = 6;
    };
  };

  # --------------------------
  # GOACCESS
  # --------------------------

  systemd.services.goaccess = {
    description = "GoAccess HTML report generator";
    after = [ "traefik.service" ];
    serviceConfig = {
      Type = "oneshot";
      User = "traefik";
      ExecStart = "${pkgs.goaccess}/bin/goaccess /var/log/traefik/access.log --config-file=/etc/goaccess/goaccess.conf -o /var/www/goaccess/index.html";
    };
  };

  systemd.timers.goaccess = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "10s";
      OnUnitActiveSec = "10s";  # Regenerate every 30 seconds
    };
  };

  services.nginx = {
    enable = true;
    virtualHosts."_" = {
      listen = [{ addr = "10.42.0.20"; port = 7890; }];
      locations."/" = {
        root = "/var/www/goaccess";
        index = "index.html";
      };
    };
  };

  environment.etc."goaccess/goaccess.conf".text = ''
    time-format %H:%M:%S
    date-format %d/%b/%Y
    log-format COMBINED
    
    # GeoIP2 databases
    geoip-database /var/lib/goaccess/geoip/GeoLite2-City.mmdb
    geoip-database /var/lib/goaccess/geoip/GeoLite2-ASN.mmdb
  '';
  
  systemd.tmpfiles.rules = [
    "d /var/log/traefik 0755 traefik traefik -"
    "d /var/www/goaccess 0755 traefik traefik -"
    "d /var/lib/goaccess/geoip 0755 traefik traefik -"
  ];

}
