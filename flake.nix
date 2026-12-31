{
  description = "NixOS with Noctalia";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/9996594bd38077de6a018ec17453ba3d99182787"; # short ver 9996594bd380
    #                                   ^^^ https://hydra.nixos.org/build/354328769/evals kde plasma-desktop 6.8.3
    #                                       https://hydra.nixos.org/build/354359973 job tested
    #                                       https://hydra.nixos.org/build/353992218/evals linux_latest 7.3.5
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs2505.url = "github:nixos/nixpkgs/nixos-25.05";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-core = {
      url = "github:manic-systems/nixos-core";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixpkgs2505, nixos-core, nix-index-database, ... }@inputs:
  # let
  #   # system = "x86_64-linux";
  #   # pkgs = nixpkgs.legacyPackages.${system};
  #   pkgs-stable = import nixpkgs2505 {
  #     system = "x86_64-linux";
  #     config.allowUnfree = true;
  #   };
  # in
  {
    nixosConfigurations.anewlaptop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs /* pkgs-stable */; };
      modules = [
        ./configuration.nix
        # ./noctalia.nix
        nix-index-database.nixosModules.default

        nixos-core.nixosModules.default
        { system.nixos-core.enable = true; }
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
