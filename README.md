# Advent of Chaos 

### Advent of Code 2026, but in a different language each day. 

- - - 
### Background

I always thought it AoC in a new daily language would make for a fun challenge after watching [Tsoding](https://github.com/tsoding/aoc-2020) do it. This year, [elnaske](https://github.com/elnaske) and I have decided to give it a shot (different languages). Each day, I'll be spinning a wheel and choosing whatever language it lands on and removing it from the wheel.

### Languages

I'll be choosing from the following list of languages (not in order):
OCaml, Rust, C, C++, Python, Lua, Zig, Go, Common Lisp, Elixir, Haskell, & Verilog.

- - -

| Day | Language                                                | Used before? |
| :-: | ------------------------------------------------------- | :----: |
|  1  |                                                         | ??? |
|  2  |                                                         | ??? |
|  3  |                                                         | ??? |
|  4  |                                                         | ??? |
|  5  |                                                         | ??? |
|  6  |                                                         | ??? |
|  7  |                                                         | ??? |
|  8  |                                                         | ??? |
|  9  |                                                         | ??? |
| 10  |                                                         | ??? |
| 11  |                                                         | ??? |
| 12  |                                                         | ??? |

- - -

### Setup

I'll be also using this as an opportunity to try out Nix flakes. 

The setup in [flake.nix](./flake.nix) allows for quickly dropping into language-specific Nix dev shells. 

If you're not familiar, each Nix dev shell is essentially an isolated environment. Each of these dev shells contain the tools required to compile/run code in that language, all without downloading the toolchain to your device. 

##### Example
```zsh
# example loading OCaml dev shell to do day x in OCaml
$ nix develop .#ocaml
(nix:ocaml-env) $
```

In certain cases here, such as `Go`, the devshell even contains LSP, formatting, & linting tools that can be exposed to a Neovim config to pick up without downloading them.
