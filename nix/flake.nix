{
  description = "HomeLab flake for my homelab DUH";

  inputs = {
    # if you couldn't tell this is nixpkgs
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    disko.url = "github:nix-community/disko/latest";
    disko.inputs = {
      nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      ...
    }:
    let
      mkHost =
        {
          hostName,
          system ? "x86_64-linux",
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            disko.nixosModules.disko
            ./modules/nixos/base
            ./hosts/${hostName}
            ./hosts/${hostName}/disko.nix
          ];
        };
    in
    {
      nixosConfigurations = {
        tuntun = mkHost { hostName = "tuntun"; };
      };
    };
}
