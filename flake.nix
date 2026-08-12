{
  description = "NixOS configs for my VMs";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
};

  outputs = { self, nixpkgs, ... }: {
    nixosConfigurations = {

      base-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
        ];
      };

      caddy-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/caddy.nix
        ];
      };

      searxng-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/searxng.nix
        ];
      };

      zoraxy-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/zoraxy.nix
        ];
      };

      tailscale-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/tailscale.nix
        ];
      };


      nextcloud-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/nextcloud.nix
        ];
      };


      zoneminder-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/zoneminder.nix
        ];
      };

      jellyfin-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/jellyfin.nix
        ];
      };

      forgejo-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/forgejo.nix
        ];
      };
      
      abs-komga-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/abs-komga.nix
        ];
      };

      grafana-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/grafana.nix
        ];
      };

      adguard-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/adguard.nix
        ];
      };

      traefik-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/traefik.nix
        ];
      };

      arr-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/arr.nix
        ];
      };

      rustdesk-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/rustdesk.nix
        ];
      };

      cups-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/cups.nix
        ];
      };

      voicebox-vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/bases/base-vm.nix
          ./modules/common-vm.nix
          ./services/voicebox.nix
        ];
      };

    };
  };
}
