{ config, pkgs, lib, ... }:

{
  networking.hostName = "zoraxy";

  # For security, require password when using sudo since its public facing.
  security.sudo.wheelNeedsPassword = lib.mkForce true;

  environment.systemPackages = with pkgs; [
    zoraxy
  ];

  users.users.zoraxy = {
    isSystemUser = true;
    group = "zoraxy";
  };

  users.groups.zoraxy = {};

  systemd.services.zoraxy = {
    description = "Zoraxy Reverse Proxy";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.zoraxy}/bin/zoraxy";

      Restart = "always";
      RestartSec = "5s";

      TimeoutStopSec = "10s";
      KillMode = "mixed";
      KillSignal = "SIGTERM";

      User = "zoraxy";
      Group = "zoraxy";

      StateDirectory = "zoraxy";
      WorkingDirectory = "/var/lib/zoraxy";

      AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
      CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];

      NoNewPrivileges = true;
      PrivateTmp = true;
      PrivateDevices = true;

      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectControlGroups = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectKernelLogs = true;
      ProtectHostname = true;

      ProtectProc = "invisible";
      ProcSubset = "pid";

      LockPersonality = true;
      MemoryDenyWriteExecute = true;

      RestrictNamespaces = true;
      RestrictSUIDSGID = true;
      RestrictRealtime = true;

      SystemCallArchitectures = "native";

      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
      ];

      UMask = "0027";
    };
  };
}
