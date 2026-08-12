{ config, pkgs, lib, ... }:

{
  # --- Generic Packages ---
  environment.systemPackages = with pkgs; [
    wget 
    curl 
    git 
    nmap 
    inetutils 
    usbutils 
    dnsutils 
    pciutils
    mesa-demos 
    gnupg 
    openssl
    gnutls
    jq
  ];

  # --- Basics ---
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # --- Networking (LXC safe) ---
  networking = {
    nameservers = [
      "10.42.0.53"  # Example DNS resolver
      "10.42.0.1"   # Example router fallback
    ];
    firewall.enable = false;
  };

  # --- Common admin user ---
  users.users.homelab-admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  # --- SSH ---
  services.openssh.enable = true;
  services.openssh.settings = {
    PermitRootLogin = "no";
    PasswordAuthentication = true;
    PermitEmptyPasswords = "no";
  };

  # --- Sudo ---
  security.sudo.wheelNeedsPassword = true;

  # --- Nix housekeeping ---
  nix.gc = {
    automatic = true;
    dates = "weekly";
  };
  nix.settings.auto-optimise-store = true;

  # --- Timezone ---
  time.timeZone = "Europe/Bucharest";

  system.stateVersion = "25.11";
}
