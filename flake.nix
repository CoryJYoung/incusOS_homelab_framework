{
  description = "A simple homelab framework with IncusOS and IaC";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = 
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      machine = file: nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [ file ];
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.opentofu
          pkgs.incus.client
          pkgs.nixos-rebuild-ng
        ];
      };
      nixosConfigurations = {
        jellyfin = machine ./nix/hosts/jellyfin.nix;
        adguard = machine ./nix/hosts/adguard.nix;
        forgejo = machine ./nix/hosts/forgejo.nix;
        immich = machine ./nix/hosts/immich.nix;
      };
    };
}