{
  description = "HomeLab flake for my homelab DUH";

  inputs = {
    # if you couldn't tell this is nixpkgs
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      self,
      nixpkgs,
      sops-nix,
      disko,
      ...
    }@inputs:
    let
      mkHost =
        {
          host,
          system ? "x86_64-linux",
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            disko.nixosModules.disko
            ./modules/nixos/base
            ./hosts/${host}
            ./hosts/${host}/disko.nix
          ];
        };
    in
    {
      nixosConfigurations = {
        tuntun = mkHost { host = "tuntun"; };
      };
    };
}
