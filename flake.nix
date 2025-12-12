{
  description = "NixOS with Noctalia";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs2505.url = "github:nixos/nixpkgs/nixos-25.05";

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs2505, ... }@inputs:
  # let
  #   system = "x86_64-linux";
  #   pkgs = nixpkgs.legacyPackages.${system};
  # in
  {
    nixosConfigurations.anewlaptop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        ./noctalia.nix
        # ({ pkgs, ... }:
        # {
        #   environment.systemPackages = [
        #     (pkgs.callPackage ./my-prism.nix { })
        #   ];
        # })

        # ({ pkgs, ... }: {
        #   nixpkgs.overlays = [
        #     (final: prev: {
        #       prismlauncher-mypkg = final.callPackage ./pkgs/prismlauncher-mypkg/package.nix { };
        #     })
        #   ];
        # }) # Then inside configuration.nix get inside systemPackages pkgs.prismlauncher-mypkg
      ];
    };

  };
}
