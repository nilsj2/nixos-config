{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Build a custom WSL installer
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      mkSystem = import ./lib/mksystem.nix {
        inherit nixpkgs home-manager inputs;
      };
      pkgs = import nixpkgs { system = "x86_64-linux"; };
    in
    {
      formatter.x86_64-linux = pkgs.nixfmt-tree;
      devShells.x86_64-linux.default = pkgs.mkShellNoCC {
        buildInputs = with pkgs; [
          nixd
          treefmt
        ];
      };

      nixosConfigurations.thinkpad-t480 = mkSystem "thinkpad-t480" {
        system = "x86_64-linux";
        user = "nilsj";
      };

      nixosConfigurations.legion-y520 = mkSystem "legion-y520" {
        system = "x86_64-linux";
        user = "nilsj";
        nvidia = true;
      };

      nixosConfigurations.wsl = mkSystem "wsl" {
        system = "x86_64-linux";
        user = "nilsj";
        wsl = true;
      };
    };
}
