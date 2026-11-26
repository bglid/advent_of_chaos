{
  description = "first flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-26.05";
  };

  outputs = { nixpkgs, ... }: {
    packages.x86_64-linux.hello = nixpkgs.legacyPackages.x86_64-linux.hello;
  };
}
