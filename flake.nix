{
  description = "athena NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium.url = "github:oxcl/nix-flake-helium-browser";
    helium.inputs.nixpkgs.follows = "nixpkgs";

    # Uses its own nixpkgs-unstable (quickshell / shell deps); do not follows.
    caelestia-shell.url = "github:caelestia-dots/shell";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      helium,
      caelestia-shell,
      ...
    }@inputs:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          helium.nixosModules.default
          { nixpkgs.overlays = [ helium.overlays.default ]; }
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.athena = import ./home.nix;
          }
        ];
      };
    };
}
