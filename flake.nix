{
  description = "Nix configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mocword = {
      url = "github:blyoa/nix-mocword";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };

    gen-shin-gothic = {
      url = "github:blyoa/nix-font-gen-shin-gothic";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };

    gen-jyuu-gothic = {
      url = "github:blyoa/nix-font-gen-jyuu-gothic";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-utils.follows = "flake-utils";
    };

    ricty-overlay = {
      url = "github:blyoa/nix-font-ricty-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ricty-nerdfont = {
      url = "github:blyoa/nix-font-ricty-nerdfont";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      home-manager,
      nix-darwin,
      ...
    }@inputs:
    let
      params = import ./nix/params { };
    in
    flake-utils.lib.eachSystem
      (builtins.filter (system: system != "x86_64-darwin") flake-utils.lib.defaultSystems)
      (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [
              inputs.ricty-overlay.overlays.default
              inputs.ricty-nerdfont.overlays.default
            ];
          };
        in
        {
          packages = {
            homeConfigurations.${params.userName} = home-manager.lib.homeManagerConfiguration {
              inherit pkgs;

              extraSpecialArgs = {
                inherit self inputs params;
              };

              modules =
                if pkgs.stdenv.hostPlatform.isDarwin then
                  [
                    ./nix/home-manager/home/darwin/aarch64
                  ]
                else if pkgs.stdenv.hostPlatform.isLinux then
                  [
                    ./nix/home-manager/home/linux/common
                  ]
                else
                  [ ];
            };

            darwinConfigurations.${params.hostName} = nix-darwin.lib.darwinSystem {
              inherit pkgs;
              modules = [ ./nix/system/darwin ];
            };
          };
        }
      );
}
