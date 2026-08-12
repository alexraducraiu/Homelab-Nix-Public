{ config, pkgs, ... }:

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
    nfs-utils
    mesa-demos
    btop
    gnupg
    openssl
    gnutls
    jq
  ];

  # --- Basics ---
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.stateVersion = "25.11";

  # --- Network ---
  boot.kernelParams = [ "ipv6.disable=1" ];
  networking = {
    networkmanager.enable = true;
    firewall.enable = false;
    enableIPv6 = false;
  };

  # --- Common admin user ---
  users.users.admin = {
    isNormalUser = true;
    description = "admin";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  # --- SSH ---
  services.openssh.enable = true;
  services.openssh.settings = {
    PermitRootLogin = "no";
    PasswordAuthentication = true;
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

}
