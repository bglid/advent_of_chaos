{
  description = "Advent of Code 2026";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      mkDevShell =
        name: packages:
        pkgs.mkShell {
          inherit name packages;
        };
    in
    {
      devShells.${system} = with pkgs; {
        ocaml = mkDevShell "ocaml" [
          ocaml
          dune
          ocamlPackages.ocaml-lsp
        ];
        rust = mkDevShell "rust" [
          rustc
          cargo
          clippy
          rust-analyzer
          rustfmt
        ];
        c = mkDevShell "c" [
          gcc
          gnumake
          clang-tools
          gdb
        ];
        cpp = mkDevShell "c++" [
          clang
          cmake
          gdb
        ];
        python = mkDevShell "python" [
          python3
          uv
          ruff
          ty
        ];
        lua = mkDevShell "lua" [
          lua
          lua-language-server
          stylua
          luarocks
        ];
        zig = mkDevShell "zig" [
          zig
          zls
          ziglint
        ];
        go = mkDevShell "go" [
          go
          gopls
          gofumpt
          gotools
          go-tools
        ];
        lisp = mkDevShell "lisp" [
          (sbcl.withPackages (ps: [ ps.swank ]))
        ];
        elixir = mkDevShell "elixir" [
          beamPackages.elixir
          elixir-ls
        ];
        haskell = mkDevShell "haskell" [
          ghc
          cabal-install
          haskell-language-server
          ormolu
        ];
        verilog = mkDevShell "verilog" [
          iverilog
          verilator
          gtkwave
          gnumake
        ];
      };
    };

}
